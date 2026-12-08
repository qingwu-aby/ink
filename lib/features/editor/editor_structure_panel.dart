import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/taxonomy.dart';
import '../../providers.dart';
import '../outline/outline_editor_sheet.dart';
import '../../core/theme/entity_kind_visuals.dart';

/// 编辑器右侧（小屏时从底部弹出）的结构面板。
///
/// 和正文同屏对照的三件事：本章章纲、本章出场人物、相关伏笔。
/// 只读 + 两个入口（编辑章纲、点实体看档案），不改正文。
class EditorStructurePanel extends ConsumerWidget {
  const EditorStructurePanel({
    super.key,
    required this.projectId,
    required this.chapter,
    required this.entities,
    required this.counts,
    required this.onOpenEntity,
  });

  final int projectId;
  final Chapter chapter;

  /// 本章出场过的实体（按 Mention 统计）。
  final List<Entity> entities;
  final Map<int, int> counts;
  final ValueChanged<Entity> onOpenEntity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outline = ref.watch(outlineProvider(chapter.id)).value;
    final foreshadows =
        ref.watch(foreshadowsProvider(projectId)).value ?? const <Foreshadow>[];
    final plantedHere =
        foreshadows.where((f) => f.plantedChapter == chapter.index).toList();
    final overdue = foreshadows
        .where((f) => f.status == 'open' && f.plantedChapter < chapter.index)
        .toList()
      ..sort((a, b) => a.plantedChapter.compareTo(b.plantedChapter));

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      children: [
        SectionCard(
          title: '本章章纲',
          subtitle: '第 ${chapter.index} 章',
          action: TextButton(
            onPressed: () => _editOutline(context, ref, outline),
            child: const Text('编辑'),
          ),
          child: _OutlineBody(outline: outline),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: '本章出场人物',
          subtitle: entities.isEmpty ? '还没有人名' : '${entities.length} 位',
          child: entities.isEmpty
              ? Text('正文里还没有出现设定档里的人名。',
                  style:
                      context.texts.bodySmall?.copyWith(color: context.muted))
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entity in entities)
                      _EntityChip(
                        entity: entity,
                        count: counts[entity.id] ?? 0,
                        onTap: () => onOpenEntity(entity),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: '相关伏笔',
          subtitle: '本章埋 ${plantedHere.length} · 未回收 ${overdue.length}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (plantedHere.isEmpty && overdue.isEmpty)
                Text('这一章没有和伏笔沾边。',
                    style: context.texts.bodySmall
                        ?.copyWith(color: context.muted)),
              for (final foreshadow in plantedHere)
                _ForeshadowLine(foreshadow: foreshadow),
              if (overdue.isNotEmpty) ...[
                if (plantedHere.isNotEmpty) const SizedBox(height: 4),
                Text('到本章还没回收',
                    style: context.texts.labelSmall?.copyWith(
                        color: Mo.vermilion, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                for (final foreshadow in overdue.take(8))
                  _ForeshadowLine(foreshadow: foreshadow),
                if (overdue.length > 8)
                  Text('……还有 ${overdue.length - 8} 条',
                      style: context.texts.labelSmall
                          ?.copyWith(color: context.muted)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editOutline(
    BuildContext context,
    WidgetRef ref,
    ChapterOutline? outline,
  ) async {
    final card = ChapterOutlineCard(
      chapterId: chapter.id,
      index: chapter.index,
      title: chapter.title,
      status: chapter.status,
      wordCount: chapter.wordCount,
      goal: outline?.goal ?? '',
      conflict: outline?.conflict ?? '',
      hook: outline?.hook ?? '',
      payoff: outline?.payoff ?? '',
      pov: outline?.pov ?? '',
      wordBudget: outline?.wordBudget ?? 0,
      summary: outline?.summary ?? '',
      note: outline?.note ?? '',
      source: outline?.source ?? 'manual',
      hasOutline: outline != null,
    );
    await showOutlineEditorSheet(context, projectId: projectId, card: card);
  }
}

class _OutlineBody extends StatelessWidget {
  const _OutlineBody({required this.outline});

  final ChapterOutline? outline;

  @override
  Widget build(BuildContext context) {
    final current = outline;
    if (current == null) {
      return Text('这一章还没写章纲。点右上「编辑」填一行也行。',
          style: context.texts.bodySmall?.copyWith(color: context.muted));
    }
    final rows = <(String, String)>[
      ('目标', current.goal),
      ('冲突', current.conflict),
      ('钩子', current.hook),
      ('回收', current.payoff),
      ('视角', current.pov),
      if (current.wordBudget > 0) ('字数预算', '${current.wordBudget} 字'),
    ].where((row) => row.$2.trim().isNotEmpty).toList();
    if (rows.isEmpty) {
      return Text('章纲是空的，点「编辑」补两句。',
          style: context.texts.bodySmall?.copyWith(color: context.muted));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: RichText(
              text: TextSpan(
                style: context.texts.bodySmall,
                children: [
                  TextSpan(
                    text: '${row.$1}  ',
                    style: context.texts.labelSmall?.copyWith(
                        color: context.muted, fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: row.$2),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EntityChip extends StatelessWidget {
  const _EntityChip({
    required this.entity,
    required this.count,
    required this.onTap,
  });

  final Entity entity;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kind = EntityKind.parse(entity.kind);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.xs),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
        decoration: BoxDecoration(
          color: kind.tint(Theme.of(context).brightness),
          borderRadius: BorderRadius.circular(Radii.xs),
          border: Border.all(
            color: kind
                .color(Theme.of(context).brightness)
                .withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KindAvatar(kind: kind, name: entity.name, size: 18),
            const SizedBox(width: 5),
            Text(entity.name, style: context.texts.labelMedium),
            if (count > 1) ...[
              const SizedBox(width: 4),
              Text('×$count',
                  style:
                      context.texts.labelSmall?.copyWith(color: context.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ForeshadowLine extends StatelessWidget {
  const _ForeshadowLine({required this.foreshadow});

  final Foreshadow foreshadow;

  @override
  Widget build(BuildContext context) {
    final resolved = foreshadow.resolvedChapter != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            resolved ? Icons.check_circle_outline : Icons.bookmark_border,
            size: 14,
            color: resolved ? Mo.jade : Mo.gold,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              foreshadow.hook.trim().isEmpty ? '（没写内容）' : foreshadow.hook,
              style: context.texts.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            resolved
                ? '回收于第${foreshadow.resolvedChapter}章'
                : '埋于第${foreshadow.plantedChapter}章',
            style: context.texts.labelSmall?.copyWith(color: context.muted),
          ),
        ],
      ),
    );
  }
}
