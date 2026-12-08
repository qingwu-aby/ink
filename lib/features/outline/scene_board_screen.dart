import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';

// ───────────────────────── 纯逻辑（供 test/outline_helpers_test.dart 直接调用） ─────────────────────────

/// 场景状态只有三档，点 chip 时按这个环序推进：
/// 待写 → 已覆盖（写过了但可能还要改）→ 定稿（不再动）。
/// 用「循环」而不是下拉，是为了在卡板上单手点一下就能推进度。
const List<String> sceneStatusKeys = ['planned', 'written', 'done'];

String sceneStatusLabel(String key) => switch (key) {
      'written' => '已覆盖',
      'done' => '定稿',
      _ => '待写',
    };

/// 下一档状态；未知状态也安全地落回第一档（脏数据不至于把状态机卡死）。
String nextSceneStatus(String current) {
  final index = sceneStatusKeys.indexOf(current);
  return sceneStatusKeys[(index + 1) % sceneStatusKeys.length];
}

/// 三要素缺任意一项就算「没排明白」。板上的「只看未填」开关靠它过滤，
/// 因为卡板的核心用途就是逼作者把每一格的冲突补出来。
bool sceneNeedsWork(Scene scene) =>
    scene.goal.trim().isEmpty ||
    scene.conflict.trim().isEmpty ||
    scene.outcome.trim().isEmpty;

/// 卡板本地过滤：搜索命中标题 / 三要素 / 视角 / 备注。
/// 之所以在本地过滤而不是查库，是因为卡板已经订阅了整项目的场景流，
/// 过滤只影响呈现，不应该打断拖拽之外的编辑。
List<Scene> filterScenes(
  List<Scene> scenes, {
  String query = '',
  bool onlyNeedingWork = false,
}) {
  final keyword = query.trim();
  return scenes.where((scene) {
    if (onlyNeedingWork && !sceneNeedsWork(scene)) return false;
    if (keyword.isEmpty) return true;
    return scene.title.contains(keyword) ||
        scene.goal.contains(keyword) ||
        scene.conflict.contains(keyword) ||
        scene.outcome.contains(keyword) ||
        scene.pov.contains(keyword) ||
        scene.note.contains(keyword);
  }).toList();
}

/// 一章 + 它名下的场景卡。空章也保留，作者可以在板上直接往空章里加卡。
class SceneBoardGroup {
  const SceneBoardGroup({required this.chapter, required this.scenes});

  final Chapter chapter;
  final List<Scene> scenes;
}

/// 按章节把场景分组：章按 index 升序，章内场景按 index、再按 id 升序。
/// 章内顺序必须和数据库里的 index 一致，否则拖拽落定后列表会「跳回去」。
List<SceneBoardGroup> groupScenesByChapter(
  List<Scene> scenes,
  List<Chapter> chapters,
) {
  final byChapter = <int, List<Scene>>{};
  for (final scene in scenes) {
    byChapter.putIfAbsent(scene.chapterId, () => <Scene>[]).add(scene);
  }
  final orderedChapters = [...chapters]
    ..sort((a, b) => a.index.compareTo(b.index));
  return [
    for (final chapter in orderedChapters)
      SceneBoardGroup(
        chapter: chapter,
        scenes: [...?byChapter[chapter.id]]..sort((a, b) {
            final byIndex = a.index.compareTo(b.index);
            return byIndex != 0 ? byIndex : a.id.compareTo(b.id);
          }),
      ),
  ];
}

/// 卡片上状态 chip 的取色；深色主题提亮一点，避免墨绿/暗金在夜底上看不清。
Color sceneStatusColor(String status, Brightness brightness) {
  final base = switch (status) {
    'written' => Mo.gold,
    'done' => Mo.jade,
    _ => Mo.inkMuted,
  };
  return brightness == Brightness.dark
      ? Color.lerp(base, Colors.white, 0.35)!
      : base;
}

// ───────────────────────────────────── 页面 ─────────────────────────────────────

/// 场景卡板：按章节分组的「卡片墙」，支持拖拽重排、筛选、就地编辑。
/// 独立成页而不是塞进项目 Tab，是因为卡板需要横向上把一章的多个场景铺开看。
class SceneBoardScreen extends ConsumerStatefulWidget {
  const SceneBoardScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<SceneBoardScreen> createState() => _SceneBoardScreenState();
}

class _SceneBoardScreenState extends ConsumerState<SceneBoardScreen> {
  String _query = '';
  bool _onlyNeedingWork = false;

  /// 折叠起来的章节 id；默认全展开，因为第一眼就该看到全部卡面。
  final Set<int> _collapsed = <int>{};

  bool get _filtering => _query.trim().isNotEmpty || _onlyNeedingWork;

  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value;
    final scenes = ref.watch(scenesProvider(widget.projectId)).value;
    final counts = ref.watch(sceneCountsProvider(widget.projectId)).value ??
        const <int, int>{};

    return Scaffold(
      appBar: AppBar(
        title: const Text('场景卡板'),
        actions: [
          if (chapters != null && chapters.isNotEmpty)
            IconButton(
              tooltip: '新建场景卡',
              icon: const Icon(Icons.add),
              onPressed: () => _openCreate(chapters),
            ),
        ],
      ),
      body: _buildBody(context, chapters, scenes, counts),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<Chapter>? chapters,
    List<Scene>? scenes,
    Map<int, int> counts,
  ) {
    if (chapters == null || scenes == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (chapters.isEmpty) {
      return const EmptyState(
        icon: Icons.view_kanban_outlined,
        title: '还没有章节',
        description: '场景卡挂在章节上。先在「章节」里写下一章，再回卡板把这一章拆成 2~5 个场景。',
      );
    }
    if (scenes.isEmpty) {
      return EmptyState(
        icon: Icons.note_add_outlined,
        title: '还没有场景卡',
        description: '一章只写一个大段落很难改。先把这一章拆成几个「目标—冲突—结果」都清楚的小场景。',
        action: FilledButton.icon(
          onPressed: () => _openCreate(chapters),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('从章节里挑一章开始'),
        ),
      );
    }

    final groups = <SceneBoardGroup>[
      for (final group in groupScenesByChapter(scenes, chapters))
        if (group.scenes.isNotEmpty) group,
    ];
    final needingWork = scenes.where(sceneNeedsWork).length;

    return Column(
      children: [
        _buildFilterBar(context, scenes.length, needingWork),
        Expanded(child: _buildGroups(context, groups, counts)),
      ],
    );
  }

  Widget _buildFilterBar(BuildContext context, int total, int needingWork) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: '搜索场景标题、目标、冲突…',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.trim().isEmpty
                  ? null
                  : IconButton(
                      tooltip: '清空搜索',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _query = ''),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  _filtering
                      ? '共 $total 张 · $needingWork 张缺要素'
                      : '$total 张场景卡 · $needingWork 张缺要素',
                  style:
                      theme.textTheme.bodySmall?.copyWith(color: context.muted),
                ),
              ),
              Switch.adaptive(
                value: _onlyNeedingWork,
                onChanged: (value) => setState(() => _onlyNeedingWork = value),
              ),
              Text('只看未填三要素', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroups(
    BuildContext context,
    List<SceneBoardGroup> groups,
    Map<int, int> counts,
  ) {
    final filtering = _filtering;
    final visible = <SceneBoardGroup>[];
    for (final group in groups) {
      if (!filtering) {
        visible.add(group);
        continue;
      }
      final matched = filterScenes(
        group.scenes,
        query: _query,
        onlyNeedingWork: _onlyNeedingWork,
      );
      // 筛选时没有命中的章直接不渲染，否则一屏全是空壳章。
      if (matched.isNotEmpty) {
        visible.add(SceneBoardGroup(chapter: group.chapter, scenes: matched));
      }
    }
    if (visible.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('没有匹配的场景卡', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '换个关键词，或关掉「只看未填」。',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: context.muted),
            ),
            TextButton(
              onPressed: () => setState(() {
                _query = '';
                _onlyNeedingWork = false;
              }),
              child: const Text('清空筛选'),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: visible.length,
      itemBuilder: (context, index) =>
          _buildGroup(context, visible[index], counts),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    SceneBoardGroup group,
    Map<int, int> counts,
  ) {
    final chapter = group.chapter;
    final collapsed = _collapsed.contains(chapter.id);
    final total = counts[chapter.id] ?? group.scenes.length;
    final matched = _filtering ? group.scenes.length : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: () => setState(() {
              if (!_collapsed.remove(chapter.id)) _collapsed.add(chapter.id);
            }),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
              child: Row(
                children: [
                  Icon(
                    collapsed ? Icons.chevron_right : Icons.expand_more,
                    size: 18,
                    color: context.muted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      chapter.title.trim().isEmpty
                          ? '第 ${chapter.index} 章'
                          : '第 ${chapter.index} 章 · ${chapter.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TagPill(
                    label: matched == null ? '$total 张' : '$matched / $total 张',
                    color: Mo.gold,
                  ),
                  IconButton(
                    tooltip: '在本章加一张场景卡',
                    icon: const Icon(Icons.add, size: 18),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 34, minHeight: 34),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _openCreateFor(chapter),
                  ),
                ],
              ),
            ),
          ),
          if (!collapsed) ...[
            Divider(height: 1, thickness: 1, color: context.border),
            if (group.scenes.isEmpty)
              _buildEmptyChapterHint(context, chapter)
            else if (_filtering)
              // 筛选态禁用拖拽：reorderScenes 需要整章的全量 id，
              // 只对可见子集排序会让数据库静默拒绝（顺序错乱又看不到提示）。
              Column(
                children: [
                  for (var i = 0; i < group.scenes.length; i++)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        i == 0 ? 8 : 0,
                        10,
                        0,
                      ),
                      child: _SceneCard(
                        scene: group.scenes[i],
                        position: i,
                        onEdit: () => _editScene(group.scenes[i]),
                        onCycleStatus: () => _cycleStatus(group.scenes[i]),
                      ),
                    ),
                ],
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                buildDefaultDragHandles: false,
                itemCount: group.scenes.length,
                proxyDecorator: (child, index, animation) => Material(
                  elevation: 6,
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(Radii.sm),
                  child: child,
                ),
                // 用 onReorderItem 而不是已弃用的 onReorder：它的 newIndex 已经把
                // 「被拖走的那一项」算掉了，不需要再手动 -1，少一处易错的下标修正。
                onReorderItem: (oldIndex, newIndex) => _reorder(
                  chapter.id,
                  group.scenes,
                  oldIndex,
                  newIndex,
                  alreadyAdjusted: true,
                ),
                itemBuilder: (context, index) {
                  final scene = group.scenes[index];
                  return Padding(
                    key: ValueKey('scene-${scene.id}'),
                    padding: EdgeInsets.only(
                        bottom: index == group.scenes.length - 1 ? 0 : 8),
                    child: ReorderableDelayedDragStartListener(
                      index: index,
                      child: _SceneCard(
                        scene: scene,
                        position: index,
                        onEdit: () => _editScene(scene),
                        onCycleStatus: () => _cycleStatus(scene),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyChapterHint(BuildContext context, Chapter chapter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Row(
        children: [
          Text(
            '本章还没有场景卡',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: context.muted),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => _openCreateFor(chapter),
            child: const Text('加一张'),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreate(List<Chapter> chapters) async {
    Chapter? target;
    if (chapters.length == 1) {
      target = chapters.first;
    } else {
      target = await showModalBottomSheet<Chapter>(
        context: context,
        useSafeArea: true,
        builder: (_) => _ChapterPickerSheet(chapters: chapters),
      );
    }
    if (target == null || !mounted) return;
    await showSceneEditor(
      context,
      projectId: widget.projectId,
      chapterId: target.id,
    );
  }

  Future<void> _openCreateFor(Chapter chapter) => showSceneEditor(context,
      projectId: widget.projectId, chapterId: chapter.id);

  Future<void> _editScene(Scene scene) => showSceneEditor(
        context,
        projectId: widget.projectId,
        chapterId: scene.chapterId,
        scene: scene,
      );

  /// 点 chip 循环状态。数据库的 updatedAt 由 updateScene 负责刷新，这里只管 status。
  Future<void> _cycleStatus(Scene scene) async {
    final next = nextSceneStatus(scene.status);
    await ref
        .read(plotRepositoryProvider)
        .updateScene(scene.copyWith(status: next));
  }

  /// 拖拽落定后按新顺序写回 index。注意 ReorderableListView 的 newIndex
  /// 是「插入位」，向下拖动时要先减 1 才是数组里的目标下标。
  Future<void> _reorder(
    int chapterId,
    List<Scene> chapterScenes,
    int oldIndex,
    int newIndex, {
    bool alreadyAdjusted = false,
  }) async {
    var target = newIndex;
    if (!alreadyAdjusted && target > oldIndex) target -= 1;
    if (target == oldIndex) return;
    final ordered = [...chapterScenes];
    final moved = ordered.removeAt(oldIndex);
    ordered.insert(target, moved);
    await ref
        .read(plotRepositoryProvider)
        .reorderScenes(chapterId, [for (final scene in ordered) scene.id]);
  }
}

// ───────────────────────────────────── 卡片 ─────────────────────────────────────

class _SceneCard extends StatelessWidget {
  const _SceneCard({
    required this.scene,
    required this.position,
    required this.onEdit,
    required this.onCycleStatus,
  });

  final Scene scene;
  final int position;
  final VoidCallback onEdit;
  final VoidCallback onCycleStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = sceneStatusColor(scene.status, theme.brightness);
    final title = scene.title.trim().isEmpty ? '未命名场景' : scene.title.trim();

    return Container(
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border.withValues(alpha: 0.8)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '${position + 1}',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: context.muted),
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
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          GestureDetector(
                            onTap: onCycleStatus,
                            child: TagPill(
                              label: sceneStatusLabel(scene.status),
                              color: tone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      _elementLine(context, '目标', scene.goal),
                      _elementLine(context, '冲突', scene.conflict),
                      _elementLine(context, '结果', scene.outcome),
                      if (scene.pov.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'POV · ${scene.pov.trim()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: context.soft),
                        ),
                      ],
                      if (scene.note.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          scene.note.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: context.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.drag_indicator,
                  size: 16,
                  color: context.muted.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 三要素逐行排；空的那行用灰字「未填」而不是隐藏，
  /// 这样扫一眼就能数出还有几格没想清楚。
  Widget _elementLine(BuildContext context, String label, String value) {
    final filled = value.trim().isNotEmpty;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: context.muted),
            ),
          ),
          Expanded(
            child: Text(
              filled ? value.trim() : '未填',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: filled
                    ? context.soft
                    : context.muted.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────── 新建选章 ───────────────────────────────────

class _ChapterPickerSheet extends StatelessWidget {
  const _ChapterPickerSheet({required this.chapters});

  final List<Chapter> chapters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('从哪一章开始？', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 2),
              Text(
                '场景卡会挂到选中的章节下，落定后可再拖拽重排。',
                style:
                    theme.textTheme.bodySmall?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              return ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Radii.sm)),
                leading: Text(
                  '${chapter.index}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: context.muted),
                ),
                title: Text(
                  chapter.title.trim().isEmpty ? '未命名章节' : chapter.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text('${chapter.wordCount} 字'),
                onTap: () => Navigator.of(context).pop(chapter),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────────────── 编辑 Sheet ─────────────────────────────────────

Future<void> showSceneEditor(
  BuildContext context, {
  required int projectId,
  required int chapterId,
  Scene? scene,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SceneEditorSheet(
      projectId: projectId,
      chapterId: chapterId,
      scene: scene,
    ),
  );
}

class _SceneEditorSheet extends ConsumerStatefulWidget {
  const _SceneEditorSheet({
    required this.projectId,
    required this.chapterId,
    this.scene,
  });

  final int projectId;
  final int chapterId;
  final Scene? scene;

  @override
  ConsumerState<_SceneEditorSheet> createState() => _SceneEditorSheetState();
}

class _SceneEditorSheetState extends ConsumerState<_SceneEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _goal;
  late final TextEditingController _conflict;
  late final TextEditingController _outcome;
  late final TextEditingController _pov;
  late final TextEditingController _note;
  late String _status;
  bool _saving = false;

  bool get _isNew => widget.scene == null;

  @override
  void initState() {
    super.initState();
    final scene = widget.scene;
    _title = TextEditingController(text: scene?.title ?? '');
    _goal = TextEditingController(text: scene?.goal ?? '');
    _conflict = TextEditingController(text: scene?.conflict ?? '');
    _outcome = TextEditingController(text: scene?.outcome ?? '');
    _pov = TextEditingController(text: scene?.pov ?? '');
    _note = TextEditingController(text: scene?.note ?? '');
    _status = scene?.status ?? 'planned';
  }

  @override
  void dispose() {
    _title.dispose();
    _goal.dispose();
    _conflict.dispose();
    _outcome.dispose();
    _pov.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isNew ? '新建场景卡' : '编辑场景卡',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 2),
            Text(
              '目标、冲突、结果三行写清楚，这一场戏就有骨头了。',
              style: theme.textTheme.bodySmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16),
            _field('标题', _title, hint: '例如：柴房夜谈'),
            _field('目标', _goal, hint: '这场戏里主角想拿到什么？', maxLines: 2),
            _field('冲突', _conflict, hint: '谁/什么在阻止他？', maxLines: 2),
            _field('结果', _outcome, hint: '这场戏结束时局面变成什么样？', maxLines: 2),
            _field('视角（POV）', _pov, hint: '谁的视角在讲这场戏'),
            const SizedBox(height: 2),
            Text('状态',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: context.muted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in sceneStatusKeys)
                  _SelectChip(
                    label: sceneStatusLabel(key),
                    color: sceneStatusColor(key, theme.brightness),
                    selected: _status == key,
                    onTap: () => setState(() => _status = key),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _field('备注', _note, maxLines: 3, hint: '伏笔、待查资料、语气提示…'),
            const SizedBox(height: 2),
            Row(
              children: [
                if (!_isNew)
                  TextButton.icon(
                    onPressed: _saving ? null : _delete,
                    style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('删除'),
                  ),
                const Spacer(),
                OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? '保存中…' : '保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: 1,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }

  Future<void> _save() async {
    final scene = widget.scene;
    setState(() => _saving = true);
    try {
      if (scene == null) {
        final id = await ref.read(plotRepositoryProvider).createScene(
              projectId: widget.projectId,
              chapterId: widget.chapterId,
              title: _title.text.trim(),
              goal: _goal.text.trim(),
              conflict: _conflict.text.trim(),
              outcome: _outcome.text.trim(),
              pov: _pov.text.trim(),
              note: _note.text.trim(),
            );
        // createScene 不接 status（默认 planned），想直接标成「已覆盖/定稿」
        // 就回读这一行再 update，避免为一个小需求改 DAO 签名。
        if (_status != 'planned') {
          final rows = await ref
              .read(plotRepositoryProvider)
              .scenesOfChapter(widget.chapterId);
          for (final row in rows) {
            if (row.id == id) {
              await ref
                  .read(plotRepositoryProvider)
                  .updateScene(row.copyWith(status: _status));
              break;
            }
          }
        }
      } else {
        await ref.read(plotRepositoryProvider).updateScene(scene.copyWith(
              title: _title.text.trim(),
              goal: _goal.text.trim(),
              conflict: _conflict.text.trim(),
              outcome: _outcome.text.trim(),
              pov: _pov.text.trim(),
              note: _note.text.trim(),
              status: _status,
            ));
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final scene = widget.scene;
    if (scene == null) return;
    final confirmed = await _confirm(
      context,
      title: '删除场景卡？',
      message:
          '「${scene.title.trim().isEmpty ? '未命名场景' : scene.title}」会从卡板上移除，正文不受影响。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(plotRepositoryProvider).deleteScene(scene.id);
    if (mounted) Navigator.of(context).pop();
  }
}

/// 底部弹出的确认框：删除这类不可逆操作统一走它，避免误触。
Future<bool?> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '删除',
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

/// 单选 chip：状态、节拍类型、事件类型都用这套，选中靠底色+描边区分。
class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.xs),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.55) : context.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? color : context.soft,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
