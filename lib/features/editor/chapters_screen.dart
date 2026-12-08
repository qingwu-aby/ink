import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/taxonomy.dart';
import '../../providers.dart';
import 'chapter_ux_helpers.dart';

/// 章节列表：可拖拽重排，每行带场景 / 未处理审校 / 出场实体三个徽标。
class ChaptersScreen extends ConsumerStatefulWidget {
  const ChaptersScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ChaptersScreen> createState() => _ChaptersScreenState();
}

enum _ChapterAction { versions, delete }

class _ChaptersScreenState extends ConsumerState<ChaptersScreen> {
  /// 拖拽结束、数据库落盘之前的本地顺序（章节 id）。流追上来后自动清空。
  List<int>? _pendingOrder;

  /// 按章统计「出场实体数」的小缓存：正文提及流没变就不重算。
  List<Mention>? _mentionSource;
  Map<int, int> _entityCounts = const {};

  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value;
    final stats =
        ref.watch(statsProvider(widget.projectId)).value ?? ProjectStats.empty;
    if (chapters == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final ordered = _orderedChapters(chapters);
    final sceneCounts =
        ref.watch(sceneCountsProvider(widget.projectId)).value ??
            const <int, int>{};
    final reviewCounts =
        ref.watch(openReviewIssueCountsProvider(widget.projectId)).value ??
            const <int, int>{};
    final mentions = ref.watch(mentionsProvider(widget.projectId)).value ??
        const <Mention>[];
    final entityCounts = _countEntitiesByChapter(mentions);

    return Scaffold(
      body: chapters.isEmpty
          ? EmptyState(
              icon: Icons.edit_note_outlined,
              title: '还没有章节',
              description: '新写一章，或者把已经写好的 txt / md 稿子导进来。',
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: _newChapter,
                    child: const Text('新建章节'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () =>
                        context.push('/p/${widget.projectId}/import'),
                    child: const Text('导入旧稿'),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              buildDefaultDragHandles: false,
              header: _Header(
                chapterCount: chapters.length,
                wordCount: stats.wordCount,
                onForeshadow: _openForeshadow,
                onImport: () => context.push('/p/${widget.projectId}/import'),
                onImportOutline: () =>
                    context.push('/p/${widget.projectId}/import-outline'),
                onOutline: () => context.push('/p/${widget.projectId}/outline'),
              ),
              itemCount: ordered.length,
              onReorder: (oldIndex, newIndex) =>
                  _reorder(ordered, oldIndex, newIndex),
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                child: child,
              ),
              itemBuilder: (context, index) {
                final chapter = ordered[index];
                final status = ChapterStatus.parse(chapter.status);
                return _ChapterTile(
                  key: ValueKey(chapter.id),
                  chapter: chapter,
                  dragIndex: index,
                  status: status,
                  sceneCount: sceneCounts[chapter.id] ?? 0,
                  reviewCount: reviewCounts[chapter.id] ?? 0,
                  entityCount: entityCounts[chapter.id] ?? 0,
                  onTap: () => context
                      .push('/p/${widget.projectId}/chapter/${chapter.id}'),
                  onLongPress: () => _showActions(chapter),
                  onAction: (action) => _runAction(action, chapter),
                );
              },
            ),
      floatingActionButton: chapters.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: _newChapter,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              child: const Icon(Icons.add),
            ),
    );
  }

  /// 拖拽后先用本地顺序显示，等 `watchChapters` 的新一轮数据到了再交还给它。
  List<Chapter> _orderedChapters(List<Chapter> chapters) {
    final pending = _pendingOrder;
    if (pending == null) return chapters;
    final currentIds =
        chapters.map((chapter) => chapter.id).toList(growable: false);
    if (listEquals(currentIds, pending)) {
      _pendingOrder = null; // 流已经追上本地顺序
      return chapters;
    }
    final byId = {for (final chapter in chapters) chapter.id: chapter};
    final reordered = <Chapter>[];
    for (final id in pending) {
      final chapter = byId[id];
      if (chapter != null) reordered.add(chapter);
    }
    if (reordered.length != chapters.length) {
      _pendingOrder = null; // 期间有章节增删，放弃本地顺序
      return chapters;
    }
    return reordered;
  }

  /// 每章出现在正文里的不同实体数。`mentionCounts` 是按实体聚合的，这里得按章算。
  Map<int, int> _countEntitiesByChapter(List<Mention> mentions) {
    if (identical(_mentionSource, mentions)) return _entityCounts;
    final seen = <int, Set<int>>{};
    for (final mention in mentions) {
      seen.putIfAbsent(mention.chapterId, () => <int>{}).add(mention.entityId);
    }
    _mentionSource = mentions;
    _entityCounts = {
      for (final entry in seen.entries) entry.key: entry.value.length
    };
    return _entityCounts;
  }

  Future<void> _reorder(
      List<Chapter> ordered, int oldIndex, int newIndex) async {
    final ids = ordered.map((chapter) => chapter.id).toList(growable: false);
    final next = reorderChapterIds(ids, oldIndex, newIndex);
    if (listEquals(ids, next)) return;

    setState(() => _pendingOrder = next);
    final ok = await ref
        .read(chaptersRepositoryProvider)
        .reorderChapters(widget.projectId, next);
    if (!mounted) return;
    if (!ok) {
      // 数据库拒绝了这次重排（比如期间章节增删过），退回原顺序并说明原因
      setState(() => _pendingOrder = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('章节顺序没能保存，已恢复原顺序。再拖一次试试。')),
      );
    }
  }

  Future<void> _newChapter() async {
    final index = await ref
        .read(chaptersRepositoryProvider)
        .nextChapterIndex(widget.projectId);
    final id = await ref
        .read(chaptersRepositoryProvider)
        .createChapter(projectId: widget.projectId, title: '第 $index 章');
    if (mounted) context.push('/p/${widget.projectId}/chapter/$id');
  }

  void _openForeshadow() => context.push('/p/${widget.projectId}/foreshadows');

  void _openVersions(Chapter chapter) =>
      context.push('/p/${widget.projectId}/chapter/${chapter.id}/versions');

  Future<void> _runAction(_ChapterAction action, Chapter chapter) async {
    switch (action) {
      case _ChapterAction.versions:
        _openVersions(chapter);
        break;
      case _ChapterAction.delete:
        await _deleteChapter(chapter);
        break;
    }
  }

  /// 和正文编辑页的删除确认保持一致：说清楚正文和提及会一起没。
  Future<void> _deleteChapter(Chapter chapter) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这一章？'),
        content: Text(
          '「${chapter.title.isEmpty ? '第 ${chapter.index} 章' : chapter.title}」'
          '的正文和这一章的实体提及都会一起删掉。',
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
    if (ok != true || !mounted) return;
    await ref.read(chaptersRepositoryProvider).deleteChapter(chapter.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              '已删除「${chapter.title.isEmpty ? '第 ${chapter.index} 章' : chapter.title}」')),
    );
  }

  /// 长按弹出的快捷菜单，和行尾 ⋮ 菜单是同一套动作。
  Future<void> _showActions(Chapter chapter) async {
    final action = await showModalBottomSheet<_ChapterAction>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.history, size: 20),
              title: const Text('历史版本'),
              onTap: () => Navigator.pop(context, _ChapterAction.versions),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '删除章节',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.pop(context, _ChapterAction.delete),
            ),
          ],
        ),
      ),
    );
    if (action != null && mounted) await _runAction(action, chapter);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.chapterCount,
    required this.wordCount,
    required this.onForeshadow,
    required this.onImport,
    required this.onImportOutline,
    required this.onOutline,
  });

  final int chapterCount;
  final int wordCount;
  final VoidCallback onForeshadow;
  final VoidCallback onImport;
  final VoidCallback onImportOutline;
  final VoidCallback onOutline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          Text('$chapterCount 章', style: context.texts.titleMedium),
          const SizedBox(width: 8),
          Text('· ${formatCount(wordCount)} 字', style: context.texts.bodySmall),
          const Spacer(),
          IconButton(
            tooltip: '伏笔',
            onPressed: onForeshadow,
            icon: const Icon(Icons.link_outlined, size: 18),
          ),
          TextButton.icon(
            onPressed: onOutline,
            icon: const Icon(Icons.checklist_rtl, size: 16),
            label: const Text('章纲'),
          ),
          PopupMenuButton<String>(
            tooltip: '导入',
            onSelected: (value) {
              if (value == 'text') onImport();
              if (value == 'outline') onImportOutline();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'text', child: Text('导入旧稿（txt/md）')),
              PopupMenuItem(value: 'outline', child: Text('导入大纲（含 docx）')),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.file_download_outlined, size: 16),
                  SizedBox(width: 4),
                  Text('导入'),
                  Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    super.key,
    required this.chapter,
    required this.dragIndex,
    required this.status,
    required this.sceneCount,
    required this.reviewCount,
    required this.entityCount,
    required this.onTap,
    required this.onLongPress,
    required this.onAction,
  });

  final Chapter chapter;
  final int dragIndex;
  final ChapterStatus status;
  final int sceneCount;
  final int reviewCount;
  final int entityCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<_ChapterAction> onAction;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (status) {
      ChapterStatus.draft => context.muted,
      ChapterStatus.revising => Mo.gold,
      ChapterStatus.done => Mo.jade,
    };
    final hasBadges = sceneCount > 0 || reviewCount > 0 || entityCount > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: context.border),
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(Radii.sm),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    '${chapter.index}',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: context.muted,
                      fontFamily: Serif.family,
                      fontFamilyFallback: Serif.fallback,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chapter.title.isEmpty
                                  ? '第 ${chapter.index} 章'
                                  : chapter.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${chapter.wordCount}',
                              style: context.texts.labelSmall),
                        ],
                      ),
                      if (chapter.body.trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          excerpt(chapter.body, max: 46),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodySmall,
                        ),
                      ],
                      if (hasBadges) ...[
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (sceneCount > 0)
                              TagPill(
                                label: '$sceneCount 场景',
                                icon: Icons.view_agenda_outlined,
                                color: Mo.jade,
                              ),
                            if (reviewCount > 0)
                              TagPill(
                                label: '$reviewCount 待修',
                                icon: Icons.report_outlined,
                                color: Mo.vermilion,
                              ),
                            if (entityCount > 0)
                              TagPill(
                                label: '$entityCount 实体',
                                icon: Icons.groups_outlined,
                                color: Mo.indigo,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                        color: statusColor, shape: BoxShape.circle),
                  ),
                ),
                ReorderableDelayedDragStartListener(
                  index: dragIndex,
                  child: Tooltip(
                    message: '长按拖动排序',
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 2, 2, 2),
                      child: Icon(Icons.drag_indicator,
                          size: 18, color: context.muted),
                    ),
                  ),
                ),
                PopupMenuButton<_ChapterAction>(
                  tooltip: '更多',
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.more_vert, size: 18, color: context.muted),
                  onSelected: onAction,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _ChapterAction.versions,
                      child: Text('历史版本'),
                    ),
                    PopupMenuItem(
                      value: _ChapterAction.delete,
                      child: Text('删除'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
