import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../domain/lore/lore_parser.dart';
import '../../domain/llm/llm_client.dart';
import '../../domain/outline/docx_text.dart';
import '../../domain/taxonomy.dart';
import '../../providers.dart';

/// 导入「设定文档」：只抽实体 / 关系 / 世界观，**一章正文都不建**。
///
/// 和「导入旧稿」的区别：那边是稿子 → 章节；这边是资料 → 知识库。
class LoreImportScreen extends ConsumerStatefulWidget {
  const LoreImportScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<LoreImportScreen> createState() => _LoreImportScreenState();
}

class _LoreImportScreenState extends ConsumerState<LoreImportScreen> {
  final _paste = TextEditingController();
  final _worldview = TextEditingController();

  LoreDocument? _doc;
  List<bool> _entryPicked = const [];
  List<bool> _relationPicked = const [];
  bool _busy = false;
  bool _withAi = false;
  bool _aiUsed = false;
  String _sourceName = '';
  String _error = '';

  @override
  void dispose() {
    _paste.dispose();
    _worldview.dispose();
    super.dispose();
  }

  bool get _aiReady {
    final ai = ref.watch(aiConfigProvider).value;
    return ai != null && ai.enabled && ai.config.isReady;
  }

  // ───────────────────────────── 读文件 / 解析 ─────────────────────────────

  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['txt', 'md', 'markdown', 'text', 'docx'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      await _loadBytes(bytes, file.name);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('读文件失败：$error')));
    }
  }

  Future<void> _loadBytes(Uint8List bytes, String name) async {
    String text;
    if (DocxText.looksLikeDocx(bytes)) {
      final extracted = DocxText.extract(bytes);
      if (extracted == null || extracted.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('这个 docx 里没读出文字')));
        return;
      }
      text = extracted;
    } else {
      text = utf8.decode(bytes, allowMalformed: true);
    }
    await _parse(text, name);
  }

  Future<void> _parse(String text, String source) async {
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('没读到内容')));
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      var doc = LoreParser.parse(text, source: source);
      if (_withAi && _aiReady) {
        doc = await _parseWithAi(doc, text);
      }
      if (!mounted) return;
      if (doc.isEmpty) {
        setState(() {
          _busy = false;
          _error = '没认出设定条目。可以给段落加小标题（## 人物 / ## 世界观），或者用 AI 抽一遍。';
        });
        return;
      }
      setState(() {
        _busy = false;
        _doc = doc;
        _sourceName = doc.source;
        _entryPicked = List<bool>.filled(doc.entries.length, true);
        _relationPicked = List<bool>.filled(doc.relations.length, true);
        _worldview.text = doc.worldview;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$error';
      });
    }
  }

  /// AI 只补「条目 + 关系」：世界观正文这类散文还是本地解析的上下文更完整。
  Future<LoreDocument> _parseWithAi(LoreDocument local, String text) async {
    final ai = ref.read(aiConfigProvider).value;
    if (ai == null) return local;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Expanded(child: Text('正在读设定文档，抽条目与关系…')),
          ],
        ),
      ),
    );
    try {
      final known = (await ref
              .read(entitiesRepositoryProvider)
              .entitiesOf(widget.projectId))
          .map((e) => e.name)
          .toList();
      final extraction = await LlmClient(ai.config).extract(
        text: text,
        knownNames: known,
        projectTitle: '',
      );
      _aiUsed = true;

      final entries = <LoreEntry>[
        for (final entity in extraction.entities)
          LoreEntry(
            name: entity.name,
            kind: entity.kind,
            summary: entity.summary,
            aliases: entity.aliases,
          ),
      ];
      final names = entries.map((e) => e.name).toSet();
      for (final entry in local.entries) {
        if (names.add(entry.name)) entries.add(entry);
      }

      final relations = <LoreEntryRelation>[];
      final seen = <String>{};
      final combined = <LoreEntryRelation>[
        for (final relation in extraction.relations)
          LoreEntryRelation(
            from: relation.from,
            to: relation.to,
            kind: relation.kind,
            note: relation.note,
          ),
        ...local.relations,
      ];
      for (final relation in combined) {
        final key =
            '${relation.from}\u0000${relation.to}\u0000${relation.kind}';
        if (seen.add(key)) relations.add(relation);
      }

      return local.copyWith(entries: entries, relations: relations);
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _reset() {
    setState(() {
      _doc = null;
      _sourceName = '';
      _entryPicked = const [];
      _relationPicked = const [];
      _aiUsed = false;
      _error = '';
    });
    _paste.clear();
    _worldview.clear();
  }

  Future<void> _write() async {
    final doc = _doc;
    if (doc == null) return;
    final entries = <LoreEntry>[
      for (var i = 0; i < doc.entries.length; i++)
        if (i < _entryPicked.length && _entryPicked[i]) doc.entries[i],
    ];
    final relations = <LoreEntryRelation>[
      for (var i = 0; i < doc.relations.length; i++)
        if (i < _relationPicked.length && _relationPicked[i]) doc.relations[i],
    ];
    if (entries.isEmpty &&
        relations.isEmpty &&
        _worldview.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('没有勾选任何内容')));
      return;
    }
    setState(() => _busy = true);
    try {
      final outcome =
          await ref.read(importRepositoryProvider).importLoreDocument(
                projectId: widget.projectId,
                entries: entries,
                relations: relations,
                worldview: _worldview.text,
              );
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(outcome.summaryText)));
      _reset();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('写入失败：$error')));
    }
  }

  // ───────────────────────────── 界面 ─────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('导入设定')),
      body: _doc == null ? _buildSource() : _buildPreview(_doc!),
    );
  }

  Widget _buildSource() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
      children: [
        Text('只搬设定，不建章节', style: context.texts.headlineSmall),
        const SizedBox(height: 6),
        Text(
          '识别文档里的**人物、地点、势力、物品、设定条目**，以及它们之间的关系和世界观正文。'
          '不会新建任何章节，也不碰你已经写好的正文。',
          style: context.texts.bodySmall?.copyWith(height: 1.7),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: '能认的写法',
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tip('用小标题分组：`## 人物`、`## 势力`、`## 世界观`、`【地点】`、`一、物品`'),
              _tip('条目一行一条：`- 沈砚之（别名：沈捕头）：北镇抚司捕快`'),
              _tip('表格也行：`| 名字 | 类型 | 描述 |`'),
              _tip('关系写成：`沈砚之 → 苏鸢：青梅竹马`，或 `苏鸢 是 沈砚之 的师妹`'),
              _tip('散落的散文会归到世界观正文，最后写进总纲'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickFile,
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text('选择文件（txt / md / docx）'),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48)),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: Divider(color: context.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('或者直接粘贴', style: context.texts.labelMedium),
            ),
            Expanded(child: Divider(color: context.border)),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _paste,
          minLines: 6,
          maxLines: 12,
          decoration: const InputDecoration(
            hintText: '把设定资料粘到这里……',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : () => _parse(_paste.text, '粘贴的设定资料'),
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('解析设定'),
        ),
        if (_aiReady) ...[
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _withAi,
            onChanged: (value) => setState(() => _withAi = value ?? false),
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('文档比较散？用 AI 抽一遍', style: context.texts.bodySmall),
            subtitle: Text(
              '适合没有小标题的散文设定；世界观正文仍由本地规则归集。',
              style: context.texts.labelSmall,
            ),
          ),
        ],
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Mo.vermilion.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Text(_error, style: context.texts.bodySmall),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          '现有的实体不会被覆盖：同名条目只补别名和空概要，关系也自动去重。',
          style: context.texts.labelSmall,
        ),
      ],
    );
  }

  Widget _tip(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          '· $text',
          style: context.texts.bodySmall?.copyWith(height: 1.6),
        ),
      );

  Widget _buildPreview(LoreDocument doc) {
    final entryCount = _entryPicked.where((picked) => picked).length;
    final relationCount = _relationPicked.where((picked) => picked).length;
    final worldLength = _worldview.text.replaceAll(RegExp(r'\s'), '').length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '识别到 ${doc.entries.length} 个条目 · ${doc.relations.length} 条关系'
                          '${worldLength > 0 ? ' · 世界观 $worldLength 字' : ''}',
                          style: context.texts.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$_sourceName${_aiUsed ? ' · 已用 AI 抽取' : ''}',
                          style: context.texts.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                      onPressed: _busy ? null : _reset,
                      child: const Text('重来')),
                ],
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: '世界观',
                subtitle: '会写进总纲的「核心前提」；已有前提就追加到「备注」',
                child: TextField(
                  controller: _worldview,
                  minLines: 4,
                  maxLines: 14,
                  decoration: const InputDecoration(
                    hintText: '（这份文档里没有认出世界观段落，可以手写或留空）',
                    alignLabelWithHint: true,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: '设定条目 $entryCount/${doc.entries.length}',
                subtitle: '取消勾选的不会写入；类型可以在行尾改',
                action: TextButton(
                  onPressed: () => setState(() {
                    final all = _entryPicked.every((picked) => picked);
                    _entryPicked = List<bool>.filled(doc.entries.length, !all);
                  }),
                  child: Text(
                      _entryPicked.every((picked) => picked) ? '清空' : '全选'),
                ),
                child: doc.entries.isEmpty
                    ? Text('没有条目', style: context.texts.bodySmall)
                    : Column(
                        children: [
                          for (var i = 0; i < doc.entries.length; i++)
                            _entryRow(i, doc.entries[i]),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: '关系 $relationCount/${doc.relations.length}',
                subtitle: '两端都要能对上条目或已有知识库，否则写入时会跳过',
                action: TextButton(
                  onPressed: () => setState(() {
                    final all = _relationPicked.every((picked) => picked);
                    _relationPicked =
                        List<bool>.filled(doc.relations.length, !all);
                  }),
                  child: Text(
                      _relationPicked.every((picked) => picked) ? '清空' : '全选'),
                ),
                child: doc.relations.isEmpty
                    ? Text('没有关系', style: context.texts.bodySmall)
                    : Column(
                        children: [
                          for (var i = 0; i < doc.relations.length; i++)
                            _relationRow(i, doc.relations[i]),
                        ],
                      ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: context.surface,
            border: Border(top: BorderSide(color: context.border)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _write,
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text('写入知识库（$entryCount 个条目 · $relationCount 条关系）'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _entryRow(int index, LoreEntry entry) {
    final picked = index < _entryPicked.length && _entryPicked[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
      decoration: BoxDecoration(
        color: picked ? context.sunken : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          Checkbox(
            value: picked,
            onChanged: (value) => setState(() {
              final next = [..._entryPicked];
              next[index] = value ?? false;
              _entryPicked = next;
            }),
          ),
          KindAvatar(kind: entry.kind, name: entry.name, size: 30),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 6),
                    KindPill(kind: entry.kind, dense: true),
                    if (entry.section.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          entry.section,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.labelSmall,
                        ),
                      ),
                    ],
                  ],
                ),
                if (entry.summary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      entry.summary.replaceAll('\n', ' '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall,
                    ),
                  ),
                if (entry.aliases.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '别名：${entry.aliases.join('、')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelSmall,
                    ),
                  ),
              ],
            ),
          ),
          PopupMenuButton<EntityKind>(
            tooltip: '改类型',
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (kind) => setState(() {
              final next = [..._doc!.entries];
              next[index] = next[index].copyWith(kind: kind);
              _doc = _doc!.copyWith(entries: next);
            }),
            itemBuilder: (_) => [
              for (final kind in EntityKind.values)
                PopupMenuItem(value: kind, child: Text(kind.label)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _relationRow(int index, LoreEntryRelation relation) {
    final picked = index < _relationPicked.length && _relationPicked[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: picked ? context.sunken : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          Checkbox(
            value: picked,
            onChanged: (value) => setState(() {
              final next = [..._relationPicked];
              next[index] = value ?? false;
              _relationPicked = next;
            }),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(relation.from, style: context.texts.titleSmall),
                  Icon(Icons.arrow_forward, size: 14, color: context.muted),
                  Text(relation.to, style: context.texts.titleSmall),
                  TagPill(label: RelationKind.parse(relation.kind).label),
                  if (relation.note.isNotEmpty)
                    Text(relation.note, style: context.texts.labelSmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
