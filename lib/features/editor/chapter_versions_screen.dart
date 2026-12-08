import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/text/entity_matcher.dart';
import '../../providers.dart';
import 'chapter_ux_helpers.dart';

/// 章节历史版本：预览、恢复、删除。
///
/// 恢复会先把当前正文另存成一个手动版本，再把旧正文写回章节，
/// 所以「恢复」这一步本身也能被撤销。
class ChapterVersionsScreen extends ConsumerStatefulWidget {
  const ChapterVersionsScreen({
    super.key,
    required this.chapterId,
    required this.projectId,
  });

  final int chapterId;
  final int projectId;

  @override
  ConsumerState<ChapterVersionsScreen> createState() =>
      _ChapterVersionsScreenState();
}

class _ChapterVersionsScreenState extends ConsumerState<ChapterVersionsScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final chapter = ref.watch(chapterProvider(widget.chapterId)).value;
    final versionsAsync = ref.watch(chapterVersionsProvider(widget.chapterId));
    final list = versionsAsync.value;
    final versions = list == null ? null : sortVersionsNewestFirst(list);

    return Scaffold(
      appBar: AppBar(
        title: Text(chapter == null || chapter.title.isEmpty
            ? '历史版本'
            : '${chapter.title} · 历史版本'),
        actions: [
          IconButton(
            tooltip: '把当前正文存成一个版本',
            onPressed: _busy || chapter == null
                ? null
                : () => _snapshot(chapter, manual: true),
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: versions == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : versions.isEmpty
              ? EmptyState(
                  icon: Icons.history_toggle_off_outlined,
                  title: '还没有历史版本',
                  description: '在正文里编辑时会自动留存旧稿；'
                      '也可以点右上角的保存图标，把当前正文存成一个手动版本。',
                  action: chapter == null
                      ? null
                      : OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => _snapshot(chapter, manual: true),
                          child: const Text('保存当前正文'),
                        ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  itemCount: versions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _VersionTile(
                    version: versions[index],
                    current: index == 0,
                    busy: _busy,
                    onPreview: () => _preview(versions[index]),
                    onRestore: chapter == null
                        ? null
                        : () => _restore(versions[index], chapter),
                    onDelete: () => _delete(versions[index]),
                  ),
                ),
    );
  }

  /// 把章节当前正文留一份快照。恢复之前也会走这里。
  Future<void> _snapshot(Chapter chapter, {required bool manual}) async {
    final body = chapter.body;
    if (body.trim().isEmpty) {
      _toast('正文还是空的，没什么可存的');
      return;
    }
    setState(() => _busy = true);
    await ref.read(chaptersRepositoryProvider).recordChapterVersion(
          chapterId: chapter.id,
          projectId: widget.projectId,
          body: body,
          source: manual ? 'manual' : 'auto',
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(manual ? '已存为一个手动版本' : '已留存自动版本');
  }

  Future<void> _restore(ChapterVersion version, Chapter chapter) async {
    if (version.body == chapter.body) {
      _toast('这一版和当前正文一样，不用恢复');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('恢复这一版？'),
        content: Text(
          '当前正文会先另存为一个手动版本，然后把这一版写回章节。\n\n'
          '${version.source == 'manual' ? '手动保存' : '自动留存'} · '
          '${version.wordCount} 字 · ${versionStamp(version.createdAt)}',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('恢复')),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    final body = version.body;
    // 先给当前正文留底，再覆盖
    await ref.read(chaptersRepositoryProvider).recordChapterVersion(
          chapterId: chapter.id,
          projectId: widget.projectId,
          body: chapter.body,
          source: 'manual',
        );
    await ref
        .read(chaptersRepositoryProvider)
        .saveChapterBody(chapter.id, body);
    // 正文换了，实体提及和段落索引要跟着重建（与正文编辑页保存时的顺序一致）
    final entities =
        await ref.read(entitiesRepositoryProvider).entitiesOf(widget.projectId);
    final spans = EntityMatcher(entities).scan(body);
    await ref
        .read(chaptersRepositoryProvider)
        .replaceMentions(chapter.id, spans);
    await ref.read(chaptersRepositoryProvider).reindexParagraphs(
          chapterId: chapter.id,
          projectId: widget.projectId,
          body: body,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _toast('已恢复到 ${versionStamp(version.createdAt)} 的版本');
    // 章节数据变了，退回正文时由 provider 自动刷新
    Navigator.of(context).pop();
  }

  Future<void> _delete(ChapterVersion version) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删掉这个版本？'),
        content: Text(
          '${versionStamp(version.createdAt)} · ${version.wordCount} 字。'
          '删掉之后就找不回来了。',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(chaptersRepositoryProvider).deleteVersion(version.id);
    if (mounted) _toast('已删掉那个版本');
  }

  Future<void> _preview(ChapterVersion version) async {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${versionStamp(version.createdAt)} · ${version.wordCount} 字',
                        style: context.texts.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: SelectableText(
                    version.body.isEmpty ? '（这一版是空的）' : version.body,
                    style: const TextStyle(fontSize: 14, height: 1.75),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.version,
    required this.current,
    required this.busy,
    required this.onPreview,
    required this.onRestore,
    required this.onDelete,
  });

  final ChapterVersion version;
  final bool current;
  final bool busy;
  final VoidCallback onPreview;
  final VoidCallback? onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final manual = version.source == 'manual';
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onPreview,
            borderRadius: BorderRadius.circular(Radii.sm),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      TagPill(
                        label: versionSourceLabel(version.source),
                        color: manual ? Mo.gold : context.muted,
                      ),
                      const SizedBox(width: 8),
                      Text(versionStamp(version.createdAt),
                          style: context.texts.titleSmall),
                      if (current) ...[
                        const SizedBox(width: 8),
                        TagPill(label: '当前', color: Mo.jade),
                      ],
                      const Spacer(),
                      Text('${version.wordCount} 字',
                          style: context.texts.labelSmall),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    excerpt(version.body, max: 80),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: onPreview,
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('预览'),
                ),
                TextButton.icon(
                  onPressed: busy ? null : onRestore,
                  icon: const Icon(Icons.restore, size: 16),
                  label: const Text('恢复'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: '删除这个版本',
                  onPressed: busy ? null : onDelete,
                  icon: Icon(Icons.delete_outline,
                      size: 18, color: context.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
