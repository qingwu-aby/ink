import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/taxonomy.dart';
import '../../providers.dart';
import 'heatmap_helpers.dart';

/// 实体 × 章节 出场热力：谁是主线、谁断线、哪章是群像大会。
///
/// 这张表补的是「时间轴上一眼看清人物密度」这个空缺——
/// 图谱看见的是关系结构，时间线看见的是事件顺序，这里看见的是
/// 「第 12 章之后某个角色消失了二十章」这种分布问题。
class EntityHeatmapScreen extends ConsumerStatefulWidget {
  const EntityHeatmapScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<EntityHeatmapScreen> createState() =>
      _EntityHeatmapScreenState();
}

class _EntityHeatmapScreenState extends ConsumerState<EntityHeatmapScreen> {
  bool _onlyMentioned = true;

  static const double _nameWidth = 132;
  static const double _cell = 30;

  @override
  Widget build(BuildContext context) {
    final pid = widget.projectId;
    final chapters =
        ref.watch(chaptersProvider(pid)).value ?? const <Chapter>[];
    final entities = ref.watch(entitiesProvider(pid)).value ?? const <Entity>[];
    final mentions =
        ref.watch(mentionsProvider(pid)).value ?? const <Mention>[];

    final ordered = [...chapters]..sort((a, b) => a.index.compareTo(b.index));
    final matrix = buildEntityHeatMatrix(
      entities: [
        for (final entity in entities)
          HeatEntityRef(
            id: entity.id,
            name: entity.name,
            kind: entity.kind,
          ),
      ],
      chapterIds: [for (final chapter in ordered) chapter.id],
      mentions: [
        for (final mention in mentions)
          MentionRef(
            entityId: mention.entityId,
            chapterId: mention.chapterId,
          ),
      ],
      onlyMentioned: _onlyMentioned,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('出场热力'),
        actions: [
          Row(
            children: [
              Text(
                '只看有出场',
                style: context.texts.bodySmall?.copyWith(color: context.muted),
              ),
              Switch(
                value: _onlyMentioned,
                onChanged: (value) => setState(() => _onlyMentioned = value),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ordered.isEmpty
          ? const EmptyState(
              icon: Icons.grid_on_outlined,
              title: '还没有章节',
              description: '先写点正文，热力图才有格子可点。',
            )
          : matrix.rows.isEmpty
              ? const EmptyState(
                  icon: Icons.person_search_outlined,
                  title: '正文里还没认出实体',
                  description: '写到实体名字，或用「重扫提及」跑一遍，这里就会亮起来。',
                )
              : _buildBody(context, ordered, matrix),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<Chapter> ordered,
    EntityHeatMatrix matrix,
  ) {
    final header = <Widget>[
      SizedBox(
        width: _nameWidth,
        height: _cell,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '实体 \\ 章',
            style: context.texts.labelSmall?.copyWith(color: context.muted),
          ),
        ),
      ),
      for (final chapter in ordered)
        SizedBox(
          width: _cell,
          height: _cell,
          child: Center(
            child: Text(
              '${chapter.index}',
              style: context.texts.labelSmall?.copyWith(color: context.muted),
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${matrix.rows.length} 个实体 · ${ordered.length} 章 · ${matrix.grandTotal} 次出场',
                style: context.texts.bodySmall,
              ),
              _buildLegend(context),
            ],
          ),
        ),
        Expanded(
          child: Scrollbar(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: header),
                    const SizedBox(height: 4),
                    for (final row in matrix.rows)
                      _buildRow(context, row, ordered),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
    BuildContext context,
    EntityHeatRow row,
    List<Chapter> ordered,
  ) {
    final kind = EntityKind.parse(row.kind);
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          SizedBox(
            width: _nameWidth,
            height: _cell,
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.xs),
              onTap: () => context.push(
                '/p/${widget.projectId}/entity/${row.entityId}',
              ),
              child: Row(
                children: [
                  KindAvatar(kind: kind, name: row.name, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall,
                    ),
                  ),
                  if (row.total > 0)
                    Text(
                      '${row.total}',
                      style: context.texts.labelSmall?.copyWith(
                        color: context.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (var i = 0; i < row.counts.length; i++)
            _buildCell(context, row, i, ordered[i]),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    EntityHeatRow row,
    int column,
    Chapter chapter,
  ) {
    final count = row.counts[column];
    final level = heatLevel(count);
    final base = context.scheme.primary;
    return Tooltip(
      message: count == 0
          ? '${chapter.title} · 未出场'
          : '${chapter.title} · 出场 $count 次',
      waitDuration: const Duration(milliseconds: 350),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.xs),
        onTap: count == 0
            ? null
            : () => context.push(
                  '/p/${widget.projectId}/chapter/${chapter.id}',
                ),
        child: Container(
          width: _cell - 2,
          height: _cell - 3,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: level == 0
                ? context.sunken
                : base.withValues(alpha: heatOpacity(level)),
            borderRadius: BorderRadius.circular(Radii.xs),
            border: level == 0 ? null : Border.all(color: context.border),
          ),
          child: count > 0
              ? Center(
                  child: Text(
                    '$count',
                    style: context.texts.labelSmall?.copyWith(
                      fontSize: 10,
                      color: level >= 3 ? Colors.white : context.soft,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    final base = context.scheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '出场少',
          style: context.texts.labelSmall?.copyWith(color: context.muted),
        ),
        const SizedBox(width: 6),
        for (var level = 1; level <= 4; level++)
          Container(
            width: 16,
            height: 14,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: base.withValues(alpha: heatOpacity(level)),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 3),
        Text(
          '多',
          style: context.texts.labelSmall?.copyWith(color: context.muted),
        ),
      ],
    );
  }
}
