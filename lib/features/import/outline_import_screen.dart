import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/outline/book_outline_import.dart';
import '../../domain/outline/book_outline_parser.dart';
import '../../domain/outline/docx_text.dart';
import '../../domain/outline/outline_import.dart';
import '../../domain/outline/outline_parser.dart';
import '../../providers.dart';

/// 导入大纲：粘贴文本，或选 `.txt` / `.md` / `.docx`。
///
/// 同一份文档可能有两种形态：
/// - 章纲（有「第 N 章」）：走原来的逐章对齐导入；
/// - 书级总纲（总纲 + 卷表 + 群像，没有章）：导入总纲/卷/实体，章节可选生成占位章。
/// 解析时两种都试，谁认得多就用谁预览。
class OutlineImportScreen extends ConsumerStatefulWidget {
  const OutlineImportScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<OutlineImportScreen> createState() =>
      _OutlineImportScreenState();
}

class _OutlineImportScreenState extends ConsumerState<OutlineImportScreen> {
  final TextEditingController _paste = TextEditingController();
  List<Chapter> _chapters = const [];

  OutlineParseResult? _parsed;
  OutlineImportPlan? _chapterPlan;

  BookOutlineImportPlan? _bookPlan;

  String? _sourceLabel;
  bool _busy = false;
  bool _createMissing = true;
  bool _importEntities = true;
  bool _placeholders = false;
  OutlineFillMode _mode = OutlineFillMode.skipExisting;

  /// 书级总纲模式：认出了总纲/卷/实体，且不是纯章纲。
  bool get _isBookMode {
    final plan = _bookPlan;
    return plan != null && plan.result.hasBookLevel;
  }

  @override
  void initState() {
    super.initState();
    _loadChapters();
    _loadPlaceholderSetting();
  }

  @override
  void dispose() {
    _paste.dispose();
    super.dispose();
  }

  Future<void> _loadChapters() async {
    final chapters =
        await ref.read(chaptersRepositoryProvider).chaptersOf(widget.projectId);
    if (!mounted) return;
    setState(() => _chapters = chapters);
    final parsed = _parsed;
    if (parsed != null) {
      final plan = await ref.read(importRepositoryProvider).planChapterImport(
            projectId: widget.projectId,
            parsed: parsed,
          );
      if (!mounted) return;
      setState(() => _chapterPlan = plan);
    }
  }

  Future<void> _loadPlaceholderSetting() async {
    final enabled =
        await ref.read(importRepositoryProvider).readPlaceholderChapters();
    if (!mounted) return;
    setState(() => _placeholders = enabled);
  }

  Future<void> _accept(String text, String label) async {
    // 解析放后台 isolate：整本总纲几万字，大文档不能在 UI 线程上卡几秒。
    final parsed = await compute(_parseChapters, text);
    final book = await compute(_parseBook, text);
    final bookPlan = await ref.read(importRepositoryProvider).planBookImport(
          projectId: widget.projectId,
          result: book,
          importEntities: _importEntities,
        );
    if (!mounted) return;
    setState(() {
      _parsed = parsed;
      _bookPlan = bookPlan;
      _chapterPlan = planOutlineImport(chapters: _chapters, parsed: parsed);
      _sourceLabel = label;
    });
  }

  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['txt', 'md', 'markdown', 'text', 'docx'],
        dialogTitle: '选择大纲文件',
      );
      if (files.isEmpty) return;
      final file = files.first;
      final name = file.name;
      final bytes = await file.readAsBytes();

      if (name.toLowerCase().endsWith('.docx') ||
          DocxText.looksLikeDocx(bytes)) {
        final text = DocxText.extract(bytes);
        if (!mounted) return;
        if (text == null || text.trim().isEmpty) {
          _snack('这个 .docx 里没读出正文（可能是扫描件或损坏的文件）');
          return;
        }
        await _accept(text, name);
        return;
      }
      if (!mounted) return;
      await _accept(utf8.decode(bytes, allowMalformed: true), name);
    } catch (error) {
      if (!mounted) return;
      _snack('读文件失败：$error');
    }
  }

  void _pasteDialog() {
    _paste.clear();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('粘贴大纲'),
        content: SizedBox(
          width: 560,
          child: TextField(
            controller: _paste,
            minLines: 8,
            maxLines: 16,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: '第1章 开局\n目标：……\n冲突：……\n钩子：……\n\n'
                  '也可以粘书级总纲：\n卷一：《沉渊暗渡》（约25—30章 | 蕴灵 → 铭印）\n'
                  '● 舞台与风土：……\n● 破局与大爽点：……',
              isDense: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final text = _paste.text;
              Navigator.of(context).pop();
              if (text.trim().isEmpty) {
                _snack('没粘到内容');
                return;
              }
              unawaited(_accept(text, '粘贴的内容'));
            },
            child: const Text('解析'),
          ),
        ],
      ),
    );
  }

  Future<void> _apply() async {
    setState(() => _busy = true);
    try {
      if (_isBookMode) {
        final plan = _bookPlan!;
        final outcome =
            await ref.read(importRepositoryProvider).applyBookImport(
                  projectId: widget.projectId,
                  plan: plan,
                  mode: _mode,
                  importEntities: _importEntities,
                  createPlaceholderChapters: _placeholders,
                );
        if (!mounted) return;
        final message = outcome.summary +
            (outcome.warnings.isEmpty ? '' : '（${outcome.warnings.first}）');
        _snack(message);
        context.go('/p/${widget.projectId}');
        return;
      }

      final plan = _chapterPlan;
      if (plan == null || plan.isEmpty) return;
      final outcome =
          await ref.read(importRepositoryProvider).applyChapterImport(
                projectId: widget.projectId,
                plan: plan,
                mode: _mode,
                createMissingChapters: _createMissing,
              );
      if (!mounted) return;
      final parts = <String>[
        if (outcome.createdChapters > 0) '新建 ${outcome.createdChapters} 章',
        if (outcome.writtenOutlines > 0) '写入 ${outcome.writtenOutlines} 条章纲',
        if (outcome.skipped > 0) '跳过 ${outcome.skipped} 条',
      ];
      _snack(parts.isEmpty ? '没有可导入的内容' : parts.join('，'));
      if (outcome.chapterIds.isNotEmpty) {
        context.pushReplacement('/p/${widget.projectId}/outline');
      }
    } catch (error) {
      // 导入失败必须把「导入中」复位，否则按钮永久禁用、只能杀 App。
      if (mounted) _snack('导入失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final bookPlan = _bookPlan;
    final chapterPlan = _chapterPlan;
    final canImport = _isBookMode
        ? (bookPlan != null && !bookPlan.isEmpty)
        : (chapterPlan != null && !chapterPlan.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('导入大纲'),
        actions: [
          if (canImport)
            TextButton(
              onPressed: _busy ? null : _apply,
              child: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('导入'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SectionCard(
            title: '从哪来',
            subtitle:
                '支持章纲（第N章）和书级总纲（总纲 + 卷表 + 群像）；解析会认出总纲/卷/实体，没有「第 N 章」时不会硬造章',
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _pasteDialog,
                  icon: const Icon(Icons.content_paste, size: 18),
                  label: const Text('粘贴文本'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pickFile,
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('选文件'),
                ),
                if (_sourceLabel != null)
                  TagPill(
                      label: _sourceLabel!, icon: Icons.description_outlined),
                if (_isBookMode)
                  const TagPill(label: '书级总纲', icon: Icons.menu_book_outlined),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (bookPlan == null && chapterPlan == null)
            EmptyState(
              icon: Icons.upload_file_outlined,
              title: '还没有选内容',
              description: '粘一段大纲，或者选一个 .txt / .md / .docx 文件。\n'
                  '章纲和书级总纲都认：前者逐章导入，后者导入总纲 + 卷 + 实体。',
            )
          else if (_isBookMode)
            ..._bookPreview(bookPlan!)
          else if (chapterPlan == null || chapterPlan.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: '没认出章节',
              description: '没找到「第 N 章」「章节标题」这类行，也没认出卷/实体。\n'
                  '可以手动给每章加一行标题再试，或者直接粘贴现成的章纲表。',
              action: chapterPlan == null || chapterPlan.warnings.isEmpty
                  ? null
                  : Text(
                      chapterPlan.warnings.join('\n'),
                      style: context.texts.bodySmall,
                      textAlign: TextAlign.center,
                    ),
            )
          else
            ..._chapterPreview(chapterPlan),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 书级总纲预览
  // ---------------------------------------------------------------------------

  List<Widget> _bookPreview(BookOutlineImportPlan plan) {
    final book = plan.result;
    final warnings = book.warnings;
    final entityRows = plan.entityRows;
    return [
      _BookSummaryCard(plan: plan),
      const SizedBox(height: 10),
      if (warnings.isNotEmpty) ...[
        SectionCard(
          title: '解析提醒',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final warning in warnings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('· $warning', style: context.texts.bodySmall),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      _PlanPreview(plan: book.plan),
      const SizedBox(height: 10),
      if (plan.volumeRows.isNotEmpty) ...[
        SectionCard(
          title: '卷（${plan.volumeRows.length}）',
          subtitle: '新卷会按卷序接在后面；已有卷只补空着的字段',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final row in plan.volumeRows) _VolumePreviewTile(row: row),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      if (entityRows.isNotEmpty) ...[
        SectionCard(
          title: '实体（${entityRows.length}）',
          subtitle: '人物/地点/势力/设定按实体落库，只抽名称与描述；表格内容不重建',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final row in entityRows.take(60))
                _EntityPreviewTile(row: row),
              if (entityRows.length > 60)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '还有 ${entityRows.length - 60} 条没展示，导入时一并写入',
                    style: context.texts.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      if (plan.chapters.isNotEmpty) ...[
        SectionCard(
          title: '章（${plan.chapters.length}）',
          subtitle: '文档里有「第 N 章」，按章纲导入',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final row in plan.chapters.take(20))
                _ChapterLine(draft: row),
              if (plan.chapters.length > 20)
                Text(
                  '还有 ${plan.chapters.length - 20} 章没展示',
                  style: context.texts.bodySmall,
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      SectionCard(
        title: '写库方式',
        child: Column(
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _importEntities,
              onChanged: (value) => setState(() => _importEntities = value),
              title: const Text('导入实体'),
              subtitle: const Text('人物、地点、势力、设定按实体落库；关掉只导总纲和卷'),
            ),
            const Divider(height: 1),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _mode == OutlineFillMode.overwrite,
              onChanged: (value) => setState(
                () => _mode = value
                    ? OutlineFillMode.overwrite
                    : OutlineFillMode.skipExisting,
              ),
              title: const Text('覆盖已有内容'),
              subtitle: Text(
                _mode == OutlineFillMode.overwrite
                    ? '用文档里的写法替换已有项，适合大纲改版'
                    : '只填空着的项，已有内容保留，适合补总纲/卷',
              ),
            ),
            if (plan.chapters.isEmpty) ...[
              const Divider(height: 1),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _placeholders && plan.placeholderChapters > 0,
                onChanged: plan.placeholderChapters <= 0
                    ? null
                    : (value) => setState(() => _placeholders = value),
                title: const Text('生成占位章节'),
                subtitle: Text(
                  plan.placeholderChapters <= 0
                      ? '卷里没写预期章数区间，没法估占位章数量'
                      : '按卷的预期章数区间中点建 ${plan.placeholderChapters} 个空章（默认关）',
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // 章纲预览（原有逻辑）
  // ---------------------------------------------------------------------------

  List<Widget> _chapterPreview(OutlineImportPlan plan) {
    return [
      _ChapterSummaryCard(plan: plan),
      if (plan.warnings.isNotEmpty) ...[
        const SizedBox(height: 10),
        SectionCard(
          title: '解析提醒',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final warning in plan.warnings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('· $warning', style: context.texts.bodySmall),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 10),
      SectionCard(
        title: '写库方式',
        child: Column(
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _createMissing,
              onChanged: (value) => setState(() => _createMissing = value),
              title: const Text('对不上的章自动新建'),
              subtitle: const Text('关掉的话，只有能对上已有章节的条目会写入'),
            ),
            const Divider(height: 1),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _mode == OutlineFillMode.overwrite,
              onChanged: (value) => setState(
                () => _mode = value
                    ? OutlineFillMode.overwrite
                    : OutlineFillMode.skipExisting,
              ),
              title: const Text('覆盖已有内容'),
              subtitle: Text(
                _mode == OutlineFillMode.overwrite
                    ? '用文档里的写法替换已有项，适合大纲改版'
                    : '只填空着的项，已有内容保留，适合补章纲',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      for (final row in plan.rows) _PreviewTile(row: row),
    ];
  }
}

class _BookSummaryCard extends StatelessWidget {
  const _BookSummaryCard({required this.plan});

  final BookOutlineImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final book = plan.result;
    final entityKinds = <String>[
      if (book.entities.any((e) => e.kind == 'character'))
        '人物 ${book.entities.where((e) => e.kind == 'character').length}',
      if (book.entities.any((e) => e.kind == 'location'))
        '地点 ${book.entities.where((e) => e.kind == 'location').length}',
      if (book.entities.any((e) => e.kind == 'faction'))
        '势力 ${book.entities.where((e) => e.kind == 'faction').length}',
      if (book.entities.any((e) => e.kind == 'concept'))
        '设定 ${book.entities.where((e) => e.kind == 'concept').length}',
    ];
    return SectionCard(
      title: '解析结果（书级总纲）',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: StatBlock(
                      value: '${plan.volumeRows.length}', label: '卷')),
              Expanded(
                  child: StatBlock(value: '${plan.newVolumes}', label: '新卷')),
              Expanded(
                  child: StatBlock(
                      value: '${plan.entityRows.length}', label: '实体')),
              Expanded(
                  child: StatBlock(value: '${plan.newEntities}', label: '新实体')),
              Expanded(
                child: StatBlock(
                  value: plan.chapters.isEmpty
                      ? '${plan.placeholderChapters}'
                      : '${plan.chapters.length}',
                  label: plan.chapters.isEmpty ? '占位章' : '章',
                ),
              ),
            ],
          ),
          if (entityKinds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final kind in entityKinds) TagPill(label: kind),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PlanPreview extends StatelessWidget {
  const _PlanPreview({required this.plan});

  final BookOutlineDraft plan;

  @override
  Widget build(BuildContext context) {
    final fields = <(String, String)>[
      ('一句话简介', plan.logline),
      ('主题', plan.theme),
      ('世界前提', plan.premise),
      ('主线', plan.mainArc),
      ('结局', plan.ending),
      ('基调', plan.tone),
      ('备注', plan.notes),
    ].where((field) => field.$2.trim().isNotEmpty).toList();
    if (fields.isEmpty) {
      return SectionCard(
        title: '总纲',
        child: Text('这份文档里没认出总纲字段（一句话简介/前提/主线/结局），导入时会留空',
            style: context.texts.bodySmall),
      );
    }
    return SectionCard(
      title: '总纲',
      subtitle: '只补空：已有内容不会被覆盖（除非打开「覆盖已有内容」）',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final field in fields)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(field.$1, style: context.texts.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    field.$2,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _VolumePreviewTile extends StatelessWidget {
  const _VolumePreviewTile({required this.row});

  final VolumeImportRow row;

  @override
  Widget build(BuildContext context) {
    final draft = row.draft;
    final range = draft.hasExpectedChapters
        ? (draft.expectedChaptersMin > 0 && draft.expectedChaptersMax > 0
            ? '约 ${draft.expectedChaptersMin}–${draft.expectedChaptersMax} 章'
            : draft.expectedChaptersMax > 0
                ? '≤ ${draft.expectedChaptersMax} 章'
                : '≥ ${draft.expectedChaptersMin} 章')
        : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: context.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '第 ${draft.index} 卷 · ${row.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                TagPill(
                  label: row.matchesExisting ? '补全' : '新建',
                  color: row.matchesExisting ? Mo.jade : Mo.gold,
                ),
              ],
            ),
            if (range.isNotEmpty || draft.realmSpan.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (range.isNotEmpty)
                    TagPill(label: range, icon: Icons.numbers),
                  if (draft.realmSpan.isNotEmpty)
                    TagPill(label: draft.realmSpan, icon: Icons.trending_up),
                  for (final fill in row.fills)
                    if (fill != '新建') TagPill(label: '补 $fill'),
                ],
              ),
            ],
            if (draft.goal.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                draft.goal,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntityPreviewTile extends StatelessWidget {
  const _EntityPreviewTile({required this.row});

  final EntityImportRow row;

  @override
  Widget build(BuildContext context) {
    final draft = row.draft;
    final kindLabel = switch (draft.kind) {
      'character' => '人物',
      'location' => '地点',
      'faction' => '势力',
      'item' => '物品',
      'event' => '事件',
      _ => '设定',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: TagPill(label: kindLabel),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        draft.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    if (draft.importance >= 5) ...[
                      const SizedBox(width: 6),
                      const TagPill(label: '主角'),
                    ] else if (row.matchesExisting) ...[
                      const SizedBox(width: 6),
                      const TagPill(label: '补全'),
                    ] else ...[
                      const SizedBox(width: 6),
                      const TagPill(label: '新建'),
                    ],
                  ],
                ),
                if (draft.summary.isNotEmpty)
                  Text(
                    draft.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterLine extends StatelessWidget {
  const _ChapterLine({required this.draft});

  final OutlineChapterDraft draft;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        draft.displayTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.texts.bodySmall,
      ),
    );
  }
}

class _ChapterSummaryCard extends StatelessWidget {
  const _ChapterSummaryCard({required this.plan});

  final OutlineImportPlan plan;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '解析结果',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: StatBlock(
                      value: '${plan.rows.length}', label: '章节', unit: '条')),
              Expanded(
                  child: StatBlock(value: '${plan.matched}', label: '对上现有章节')),
              Expanded(
                  child: StatBlock(value: '${plan.newChapters}', label: '会新建')),
              Expanded(
                  child:
                      StatBlock(value: '${plan.withDetails}', label: '带详细设定')),
            ],
          ),
          if (plan.preamble.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('文档开头（不进章纲）', style: context.texts.labelMedium),
            const SizedBox(height: 4),
            Text(
              plan.preamble.trim(),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.row});

  final OutlineImportRow row;

  @override
  Widget build(BuildContext context) {
    final draft = row.draft;
    final chips = <Widget>[
      if (draft.goal.isNotEmpty)
        const TagPill(label: '目标', icon: Icons.flag_outlined),
      if (draft.conflict.isNotEmpty)
        const TagPill(label: '冲突', icon: Icons.bolt_outlined),
      if (draft.hook.isNotEmpty)
        const TagPill(label: '钩子', icon: Icons.anchor_outlined),
      if (draft.payoff.isNotEmpty)
        const TagPill(label: '爽点', icon: Icons.local_fire_department_outlined),
      if (draft.wordBudget > 0)
        TagPill(label: '${draft.wordBudget} 字', icon: Icons.speed_outlined),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: context.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TagPill(
                      label: row.matchesExisting
                          ? '第 ${row.chapter!.index} 章'
                          : '新建',
                      color: row.matchesExisting ? Mo.jade : Mo.gold,
                    ),
                  ],
                ),
                if (draft.goal.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    draft.goal,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall,
                  ),
                ],
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: chips),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `compute` 要求顶层函数：解析放在后台 isolate，别卡 UI 线程。
OutlineParseResult _parseChapters(String text) => OutlineParser.parse(text);

BookOutlineParseResult _parseBook(String text) => BookOutlineParser.parse(text);
