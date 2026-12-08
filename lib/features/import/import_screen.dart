import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../app/models.dart';

import '../../domain/import/chapter_splitter.dart';
import '../../domain/llm/llm_client.dart';
import '../../domain/text/entity_matcher.dart';
import '../../providers.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _paste = TextEditingController();
  List<DraftChapter>? _drafts;
  String _sourceName = '';
  bool _busy = false;
  bool _withAi = false;

  @override
  void dispose() {
    _paste.dispose();
    super.dispose();
  }

  void _accept(String text, String source) {
    final drafts = ChapterSplitter.split(text);
    if (drafts.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('没读出任何内容')));
      return;
    }
    setState(() {
      _drafts = drafts;
      _sourceName = source;
    });
  }

  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['txt', 'md', 'markdown', 'text'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      final text = utf8.decode(bytes, allowMalformed: true);
      if (!mounted) return;
      _accept(text, file.name);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('读文件失败：$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ai = ref.watch(aiConfigProvider).value;
    final aiReady = ai != null && ai.enabled && ai.config.isReady;

    return Scaffold(
      appBar: AppBar(title: const Text('导入旧稿')),
      body: _drafts == null ? _buildSource(aiReady) : _buildPreview(aiReady),
    );
  }

  Widget _buildSource(bool aiReady) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
      children: [
        Text('把已经写好的稿子搬进来', style: context.texts.headlineSmall),
        const SizedBox(height: 6),
        Text(
          '支持 txt / md。会按「第 X 章」「楔子」「## 标题」这类行自动切章，切错了可以在下一步勾掉。',
          style: context.texts.bodySmall?.copyWith(height: 1.7),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _pickFile,
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text('选择文件'),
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
            hintText: '把正文粘到这里……',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => _accept(_paste.text, '粘贴的文本'),
          child: const Text('解析分章'),
        ),
        if (aiReady) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.sunken,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_outlined,
                    size: 18, color: context.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '已开启 AI 助手：导入后可以让它顺手把人物和关系抽出来。',
                    style: context.texts.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.sunken,
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('只想搬人物、关系和世界观？', style: context.texts.titleSmall),
              const SizedBox(height: 4),
              Text(
                '用「导入设定」：文档里的人物 / 地点 / 势力 / 设定条目与关系会直接进知识库，'
                '世界观写进总纲，不会新建任何章节。',
                style: context.texts.bodySmall?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      context.push('/p/${widget.projectId}/import-lore'),
                  icon: const Icon(Icons.account_tree_outlined, size: 16),
                  label: const Text('去导入设定'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(bool aiReady) {
    final drafts = _drafts!;
    final total = drafts.fold<int>(0, (sum, d) => sum + d.wordCount);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            itemCount: drafts.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '识别到 ${drafts.length} 章 · $total 字',
                              style: context.texts.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _drafts = null;
                              _paste.clear();
                            }),
                            child: const Text('重来'),
                          ),
                        ],
                      ),
                      Text(_sourceName, style: context.texts.labelSmall),
                    ],
                  ),
                );
              }
              final draft = drafts[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: BorderRadius.circular(Radii.sm),
                    border: Border.all(color: context.border),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text('$index', style: context.texts.labelMedium),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${draft.wordCount} 字',
                              style: context.texts.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
            child: Column(
              children: [
                if (aiReady)
                  CheckboxListTile(
                    value: _withAi,
                    onChanged: (value) =>
                        setState(() => _withAi = value ?? false),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title:
                        Text('导入后让 AI 抽取人物与关系', style: context.texts.bodySmall),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _doImport(withAi: _withAi && aiReady),
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text('导入 ${drafts.length} 章'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _doImport({required bool withAi}) async {
    final drafts = _drafts;
    if (drafts == null) return;
    setState(() => _busy = true);

    final chapters = ref.read(chaptersRepositoryProvider);
    final createdIds = <int>[];
    try {
      // 实体只查一次、整批一个事务：几百章一次导入时，中途失败不会留下半本书。
      final entities = await ref
          .read(entitiesRepositoryProvider)
          .entitiesOf(widget.projectId);
      final matcher = EntityMatcher(entities);
      await chapters.transaction(() async {
        for (final draft in drafts) {
          final id = await ref.read(chaptersRepositoryProvider).createChapter(
                projectId: widget.projectId,
                title: draft.title,
                body: draft.body,
              );
          createdIds.add(id);
          if (entities.isNotEmpty) {
            await ref
                .read(chaptersRepositoryProvider)
                .replaceMentions(id, matcher.scan(draft.body));
          }
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败（本次导入已回滚）：$error')),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() => _busy = false);

    if (withAi) {
      final ai = ref.read(aiConfigProvider).value;
      if (ai != null && ai.enabled && ai.config.isReady) {
        final text = drafts.map((d) => d.body).join('\n\n');
        final entities = await ref
            .read(entitiesRepositoryProvider)
            .entitiesOf(widget.projectId);
        if (!mounted) return;
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const AlertDialog(
            content: Row(
              children: [
                SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 16),
                Expanded(child: Text('正在读稿，抽人物与关系…')),
              ],
            ),
          ),
        );
        try {
          final result = await LlmClient(ai.config).extract(
            text: text,
            knownNames: entities.map((e) => e.name).toList(),
            projectTitle: '旧稿',
          );
          final candidateDrafts = _candidateDrafts(result);
          final chapterId = createdIds.isEmpty ? null : createdIds.first;
          if (chapterId != null && candidateDrafts.isNotEmpty) {
            await ref.read(entitiesRepositoryProvider).replaceCandidates(
                  projectId: widget.projectId,
                  chapterId: chapterId,
                  drafts: candidateDrafts,
                );
          }
          if (!mounted) return;
          Navigator.of(context).pop();
          final navigated = await _afterExtraction(candidateDrafts.length);
          if (navigated) return;
        } catch (error) {
          if (!mounted) return;
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('AI 抽取失败：$error')),
          );
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  /// AI 抽取结果 → 待确认候选（不直接写图谱，等作者逐条确认）。
  List<ExtractionCandidateDraft> _candidateDrafts(AiExtraction extraction) {
    final drafts = <ExtractionCandidateDraft>[];
    for (final entity in extraction.entities) {
      drafts.add(
        ExtractionCandidateDraft(
          kind: 'entity',
          payload: {
            'name': entity.name,
            'kind': entity.kind.key,
            'aliases': entity.aliases,
            'summary': entity.summary,
          },
        ),
      );
    }
    for (final relation in extraction.relations) {
      drafts.add(
        ExtractionCandidateDraft(
          kind: 'relation',
          payload: {
            'from': relation.from,
            'to': relation.to,
            'kind': relation.kind,
            'evidence': relation.note,
          },
          evidence: relation.note,
        ),
      );
    }
    return drafts;
  }

  /// 抽取后的收尾提示。返回 true 表示已经跳去候选页，调用方不必再 pop。
  Future<bool> _afterExtraction(int count) async {
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 没有从这份稿子里抽出新的人物或关系')),
      );
      return false;
    }
    final navigated = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('抽取完成'),
        content: Text('已生成 $count 条待确认候选。它们不会直接写进图谱——'
            '到候选页逐条接受或拒绝，误判的当场去掉。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('稍后处理')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('去看候选')),
        ],
      ),
    );
    if (!mounted) return false;
    if (navigated == true) {
      context.go('/p/${widget.projectId}/candidates');
      return true;
    }
    return false;
  }
}
