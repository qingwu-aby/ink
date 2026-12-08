import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/outline/book_digest.dart';
import '../../providers.dart';

/// 总纲：整本书的「一个地方」。
///
/// 三层结构在这里第一次完整露出来——总纲（主题/主线/结局）→ 卷 → 章。
/// 上面两层是作者手写的意图，最下面一层（章纲概要）可以从正文回填，
/// 于是「总纲最后变成正文的总结」这件事在这里闭环：
/// 章概要 → 卷概要 → 总纲草稿，一路都是同一份正文长出来的。
class BookPlanScreen extends ConsumerStatefulWidget {
  const BookPlanScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<BookPlanScreen> createState() => _BookPlanScreenState();
}

class _BookPlanScreenState extends ConsumerState<BookPlanScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final plan = ref.watch(bookPlanProvider(widget.projectId)).value;
    final volumes = ref.watch(volumeCardsProvider(widget.projectId)).value ??
        const <VolumeCard>[];
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value ??
        const <Chapter>[];
    final cards = ref.watch(outlineCardsProvider(widget.projectId)).value ??
        const <ChapterOutlineCard>[];

    if (project == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final withOutline = cards.where((card) => card.hasContent).length;
    final withSummary =
        cards.where((card) => card.summary.trim().isNotEmpty).length;
    final unassigned = chapters.where((c) => c.volumeId == null).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('总纲'),
        actions: [
          IconButton(
            tooltip: '章纲',
            onPressed: () => context.push('/p/${widget.projectId}/outline'),
            icon: const Icon(Icons.format_list_numbered, size: 20),
          ),
          PopupMenuButton<String>(
            tooltip: '更多',
            enabled: !_busy,
            onSelected: _handleMenu,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'draft', child: Text('生成总纲草稿')),
              PopupMenuItem(value: 'summaries', child: Text('从正文回填章概要')),
              PopupMenuItem(
                  value: 'volume-summaries', child: Text('用章概要回填卷概要')),
              PopupMenuItem(value: 'outline', child: Text('去写章纲')),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final padding = width >= 900 ? 28.0 : 16.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(padding, 20, padding, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _IntentCard(
                      plan: plan,
                      onSave: _savePlan,
                    ),
                    const SizedBox(height: 16),
                    _VolumeSection(
                      volumes: volumes,
                      chapters: chapters,
                      cards: cards,
                      unassigned: unassigned,
                      busy: _busy,
                      onAdd: _addVolume,
                      onEdit: _editVolume,
                      onAssign: _assignChapters,
                      onClear: _clearVolume,
                      onDelete: _deleteVolume,
                      onReorder: _reorderVolumes,
                    ),
                    const SizedBox(height: 16),
                    _CoverageCard(
                      total: chapters.length,
                      withOutline: withOutline,
                      withSummary: withSummary,
                      onOpenOutline: () =>
                          context.push('/p/${widget.projectId}/outline'),
                      onBackfillSummaries: _backfillSummaries,
                    ),
                    const SizedBox(height: 16),
                    _DigestCard(
                      busy: _busy,
                      onDraft: _showDraft,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ───────────────────────────── 动作 ─────────────────────────────

  Future<void> _savePlan(
    String field,
    String value,
  ) async {
    await ref.read(outlineRepositoryProvider).saveBookPlan(
          projectId: widget.projectId,
          logline: field == 'logline' ? value : null,
          theme: field == 'theme' ? value : null,
          premise: field == 'premise' ? value : null,
          mainArc: field == 'mainArc' ? value : null,
          ending: field == 'ending' ? value : null,
          tone: field == 'tone' ? value : null,
          notes: field == 'notes' ? value : null,
        );
  }

  Future<void> _handleMenu(String value) async {
    switch (value) {
      case 'draft':
        await _showDraft();
        break;
      case 'summaries':
        await _backfillSummaries();
        break;
      case 'volume-summaries':
        await _backfillVolumeSummaries();
        break;
      case 'outline':
        if (mounted) context.push('/p/${widget.projectId}/outline');
        break;
    }
  }

  Future<void> _addVolume() async {
    final draft = await showModalBottomSheet<_VolumeDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _VolumeEditorSheet(),
    );
    if (draft == null) return;
    await ref.read(volumesRepositoryProvider).createVolume(
          projectId: widget.projectId,
          title: draft.title,
          goal: draft.goal,
          summary: draft.summary,
          wordBudget: draft.wordBudget,
          expectedChaptersMin: draft.expectedChaptersMin,
          expectedChaptersMax: draft.expectedChaptersMax,
          realmSpan: draft.realmSpan,
        );
  }

  Future<void> _editVolume(VolumeCard card) async {
    final draft = await showModalBottomSheet<_VolumeDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VolumeEditorSheet(initial: card),
    );
    if (draft == null) return;
    final row = await ref.read(volumesRepositoryProvider).volumeOf(card.id);
    if (row == null) return;
    await ref.read(volumesRepositoryProvider).updateVolume(row.copyWith(
          title: draft.title,
          goal: draft.goal,
          summary: draft.summary,
          wordBudget: draft.wordBudget,
          expectedChaptersMin: draft.expectedChaptersMin,
          expectedChaptersMax: draft.expectedChaptersMax,
          realmSpan: draft.realmSpan,
          status: draft.status,
        ));
  }

  Future<void> _assignChapters(VolumeCard card) async {
    final chapters =
        await ref.read(chaptersRepositoryProvider).chaptersOf(widget.projectId);
    final candidates =
        chapters.where((chapter) => chapter.volumeId != card.id).toList();
    if (candidates.isEmpty) {
      _toast('没有可以归进本卷的章节');
      return;
    }
    final picked = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChapterPickerSheet(
        title: '归入《${card.displayTitle}》',
        chapters: candidates,
      ),
    );
    if (picked == null || picked.isEmpty) return;
    await ref.read(volumesRepositoryProvider).assignChaptersToVolume(
          projectId: widget.projectId,
          chapterIds: picked,
          volumeId: card.id,
        );
    _toast('已把 ${picked.length} 章归入本卷');
  }

  Future<void> _clearVolume(VolumeCard card) async {
    final ok = await _confirm('把本卷的 ${card.chapterCount} 章收回「未分卷」？');
    if (!ok) return;
    final chapters =
        await ref.read(chaptersRepositoryProvider).chaptersOf(widget.projectId);
    final ids = [
      for (final chapter in chapters)
        if (chapter.volumeId == card.id) chapter.id,
    ];
    await ref.read(volumesRepositoryProvider).assignChaptersToVolume(
          projectId: widget.projectId,
          chapterIds: ids,
          volumeId: null,
        );
    _toast('本卷的章节已收回未分卷');
  }

  Future<void> _deleteVolume(VolumeCard card) async {
    final ok = await _confirm(
      '删除《${card.displayTitle}》？\n卷里的 ${card.chapterCount} 章不会被删，只会回到「未分卷」。',
    );
    if (!ok) return;
    await ref.read(volumesRepositoryProvider).deleteVolume(card.id);
    _toast('已删除本卷');
  }

  Future<void> _reorderVolumes(int oldIndex, int newIndex) async {
    final volumes =
        await ref.read(volumesRepositoryProvider).volumesOf(widget.projectId);
    if (oldIndex < 0 || oldIndex >= volumes.length) return;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    final ids = [for (final volume in volumes) volume.id];
    final moved = ids.removeAt(oldIndex);
    ids.insert(target.clamp(0, ids.length), moved);
    await ref
        .read(volumesRepositoryProvider)
        .reorderVolumes(widget.projectId, ids);
  }

  Future<void> _backfillSummaries() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final count = await ref
          .read(outlineRepositoryProvider)
          .backfillSummaries(widget.projectId);
      _toast(count == 0 ? '没有需要回填的章（都写过概要了）' : '已从正文回填 $count 章的概要');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backfillVolumeSummaries() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final count = await ref
          .read(volumesRepositoryProvider)
          .backfillVolumeSummaries(widget.projectId);
      _toast(count == 0 ? '没有可汇总的章概要' : '已用章概要回填 $count 卷');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showDraft() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final project = ref.read(projectProvider(widget.projectId)).value;
      final plan = await ref
          .read(outlineRepositoryProvider)
          .bookPlanOf(widget.projectId);
      final volumes = await ref
          .read(volumesRepositoryProvider)
          .volumeCardsOf(widget.projectId);
      final cards = await ref
          .read(outlineRepositoryProvider)
          .outlineCardsOf(widget.projectId);
      final chapters = await ref
          .read(chaptersRepositoryProvider)
          .chaptersOf(widget.projectId);
      final entities = await ref
          .read(entitiesRepositoryProvider)
          .entitiesOf(widget.projectId);
      final relations = await ref
          .read(entitiesRepositoryProvider)
          .relationsOf(widget.projectId);
      final foreshadows = await ref
          .read(foreshadowRepositoryProvider)
          .foreshadowsOf(widget.projectId);

      final volumeOfChapter = {
        for (final chapter in chapters) chapter.id: chapter.volumeId,
      };
      final text = BookDigest.draft(
        projectTitle: project?.title ?? '未命名',
        plan: plan,
        volumes: volumes,
        chapters: cards,
        volumeOfChapter: volumeOfChapter,
        mainCast: [
          for (final entity in entities)
            if (entity.importance >= 4) entity,
        ].take(12).toList(),
        entityCount: entities.length,
        relationCount: relations.length,
        openForeshadows:
            foreshadows.where((item) => item.resolvedChapter == null).length,
        wordCount:
            chapters.fold<int>(0, (sum, chapter) => sum + chapter.wordCount),
      );
      if (!mounted) return;
      await _showDraftSheet(text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showDraftSheet(String text) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('总纲草稿'),
        content: SizedBox(
          width: 720,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: const TextStyle(fontSize: 13, height: 1.6),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.of(dialogContext).pop();
              _toast('已复制，可以贴进任何编辑器');
            },
            child: const Text('复制'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('确认'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

/// 总纲本体：一句话、主题、主线、结局这些「整本书只有一份」的字段。
class _IntentCard extends StatelessWidget {
  const _IntentCard({
    required this.plan,
    required this.onSave,
  });

  final BookPlan? plan;
  final Future<void> Function(String field, String value) onSave;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '整本书',
      subtitle: '先回答「这本书讲什么」，后面的卷和章才有地方挂。改完自动保存。',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PlanField(
            field: 'logline',
            label: '一句话故事',
            hint: '例：废太子在边关重建一支军队，最后回到京城掀翻自己的父亲。',
            initial: plan?.logline ?? '',
            minLines: 2,
            onSave: onSave,
          ),
          _PlanField(
            field: 'theme',
            label: '主题',
            hint: '例：权力与亲情的取舍',
            initial: plan?.theme ?? '',
            onSave: onSave,
          ),
          _PlanField(
            field: 'tone',
            label: '基调',
            hint: '例：冷硬权谋 + 少量温情',
            initial: plan?.tone ?? '',
            onSave: onSave,
          ),
          _PlanField(
            field: 'premise',
            label: '设定底色',
            hint: '世界观、时代、力量体系里读者一开始就该知道的那几句',
            initial: plan?.premise ?? '',
            minLines: 3,
            onSave: onSave,
          ),
          _PlanField(
            field: 'mainArc',
            label: '主线',
            hint: '主角从哪来 → 想要什么 → 一路失去/得到什么 → 最后变成谁',
            initial: plan?.mainArc ?? '',
            minLines: 4,
            onSave: onSave,
          ),
          _PlanField(
            field: 'ending',
            label: '结局',
            hint: '结局先定，中段才敢走险棋；写不动的时候回来看这一栏',
            initial: plan?.ending ?? '',
            minLines: 3,
            onSave: onSave,
          ),
          _PlanField(
            field: 'notes',
            label: '备注',
            hint: '灵感碎片、待办、别人给的意见，放这儿不怕丢',
            initial: plan?.notes ?? '',
            minLines: 2,
            onSave: onSave,
          ),
        ],
      ),
    );
  }
}

/// 带防抖的文本域：输入停下来 600ms 才落库，避免每个字都写一次数据库。
class _PlanField extends StatefulWidget {
  const _PlanField({
    required this.field,
    required this.label,
    required this.initial,
    required this.onSave,
    this.hint,
    this.minLines = 1,
  });

  final String field;
  final String label;
  final String? hint;
  final String initial;
  final int minLines;
  final Future<void> Function(String field, String value) onSave;

  @override
  State<_PlanField> createState() => _PlanFieldState();
}

class _PlanFieldState extends State<_PlanField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);
  final FocusNode _focus = FocusNode();
  Timer? _timer;

  @override
  void didUpdateWidget(covariant _PlanField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部（同步、撤销）改了值而输入框没聚焦时才跟随，避免打字被覆盖
    if (widget.initial != oldWidget.initial &&
        !_focus.hasFocus &&
        _controller.text != widget.initial) {
      _controller.text = widget.initial;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), () {
      widget.onSave(widget.field, value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        minLines: widget.minLines,
        maxLines: null,
        onChanged: _onChanged,
        style: context.texts.bodyMedium,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          alignLabelWithHint: true,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

/// 卷：给整本书分块，块里再放章。
class _VolumeSection extends StatelessWidget {
  const _VolumeSection({
    required this.volumes,
    required this.chapters,
    required this.cards,
    required this.unassigned,
    required this.busy,
    required this.onAdd,
    required this.onEdit,
    required this.onAssign,
    required this.onClear,
    required this.onDelete,
    required this.onReorder,
  });

  final List<VolumeCard> volumes;
  final List<Chapter> chapters;
  final List<ChapterOutlineCard> cards;
  final int unassigned;
  final bool busy;
  final VoidCallback onAdd;
  final ValueChanged<VolumeCard> onEdit;
  final ValueChanged<VolumeCard> onAssign;
  final ValueChanged<VolumeCard> onClear;
  final ValueChanged<VolumeCard> onDelete;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    final summaryByChapter = {
      for (final card in cards) card.chapterId: card.summary.trim(),
    };
    return SectionCard(
      title: '分卷',
      subtitle: unassigned == 0
          ? '按故事阶段分卷；卷概要可以由底下各章的概要自动汇总。'
          : '还有 $unassigned 章没归卷——归好卷，卷进度和卷概要才算得准。',
      action: TextButton.icon(
        onPressed: busy ? null : onAdd,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('新建卷'),
      ),
      child: volumes.isEmpty
          ? EmptyState(
              icon: Icons.layers_outlined,
              title: '还没有分卷',
              description: '可以只建几卷，把章节大致归进去；也可以先不分卷，等章节多了再拆。',
              action: FilledButton.tonal(
                onPressed: busy ? null : onAdd,
                child: const Text('建第一卷'),
              ),
            )
          : ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: volumes.length,
              onReorder: onReorder,
              itemBuilder: (context, index) {
                final card = volumes[index];
                return Padding(
                  key: ValueKey('volume-${card.id}'),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _VolumeTile(
                    card: card,
                    index: index,
                    summaries: [
                      for (final chapter in chapters)
                        if (chapter.volumeId == card.id &&
                            (summaryByChapter[chapter.id] ?? '').isNotEmpty)
                          summaryByChapter[chapter.id]!,
                    ],
                    onEdit: () => onEdit(card),
                    onAssign: () => onAssign(card),
                    onClear: () => onClear(card),
                    onDelete: () => onDelete(card),
                    dragHandle: ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.drag_indicator, size: 18),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _VolumeTile extends StatelessWidget {
  const _VolumeTile({
    required this.card,
    required this.index,
    required this.summaries,
    required this.onEdit,
    required this.onAssign,
    required this.onClear,
    required this.onDelete,
    required this.dragHandle,
  });

  final VolumeCard card;
  final int index;
  final List<String> summaries;
  final VoidCallback onEdit;
  final VoidCallback onAssign;
  final VoidCallback onClear;
  final VoidCallback onDelete;
  final Widget dragHandle;

  @override
  Widget build(BuildContext context) {
    final progress = card.budgetProgress;
    final range = card.chapterCount == 0
        ? '还没有章'
        : '第 ${card.firstChapter}–${card.lastChapter} 章 · ${card.chapterCount} 章';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '第 ${card.index} 卷',
                style:
                    context.texts.labelMedium?.copyWith(color: context.muted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  card.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    fontFamily: Serif.family,
                    fontFamilyFallback: Serif.fallback,
                  ),
                ),
              ),
              _VolumeStatusChip(status: card.status),
              PopupMenuButton<String>(
                tooltip: '卷操作',
                icon: const Icon(Icons.more_vert, size: 18),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                      break;
                    case 'assign':
                      onAssign();
                      break;
                    case 'clear':
                      onClear();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('编辑卷设定')),
                  PopupMenuItem(value: 'assign', child: Text('往本卷归章')),
                  PopupMenuItem(value: 'clear', child: Text('把章收回未分卷')),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'delete', child: Text('删除本卷')),
                ],
              ),
              dragHandle,
            ],
          ),
          const SizedBox(height: 6),
          Text(range, style: context.texts.bodySmall),
          if (card.hasExpectedChapters || card.realmSpan.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (card.hasExpectedChapters)
                  TagPill(
                    label: card.expectedChaptersLabel,
                    color: card.overExpectedChapters ? Mo.gold : null,
                  ),
                if (card.realmSpan.trim().isNotEmpty)
                  TagPill(label: card.realmSpan, icon: Icons.trending_up),
              ],
            ),
          ],
          if (card.goal.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('目标：${card.goal}', style: context.texts.bodySmall),
          ],
          if (card.summary.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '概要：${card.summary}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall?.copyWith(color: context.muted),
            ),
          ],
          if (card.chapterCount > 0) ...[
            const SizedBox(height: 8),
            ProgressLine(
              value: progress,
              color: progress >= 0.9 ? Mo.jade : Mo.gold,
            ),
            const SizedBox(height: 4),
            Text(
              '已写 ${card.writtenCount}/${card.chapterCount} 章 · '
              '${_words(card.wordCount)}'
              '${card.wordBudget > 0 ? ' / 预算 ${_words(card.wordBudget)}' : ''}',
              style: context.texts.bodySmall?.copyWith(color: context.muted),
            ),
          ],
        ],
      ),
    );
  }

  static String _words(int count) =>
      count >= 10000 ? '${(count / 10000).toStringAsFixed(1)} 万字' : '$count 字';
}

class _VolumeStatusChip extends StatelessWidget {
  const _VolumeStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'writing' => ('进行中', Mo.gold),
      'done' => ('已完结', Mo.jade),
      _ => ('计划中', context.muted),
    };
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.xs),
      ),
      child: Text(
        label,
        style: context.texts.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

/// 章纲覆盖率：总纲「向下拆」拆到哪一步了，一眼能看到。
class _CoverageCard extends StatelessWidget {
  const _CoverageCard({
    required this.total,
    required this.withOutline,
    required this.withSummary,
    required this.onOpenOutline,
    required this.onBackfillSummaries,
  });

  final int total;
  final int withOutline;
  final int withSummary;
  final VoidCallback onOpenOutline;
  final VoidCallback onBackfillSummaries;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '章纲覆盖',
      subtitle: '总纲往下拆一层就是章纲；章概要可以从正文自动补上，让大纲变成正文的总结。',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: StatBlock(
                  value: '$withOutline',
                  label: '有章纲（共 $total 章）',
                ),
              ),
              Expanded(
                child: StatBlock(
                  value: '$withSummary',
                  label: '有概要',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ProgressLine(
            value: total == 0 ? 0 : withSummary / total,
            color: Mo.indigo,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onOpenOutline,
                icon: const Icon(Icons.format_list_numbered, size: 18),
                label: const Text('去写章纲'),
              ),
              OutlinedButton.icon(
                onPressed: onBackfillSummaries,
                icon: const Icon(Icons.auto_fix_high, size: 18),
                label: const Text('从正文回填概要'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DigestCard extends StatelessWidget {
  const _DigestCard({
    required this.busy,
    required this.onDraft,
  });

  final bool busy;
  final Future<void> Function() onDraft;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: '总纲草稿',
      subtitle: '把「整本书 + 分卷 + 逐章概要」拼成一份能读的 Markdown，用来通读和给别人看。',
      child: Row(
        children: [
          Expanded(
            child: Text(
              '生成后可复制，粘进 Word、Notion 或发给编辑。',
              style: context.texts.bodySmall,
            ),
          ),
          FilledButton.icon(
            onPressed: busy ? null : () => onDraft(),
            icon: const Icon(Icons.description_outlined, size: 18),
            label: const Text('生成草稿'),
          ),
        ],
      ),
    );
  }
}

class _VolumeDraft {
  const _VolumeDraft({
    required this.title,
    required this.goal,
    required this.summary,
    required this.wordBudget,
    required this.expectedChaptersMin,
    required this.expectedChaptersMax,
    required this.realmSpan,
    required this.status,
  });

  final String title;
  final String goal;
  final String summary;
  final int wordBudget;
  final int expectedChaptersMin;
  final int expectedChaptersMax;
  final String realmSpan;
  final String status;
}

class _VolumeEditorSheet extends StatefulWidget {
  const _VolumeEditorSheet({this.initial});

  final VolumeCard? initial;

  @override
  State<_VolumeEditorSheet> createState() => _VolumeEditorSheetState();
}

class _VolumeEditorSheetState extends State<_VolumeEditorSheet> {
  late final TextEditingController _title =
      TextEditingController(text: widget.initial?.title ?? '');
  late final TextEditingController _goal =
      TextEditingController(text: widget.initial?.goal ?? '');
  late final TextEditingController _summary =
      TextEditingController(text: widget.initial?.summary ?? '');
  late final TextEditingController _budget = TextEditingController(
    text: (widget.initial?.wordBudget ?? 0) > 0
        ? '${widget.initial!.wordBudget}'
        : '',
  );
  late final TextEditingController _expectedMin = TextEditingController(
    text: (widget.initial?.expectedChaptersMin ?? 0) > 0
        ? '${widget.initial!.expectedChaptersMin}'
        : '',
  );
  late final TextEditingController _expectedMax = TextEditingController(
    text: (widget.initial?.expectedChaptersMax ?? 0) > 0
        ? '${widget.initial!.expectedChaptersMax}'
        : '',
  );
  late final TextEditingController _realm =
      TextEditingController(text: widget.initial?.realmSpan ?? '');
  late String _status = widget.initial?.status ?? 'planned';

  @override
  void dispose() {
    _title.dispose();
    _goal.dispose();
    _summary.dispose();
    _budget.dispose();
    _expectedMin.dispose();
    _expectedMax.dispose();
    _realm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing ? '编辑卷设定' : '新建卷',
              style: context.texts.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '卷名',
                hintText: '例：边关风云',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _goal,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '卷目标',
                hintText: '这一卷结束时，主角/局势会变成什么样？',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _summary,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: '卷概要',
                hintText: '留空的话，可以用底下各章的概要自动汇总',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _expectedMin,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '预期章数（下限）',
                      suffixText: '章',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _expectedMax,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '预期章数（上限）',
                      suffixText: '章',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _realm,
              decoration: const InputDecoration(
                labelText: '境界跃迁',
                hintText: '例：蕴灵 → 铭印',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _budget,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '字数预算',
                      suffixText: '字',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: '状态',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'planned', child: Text('计划中')),
                      DropdownMenuItem(value: 'writing', child: Text('进行中')),
                      DropdownMenuItem(value: 'done', child: Text('已完结')),
                    ],
                    onChanged: (value) =>
                        setState(() => _status = value ?? 'planned'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    final budget = int.tryParse(_budget.text.trim()) ?? 0;
                    final min = int.tryParse(_expectedMin.text.trim()) ?? 0;
                    final max = int.tryParse(_expectedMax.text.trim()) ?? 0;
                    Navigator.of(context).pop(_VolumeDraft(
                      title: _title.text.trim(),
                      goal: _goal.text.trim(),
                      summary: _summary.text.trim(),
                      wordBudget: budget < 0 ? 0 : budget,
                      expectedChaptersMin: min < 0 ? 0 : min,
                      expectedChaptersMax: max < 0 ? 0 : max,
                      realmSpan: _realm.text.trim(),
                      status: _status,
                    ));
                  },
                  child: Text(editing ? '保存' : '创建'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterPickerSheet extends StatefulWidget {
  const _ChapterPickerSheet({
    required this.title,
    required this.chapters,
  });

  final String title;
  final List<Chapter> chapters;

  @override
  State<_ChapterPickerSheet> createState() => _ChapterPickerSheetState();
}

class _ChapterPickerSheetState extends State<_ChapterPickerSheet> {
  final _picked = <int>{};

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.92,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.title, style: context.texts.titleMedium),
                ),
                Text(
                  '已选 ${_picked.length}',
                  style:
                      context.texts.bodySmall?.copyWith(color: context.muted),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_picked.toList()),
                  child: const Text('确定'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: widget.chapters.length,
              itemBuilder: (context, index) {
                final chapter = widget.chapters[index];
                final checked = _picked.contains(chapter.id);
                final title = chapter.title.trim().isEmpty
                    ? '第 ${chapter.index} 章'
                    : '第 ${chapter.index} 章 · ${chapter.title.trim()}';
                return CheckboxListTile(
                  value: checked,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  title:
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${chapter.wordCount} 字'
                    '${chapter.body.trim().isEmpty ? ' · 还没写' : ''}',
                    style: context.texts.bodySmall,
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (value ?? false) {
                        _picked.add(chapter.id);
                      } else {
                        _picked.remove(chapter.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _picked.isEmpty
                        ? null
                        : () => Navigator.of(context).pop(_picked.toList()),
                    child: const Text('归入'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
