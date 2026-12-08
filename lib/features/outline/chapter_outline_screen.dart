import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/taxonomy.dart';
import '../../providers.dart';
import 'outline_editor_sheet.dart';

/// 章纲总览：一章一行，写作前定目标/冲突/钩子，写完对着字数预算回看。
///
/// 对应阅文作家助手的「章纲」：把整本书的每一章先拆成
/// 「要推进什么 → 靠什么冲突推进 → 结尾留什么钩子」，
/// 免得写着写着跑偏或者水字数。
class ChapterOutlineScreen extends ConsumerStatefulWidget {
  const ChapterOutlineScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ChapterOutlineScreen> createState() =>
      _ChapterOutlineScreenState();
}

enum _OutlineFilter { all, missing, noHook, overBudget }

class _ChapterOutlineScreenState extends ConsumerState<ChapterOutlineScreen> {
  _OutlineFilter _filter = _OutlineFilter.all;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(outlineCardsProvider(widget.projectId)).value ??
        const <ChapterOutlineCard>[];
    final project = ref.watch(projectProvider(widget.projectId)).value;

    final filled = cards.where((card) => card.hasContent).length;
    final missing = cards.length - filled;
    final noHook =
        cards.where((card) => card.hasContent && !card.hasHook).length;
    final overBudget = cards.where((card) => card.overBudget).length;

    final visible = cards.where((card) {
      return switch (_filter) {
        _OutlineFilter.all => true,
        _OutlineFilter.missing => !card.hasContent,
        _OutlineFilter.noHook => card.hasContent && !card.hasHook,
        _OutlineFilter.overBudget => card.overBudget,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('章纲'),
        actions: [
          PopupMenuButton<String>(
            tooltip: '更多',
            enabled: !_busy,
            onSelected: _handleMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'import',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.upload_file_outlined),
                  title: Text('导入大纲'),
                ),
              ),
              PopupMenuItem(
                value: 'budget',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.speed_outlined),
                  title: Text('按目标均分字数'),
                ),
              ),
              PopupMenuItem(
                value: 'backfill',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.auto_stories_outlined),
                  title: Text('回填空着的概要'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: cards.isEmpty
          ? EmptyState(
              icon: Icons.assignment_outlined,
              title: '还没有章节',
              description: '先在正文里建几章，或者导入一份大纲直接生成章节骨架。',
              action: FilledButton.icon(
                onPressed: () =>
                    context.push('/p/${widget.projectId}/import-outline'),
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('导入大纲'),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: SectionCard(
                    title: '整本节奏',
                    subtitle: project == null || project.wordGoal <= 0
                        ? '在项目设置里填目标字数后，可以一键把字数预算均分到每一章'
                        : '目标 ${formatCount(project.wordGoal)} 字，'
                            '平均每章 ${(project.wordGoal / cards.length).round()} 字',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StatBlock(
                                value: '$filled',
                                label: '已定章纲',
                                unit: '/ ${cards.length}',
                              ),
                            ),
                            Expanded(
                                child:
                                    StatBlock(value: '$missing', label: '还空着')),
                            Expanded(
                                child:
                                    StatBlock(value: '$noHook', label: '缺钩子')),
                            Expanded(
                                child: StatBlock(
                                    value: '$overBudget', label: '超预算')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ProgressLine(
                          value: cards.isEmpty ? 0 : filled / cards.length,
                          height: 5,
                          color: missing == 0 ? Mo.jade : Mo.gold,
                        ),
                      ],
                    ),
                  ),
                ),
                _FilterBar(
                  current: _filter,
                  onChanged: (filter) => setState(() => _filter = filter),
                  counts: {
                    _OutlineFilter.all: cards.length,
                    _OutlineFilter.missing: missing,
                    _OutlineFilter.noHook: noHook,
                    _OutlineFilter.overBudget: overBudget,
                  },
                ),
                Expanded(
                  child: visible.isEmpty
                      ? EmptyState(
                          icon: Icons.check_circle_outline,
                          title: _emptyTitle,
                          description: '换一个筛选看看，或者直接开始写。',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final card = visible[index];
                            return _OutlineTile(
                              card: card,
                              onTap: () => _openEditor(card),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  String get _emptyTitle => switch (_filter) {
        _OutlineFilter.all => '还没有章纲',
        _OutlineFilter.missing => '每一章都有章纲了',
        _OutlineFilter.noHook => '每一章都有钩子',
        _OutlineFilter.overBudget => '没有超预算的章节',
      };

  Future<void> _openEditor(ChapterOutlineCard card) async {
    final saved = await showOutlineEditorSheet(
      context,
      projectId: widget.projectId,
      card: card,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('章纲已保存')));
    }
  }

  Future<void> _handleMenu(String value) async {
    switch (value) {
      case 'import':
        await context.push('/p/${widget.projectId}/import-outline');
      case 'budget':
        setState(() => _busy = true);
        final count = await ref
            .read(volumesRepositoryProvider)
            .distributeWordBudget(widget.projectId);
        if (!mounted) return;
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count == 0 ? '先在项目设置里填目标字数' : '已给 $count 章写上字数预算',
            ),
          ),
        );
      case 'backfill':
        setState(() => _busy = true);
        final count = await ref
            .read(outlineRepositoryProvider)
            .backfillSummaries(widget.projectId);
        if (!mounted) return;
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count == 0 ? '没有需要回填的章节' : '回填了 $count 章概要',
            ),
          ),
        );
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.current,
    required this.onChanged,
    required this.counts,
  });

  final _OutlineFilter current;
  final ValueChanged<_OutlineFilter> onChanged;
  final Map<_OutlineFilter, int> counts;

  @override
  Widget build(BuildContext context) {
    const labels = {
      _OutlineFilter.all: '全部',
      _OutlineFilter.missing: '没章纲',
      _OutlineFilter.noHook: '缺钩子',
      _OutlineFilter.overBudget: '超预算',
    };
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          for (final filter in _OutlineFilter.values) ...[
            ChoiceChip(
              label: Text('${labels[filter]} ${counts[filter] ?? 0}'),
              selected: current == filter,
              onSelected: (_) => onChanged(filter),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _OutlineTile extends StatelessWidget {
  const _OutlineTile({required this.card, required this.onTap});

  final ChapterOutlineCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = ChapterStatus.parse(card.status);
    final statusColor = switch (status) {
      ChapterStatus.draft => context.muted,
      ChapterStatus.revising => Mo.gold,
      ChapterStatus.done => Mo.jade,
    };
    final budget = card.wordBudget;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(
            color: card.hasContent
                ? context.border
                : context.border.withValues(alpha: 0.6),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${card.index}',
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
                      child: Text(
                        card.title.isEmpty ? '第 ${card.index} 章' : card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                          color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatCount(card.wordCount),
                      style: context.texts.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (!card.hasContent)
                  Text(
                    '还没有章纲 —— 点一下补「目标 / 冲突 / 钩子」',
                    style:
                        context.texts.bodySmall?.copyWith(color: context.muted),
                  )
                else ...[
                  if (card.goal.isNotEmpty)
                    Text(
                      card.goal,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodyMedium,
                    )
                  else if (card.summary.isNotEmpty)
                    Text(
                      card.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall,
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (card.conflict.isNotEmpty)
                        TagPill(label: '冲突', icon: Icons.bolt_outlined),
                      if (card.hook.isNotEmpty)
                        const TagPill(label: '钩子', icon: Icons.anchor_outlined)
                      else
                        const TagPill(
                          label: '缺钩子',
                          icon: Icons.error_outline,
                          color: Mo.vermilion,
                        ),
                      if (card.payoff.isNotEmpty)
                        const TagPill(
                          label: '爽点',
                          icon: Icons.local_fire_department_outlined,
                          color: Mo.gold,
                        ),
                      if (card.pov.isNotEmpty)
                        TagPill(
                            label: card.pov, icon: Icons.visibility_outlined),
                    ],
                  ),
                ],
                if (budget > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ProgressLine(
                          value: card.wordCount / budget,
                          color: card.overBudget
                              ? Mo.vermilion
                              : card.underBudget
                                  ? Mo.gold
                                  : Mo.jade,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${formatCount(card.wordCount)} / ${formatCount(budget)}',
                        style: context.texts.labelSmall,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
