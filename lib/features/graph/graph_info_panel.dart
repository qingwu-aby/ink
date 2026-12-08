import 'package:flutter/material.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/graph/graph_insights.dart';
import '../../domain/taxonomy.dart';
import 'graph_style.dart';
import '../../core/theme/entity_kind_visuals.dart';

/// 聚焦卡里的一行关系：颜色点 + 关系名 + 对方名字。
class GraphFocusRelation {
  const GraphFocusRelation({
    required this.label,
    required this.neighborId,
    required this.neighborName,
    required this.family,
  });

  final String label;
  final int neighborId;
  final String neighborName;
  final GraphFamily family;
}

/// 聚焦卡需要的全部数据（在图谱页算好，纯展示）。
class GraphFocusInfo {
  const GraphFocusInfo({
    required this.entity,
    required this.mentionCount,
    required this.activeChapters,
    required this.chapterCounts,
    required this.relations,
    required this.chapterIdOfMentions,
  });

  final Entity entity;
  final int mentionCount;
  final int activeChapters;

  /// 与图谱页章节顺序对齐的逐章出场次数，用来画迷你节奏条。
  final List<int> chapterCounts;

  final List<GraphFocusRelation> relations;

  /// 第一次出场的章节 id（没有则为 null），用于「在正文中查看」。
  final int? chapterIdOfMentions;
}

/// 桌面右侧常驻的信息栏：书名 + 统计 + 体检 + 聚焦 + 图例。
class GraphSidePanel extends StatelessWidget {
  const GraphSidePanel({
    super.key,
    required this.title,
    required this.entityCount,
    required this.relationCount,
    required this.clusterCount,
    required this.insights,
    required this.focus,
    required this.onOpenEntity,
    required this.onFocusEntity,
    required this.onOpenChapter,
    required this.onCloseFocus,
    required this.onInsight,
    required this.colorblind,
    required this.onToggleColorblind,
  });

  final String title;
  final int entityCount;
  final int relationCount;
  final int clusterCount;
  final GraphInsightReport insights;
  final GraphFocusInfo? focus;
  final void Function(int entityId) onOpenEntity;
  final void Function(int entityId) onFocusEntity;
  final void Function(int chapterId) onOpenChapter;
  final VoidCallback onCloseFocus;
  final void Function(GraphInsight insight) onInsight;
  final bool colorblind;
  final ValueChanged<bool> onToggleColorblind;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                '《$title》图谱',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: Serif.family,
                  fontFamilyFallback: Serif.fallback,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: context.texts.titleLarge?.color ?? Mo.ink,
                ),
              ),
            ),
            Text(
              '$entityCount 实体 · $relationCount 关系',
              style: context.texts.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        GraphStatsCard(
          entityCount: entityCount,
          relationCount: relationCount,
          clusterCount: clusterCount,
          isolatedCount: insights.isolatedEntities,
        ),
        const SizedBox(height: 14),
        GraphInsightCard(insights: insights, onTap: onInsight),
        if (focus != null) ...[
          const SizedBox(height: 14),
          GraphFocusCard(
            info: focus!,
            dark: dark,
            onClose: onCloseFocus,
            onOpenEntity: onOpenEntity,
            onFocusEntity: onFocusEntity,
            onOpenChapter: onOpenChapter,
          ),
        ],
        const SizedBox(height: 14),
        GraphLegendCard(
          dark: dark,
          colorblind: colorblind,
          onToggleColorblind: onToggleColorblind,
        ),
      ],
    );
  }
}

/// 四格统计。
class GraphStatsCard extends StatelessWidget {
  const GraphStatsCard({
    super.key,
    required this.entityCount,
    required this.relationCount,
    required this.clusterCount,
    required this.isolatedCount,
  });

  final int entityCount;
  final int relationCount;
  final int clusterCount;
  final int isolatedCount;

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          _stat(context, '$entityCount', '实体', Mo.indigo),
          _divider(context),
          _stat(context, '$relationCount', '关系', Mo.jade),
          _divider(context),
          _stat(context, '$clusterCount', '圈屿', Mo.gold),
          _divider(context),
          _stat(
            context,
            '$isolatedCount',
            '孤岛',
            isolatedCount > 0 ? Mo.vermilion : context.muted,
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              height: 1.1,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: context.texts.labelSmall),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) => Container(
        width: 1,
        height: 26,
        color: context.border,
      );
}

/// 图谱体检：四条规则的结论列表。
class GraphInsightCard extends StatelessWidget {
  const GraphInsightCard({
    super.key,
    required this.insights,
    required this.onTap,
  });

  final GraphInsightReport insights;
  final void Function(GraphInsight insight) onTap;

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      title: '图谱体检',
      trailing: insights.items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: (insights.alertCount > 0 ? Mo.vermilion : Mo.jade)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${insights.items.length} 条',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: insights.alertCount > 0 ? Mo.vermilion : Mo.jade,
                ),
              ),
            ),
      child: insights.items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 15, color: Mo.jade),
                  const SizedBox(width: 6),
                  Text('关系网很干净，没有发现疏漏', style: context.texts.bodySmall),
                ],
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < insights.items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: context.border),
                  _InsightRow(
                    insight: insights.items[i],
                    onTap: () => onTap(insights.items[i]),
                  ),
                ],
              ],
            ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.insight, required this.onTap});

  final GraphInsight insight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (insight.kind) {
      InsightKind.deadMention => Mo.vermilion,
      InsightKind.stale => Mo.gold,
      InsightKind.missingEdge => Mo.plum,
      InsightKind.isolated => context.muted,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(top: 4, right: 8),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: context.texts.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    insight.detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.35,
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 聚焦卡：谁、出场多少、跟谁连着、去哪看。
class GraphFocusCard extends StatelessWidget {
  const GraphFocusCard({
    super.key,
    required this.info,
    required this.dark,
    required this.onClose,
    required this.onOpenEntity,
    required this.onFocusEntity,
    required this.onOpenChapter,
    this.compact = false,
  });

  final GraphFocusInfo info;
  final bool dark;
  final VoidCallback onClose;
  final void Function(int entityId) onOpenEntity;
  final void Function(int entityId) onFocusEntity;
  final void Function(int chapterId) onOpenChapter;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final entity = info.entity;
    final kind = EntityKind.parse(entity.kind);
    final color = kind.color(dark ? Brightness.dark : Brightness.light);
    return _PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlyphBadge(
                  name: entity.name, color: color, size: compact ? 40 : 46),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => onOpenEntity(entity.id),
                      child: Text(
                        entity.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: Serif.family,
                          fontFamilyFallback: Serif.fallback,
                          fontSize: 18,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: context.texts.titleLarge?.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        KindPill(kind: kind, dense: true),
                        Text(
                          EntityStatus.parse(entity.status).label,
                          style: TextStyle(
                            fontSize: 11,
                            color: entity.status == 'dead'
                                ? Mo.vermilion
                                : context.muted,
                          ),
                        ),
                        Text(
                          '重要度 ${entity.importance}',
                          style: TextStyle(fontSize: 11, color: context.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(Icons.close, size: 16, color: context.muted),
                ),
              ),
            ],
          ),
          if (entity.summary.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entity.summary.trim(),
              maxLines: compact ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.55,
                color: context.soft,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _chip(context, '出现 ${info.mentionCount} 次'),
              const SizedBox(width: 6),
              _chip(context, '关联 ${info.relations.length} 条'),
              const SizedBox(width: 6),
              _chip(context, '章节 ${info.activeChapters} 章'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('出场节奏', style: context.texts.labelSmall),
              const Spacer(),
              Text(
                info.chapterCounts.isEmpty
                    ? '还没进正文'
                    : '最高 ${info.chapterCounts.reduce((a, b) => a > b ? a : b)} 次/章',
                style: context.texts.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 30,
            width: double.infinity,
            child: info.chapterCounts.isEmpty
                ? Container(
                    alignment: Alignment.centerLeft,
                    child: Text('正文里还没提到过它', style: context.texts.bodySmall),
                  )
                : CustomPaint(
                    painter: _SparkPainter(
                      counts: info.chapterCounts,
                      color: color,
                      baseline: dark ? Mo.nightLine : Mo.line,
                    ),
                  ),
          ),
          if (info.relations.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: context.border),
            const SizedBox(height: 6),
            for (final relation in info.relations)
              _RelationRow(
                relation: relation,
                onTap: () => onFocusEntity(relation.neighborId),
              ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onOpenEntity(entity.id),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('详情'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: info.chapterIdOfMentions == null
                      ? null
                      : () => onOpenChapter(info.chapterIdOfMentions!),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('在正文中查看'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: context.sunken,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 10.5, color: context.soft),
        ),
      );
}

class _RelationRow extends StatelessWidget {
  const _RelationRow({required this.relation, required this.onTap});

  final GraphFocusRelation relation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = graphFamilyColor(relation.family, dark: dark);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.5),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            Text(
              relation.label,
              style: TextStyle(fontSize: 11, color: color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                relation.neighborName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: context.soft),
              ),
            ),
            Icon(Icons.chevron_right, size: 14, color: context.muted),
          ],
        ),
      ),
    );
  }
}

/// 图例：五族色 + 读图提示 + 色弱开关。
class GraphLegendCard extends StatelessWidget {
  const GraphLegendCard({
    super.key,
    required this.dark,
    required this.colorblind,
    required this.onToggleColorblind,
  });

  final bool dark;
  final bool colorblind;
  final ValueChanged<bool> onToggleColorblind;

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      title: '图例',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              for (final family in GraphFamily.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 2.4,
                      decoration: BoxDecoration(
                        color: graphFamilyColor(family,
                            dark: dark, colorblind: colorblind),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      family.label,
                      style: TextStyle(fontSize: 10.5, color: context.soft),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '环色 = 实体类型 · 环内首字 = 名字\n'
            '线宽 = 关系强度 · 虚线 = 倾心 · 箭头 = 有方向\n'
            '虚线圈 = 正文还没出现 · 长按多选两点看最短路',
            style: TextStyle(fontSize: 10, height: 1.6, color: context.muted),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text('色弱友好配色', style: context.texts.labelSmall),
              ),
              SizedBox(
                height: 26,
                child: Switch(
                  value: colorblind,
                  onChanged: onToggleColorblind,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 图例本体（移动端 bottom sheet 复用，不含标题卡片）。
class GraphLegendBody extends StatelessWidget {
  const GraphLegendBody({
    super.key,
    required this.dark,
    required this.colorblind,
    required this.onToggleColorblind,
  });

  final bool dark;
  final bool colorblind;
  final ValueChanged<bool> onToggleColorblind;

  @override
  Widget build(BuildContext context) {
    return GraphLegendCard(
      dark: dark,
      colorblind: colorblind,
      onToggleColorblind: onToggleColorblind,
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.texts.titleMedium?.color,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
          ],
          child,
        ],
      ),
    );
  }
}

class _GlyphBadge extends StatelessWidget {
  const _GlyphBadge({
    required this.name,
    required this.color,
    required this.size,
  });

  final String name;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final glyph = name.isEmpty ? '?' : String.fromCharCode(name.runes.first);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.9), width: 1.6),
      ),
      child: Text(
        glyph,
        style: TextStyle(
          fontFamily: Serif.family,
          fontFamilyFallback: Serif.fallback,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// 迷你出场节奏条：每章一根细柱，档位与热力图一致。
class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.counts,
    required this.color,
    required this.baseline,
  });

  final List<int> counts;
  final Color color;
  final Color baseline;

  @override
  void paint(Canvas canvas, Size size) {
    if (counts.isEmpty) return;
    final gap = counts.length > 40 ? 0.6 : 1.4;
    final width = (size.width - gap * (counts.length - 1)) / counts.length;
    final maxLevel = counts.fold<int>(0, (max, value) {
      final level = heatLevelOf(value);
      return level > max ? level : max;
    });
    final barWidth = width.clamp(1.0, 8.0);
    for (var i = 0; i < counts.length; i++) {
      final level = heatLevelOf(counts[i]);
      final heightFactor = level == 0 ? 0.12 : (0.3 + level * 0.175);
      final barHeight = size.height * heightFactor;
      final left = i * (width + gap);
      final rect = Rect.fromLTWH(
        left,
        size.height - barHeight,
        barWidth,
        barHeight,
      );
      final paint = Paint()
        ..color = level == 0
            ? baseline
            : color.withValues(alpha: graphHeatOpacities[level]);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    }
    // 最高档的基准线参考：让 0 档与 4 档有同一个视觉起点
    if (maxLevel == 0) {
      canvas.drawLine(
        Offset(0, size.height - 1),
        Offset(size.width, size.height - 1),
        Paint()..color = baseline,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.counts != counts || old.color != color;
}

/// 与 heatmap_helpers.heatLevel 同规则，这里只取档位避免跨层依赖。
int heatLevelOf(int count) {
  if (count <= 0) return 0;
  if (count == 1) return 1;
  if (count <= 3) return 2;
  if (count <= 6) return 3;
  return 4;
}
