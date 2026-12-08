import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/palette.dart';
import '../../data/db/app_database.dart';
import '../../domain/graph/force_layout.dart';
import '../../domain/graph/graph_clusters.dart';
import '../../domain/taxonomy.dart';
import 'graph_style.dart';
import '../../core/theme/entity_kind_visuals.dart';

/// 图谱的绘制层。
///
/// 分工：几何（圆、线、凸包）在「世界坐标」里画，随 canvas 缩放；文字全部在
/// 屏幕坐标里画，任何缩放下都清晰、字号恒定。视觉语法（颜色、线宽、层级）
/// 从 [graph_style.dart] 取，和侧栏图例共用同一套。
class GraphPainter extends CustomPainter {
  GraphPainter({
    required this.layout,
    required this.entityById,
    required this.relationLabel,
    required this.scale,
    required this.offset,
    required this.dark,
    required this.selectedId,
    required this.focusId,
    required this.mentionCounts,
    required this.highlightKinds,
    required this.labelCache,
    this.forceLabels = false,
    this.selection = const {},
    this.pathIds = const [],
    this.clusters = const [],
    this.hopMap,
    this.colorblind = false,
    this.showClusters = true,
    this.drawBackdrop = true,
    this.repaint,
  }) : super(repaint: repaint);

  final ForceLayout layout;
  final Map<int, Entity> entityById;
  final String Function(int nodeIndex) relationLabel;
  final double scale;
  final Offset offset;
  final bool dark;
  final int? selectedId;
  final int? focusId;
  final Map<int, int> mentionCounts;
  final Set<String> highlightKinds;
  final LabelCache labelCache;

  /// 导出图片时缩放可能很小，这时仍然要画名字
  final bool forceLabels;

  /// 多选模式下被选中的实体
  final Set<int> selection;

  /// 最短路高亮：依次经过的实体 id
  final List<int> pathIds;

  /// 圈屿（连通分量），画浅色凸包
  final List<GraphCluster> clusters;

  /// 聚焦时每个实体的跳数（0 = 自己）；null 表示没聚焦
  final Map<int, int>? hopMap;

  /// 色弱友好配色
  final bool colorblind;

  final bool showClusters;

  /// 快照页等场景自带底色，不需要再刷一层纸
  final bool drawBackdrop;

  /// 每帧推进信号（力导向跑动时直接驱动重绘，不必 setState）
  final Listenable? repaint;

  Color get _ink => dark ? Mo.nightInk : Mo.ink;
  Color get _muted => dark ? Mo.nightInkMuted : Mo.inkMuted;
  Color get _paper => dark ? Mo.night : Mo.paper;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawBackdrop) _paintBackdrop(canvas, size);

    _nodeById.clear();
    for (final node in layout.nodes) {
      _nodeById[node.id] = node;
    }

    final detail = forceLabels ? GraphDetail.all : graphDetailForScale(scale);
    final hops = hopMap;
    final pathNodes = pathIds.toSet();

    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    if (showClusters && clusters.isNotEmpty && scale > 0.18) {
      _paintClusterHulls(canvas);
    }
    _paintEdges(canvas, detail, hops, pathNodes);
    _paintNodes(canvas, hops, pathNodes);

    canvas.restore();

    // ── 屏幕坐标：文字 ──
    if (showClusters && clusters.isNotEmpty) {
      _paintClusterLabels(canvas, size);
    }
    _paintGlyphs(canvas);
    _paintEdgeLabels(canvas, size, detail, hops);
    _paintNodeLabels(canvas, size, detail, hops);
  }

  final Map<int, ForceNode> _nodeById = <int, ForceNode>{};

  void _paintBackdrop(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _paper);
    const step = 26.0;
    final dot = Paint()
      ..color = (dark ? Colors.white : Colors.black).withValues(alpha: 0.035);
    final startX = offset.dx % step;
    final startY = offset.dy % step;
    for (var x = startX; x < size.width; x += step) {
      for (var y = startY; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, dot);
      }
    }
  }

  // ───────────────────────────── 圈屿 ─────────────────────────────

  void _paintClusterHulls(Canvas canvas) {
    for (final cluster in clusters) {
      if (cluster.size < 3) continue;
      final points = <Offset>[
        for (final id in cluster.memberIds)
          if (_nodeById[id] != null) Offset(_nodeById[id]!.x, _nodeById[id]!.y),
      ];
      final hull = _convexHull(points);
      if (hull.length < 3) continue;

      // 以形心为心向外扩，再 Chaikin 平滑三轮 → 软化的圈屿轮廓
      final centroid = _centroid(hull);
      final expanded = <Offset>[
        for (final point in hull)
          centroid +
              (point - centroid) * 1.0 +
              ((point - centroid) / math.max((point - centroid).distance, 1)) *
                  graphHullPadding,
      ];
      final smooth = _chaikin(_chaikin(_chaikin(expanded, 3), 3), 3);

      final hub = entityById[cluster.hubId];
      final hubColor = hub == null
          ? (dark ? Mo.nightInkSoft : Mo.inkSoft)
          : EntityKind.parse(hub.kind)
              .color(dark ? Brightness.dark : Brightness.light);
      final path = _closedPath(smooth);

      canvas.drawPath(
        path,
        Paint()..color = hubColor.withValues(alpha: dark ? 0.07 : 0.05),
      );
      _paintDashedPath(
        canvas,
        path,
        Paint()
          ..color = hubColor.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9 / math.max(scale, 0.2),
        4.5 / math.max(scale, 0.2),
        4.5 / math.max(scale, 0.2),
      );
    }
  }

  void _paintClusterLabels(Canvas canvas, Size size) {
    for (final cluster in clusters) {
      if (cluster.size < 3) continue;
      final points = <Offset>[
        for (final id in cluster.memberIds)
          if (_nodeById[id] != null) Offset(_nodeById[id]!.x, _nodeById[id]!.y),
      ];
      final hull = _convexHull(points);
      if (hull.length < 3) continue;
      final top = hull.reduce((a, b) => a.dy <= b.dy ? a : b);
      final anchor = _screen(top.dx, top.dy - (graphHullPadding + 12) / scale);
      if (anchor.dx < -160 || anchor.dy < -40) continue;
      if (anchor.dx > size.width + 160 || anchor.dy > size.height + 40)
        continue;
      final painter = labelCache.get(
        'cluster-${cluster.index}',
        cluster.name,
        TextStyle(
          fontSize: 10.5,
          height: 1.2,
          letterSpacing: 0.4,
          fontWeight: FontWeight.w500,
          color: _muted.withValues(alpha: 0.85),
        ),
      );
      _paintHalo(
        canvas,
        anchor.dx - painter.width / 2,
        anchor.dy,
        painter.width,
        painter.height,
      );
      painter.paint(canvas, Offset(anchor.dx - painter.width / 2, anchor.dy));
    }
  }

  // ───────────────────────────── 边 ─────────────────────────────

  void _paintEdges(
    Canvas canvas,
    GraphDetail detail,
    Map<int, int>? hops,
    Set<int> pathNodes,
  ) {
    for (var i = 0; i < layout.edges.length; i++) {
      final edge = layout.edges[i];
      final a = layout.nodes[edge.a];
      final b = layout.nodes[edge.b];
      final entityA = entityById[a.id];
      final entityB = entityById[b.id];
      if (entityA == null || entityB == null) continue;

      final kind = RelationKind.parse(relationLabel(i));
      final family = graphFamilyOf(kind.key);
      final onPath = _onPath(a.id, b.id);
      var dim = _edgeDim(a.id, b.id, hops, pathNodes);
      // 圈屿/筛选之外的关系再压暗一些，不删——删了会让人以为没有关系
      if (highlightKinds.isNotEmpty &&
          !(highlightKinds.contains(entityA.kind) &&
              highlightKinds.contains(entityB.kind))) {
        dim *= 0.25;
      }
      if (dim <= 0.01) continue;

      final color = onPath
          ? Mo.gold.withValues(alpha: 1)
          : graphFamilyColor(family, dark: dark, colorblind: colorblind)
              .withValues(alpha: graphEdgeAlpha(edge.strength) * dim);
      final width =
          (onPath ? 2.6 : graphEdgeWidth(edge.strength)) / math.max(scale, 0.2);

      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance < a.radius + b.radius + 2) continue;
      final ux = dx / distance;
      final uy = dy / distance;
      final start =
          Offset(a.x + ux * (a.radius + 1.2), a.y + uy * (a.radius + 1.2));
      final tipPadding = kind.symmetric ? 1.2 : 7 / math.max(scale, 0.2);
      final end = Offset(b.x - ux * (b.radius + tipPadding),
          b.y - uy * (b.radius + tipPadding));

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;

      if (family == GraphFamily.love && !onPath) {
        _paintDashedLine(canvas, start, end, paint, 6 / scale, 5 / scale);
      } else {
        canvas.drawLine(start, end, paint);
      }

      // 箭头：只在有方向且缩放够大时画，否则糊成一团
      if (!kind.symmetric && scale > 0.4) {
        _paintArrow(canvas, start, end, color, width);
      }
    }
  }

  void _paintArrow(
      Canvas canvas, Offset from, Offset to, Color color, double width) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance < 1) return;
    final ux = dx / distance;
    final uy = dy / distance;
    final length = 9 / math.max(scale, 0.3);
    final spread = 4.2 / math.max(scale, 0.3);
    final left = Offset(
      to.dx - ux * length - uy * spread,
      to.dy - uy * length + ux * spread,
    );
    final right = Offset(
      to.dx - ux * length + uy * spread,
      to.dy - uy * length - ux * spread,
    );
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  // ───────────────────────────── 节点 ─────────────────────────────

  void _paintNodes(Canvas canvas, Map<int, int>? hops, Set<int> pathNodes) {
    for (final node in layout.nodes) {
      final entity = entityById[node.id];
      if (entity == null) continue;
      final kind = EntityKind.parse(entity.kind);
      final brightness = dark ? Brightness.dark : Brightness.light;
      final base = kind.color(brightness);
      final focused = selectedId == node.id || focusId == node.id;
      final dim = _nodeDim(node.id, hops, focused);
      if (dim <= 0.01) continue;

      final center = Offset(node.x, node.y);

      if (focused) {
        canvas.drawCircle(
          center,
          node.radius + 9 / scale,
          Paint()..color = base.withValues(alpha: 0.16 * dim),
        );
      }
      // 最短路经过的节点：金色细环
      if (pathNodes.contains(node.id)) {
        canvas.drawCircle(
          center,
          node.radius + 3.5,
          Paint()
            ..color = Mo.gold.withValues(alpha: 0.95)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 / math.max(scale, 0.2),
        );
      }
      // 多选：墨色外环
      if (selection.contains(node.id)) {
        canvas.drawCircle(
          center,
          node.radius + 4.5 / scale,
          Paint()
            ..color = _ink.withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6 / math.max(scale, 0.2),
        );
      }

      final fill = Color.alphaBlend(
        base.withValues(alpha: 0.12 * dim),
        _paper.withValues(alpha: 1),
      );
      canvas.drawCircle(center, node.radius, Paint()..color = fill);
      canvas.drawCircle(
        center,
        node.radius,
        Paint()
          ..color = base.withValues(alpha: 0.92 * dim)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 / math.max(scale, 0.2),
      );

      // 还没进正文：加一圈虚环，提醒「设定里有、故事里没有」
      if ((mentionCounts[node.id] ?? 0) == 0) {
        _paintDashedCircle(
          canvas,
          center,
          node.radius + 3.4 / math.max(scale, 0.2),
          Paint()
            ..color = _muted.withValues(alpha: 0.55 * dim)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1 / math.max(scale, 0.2),
          3.2 / math.max(scale, 0.2),
          3.2 / math.max(scale, 0.2),
        );
      }

      // 已故：一道斜杠
      if (entity.status == 'dead') {
        final slash = Paint()
          ..color = _paper
          ..strokeWidth = 2.2 / math.max(scale, 0.2)
          ..strokeCap = StrokeCap.round;
        final d = node.radius * 0.52;
        canvas.drawLine(
          center + Offset(-d, d),
          center + Offset(d, -d),
          slash,
        );
      }

      // 钉住的节点标一个小点
      if (node.pinned) {
        canvas.drawCircle(
          center + Offset(node.radius * 0.7, -node.radius * 0.7),
          2.6 / math.max(scale, 0.2),
          Paint()..color = _ink.withValues(alpha: 0.5),
        );
      }
    }
  }

  /// 节点里的首字：graph 上最省地方的「我是谁」。
  void _paintGlyphs(Canvas canvas) {
    for (final node in layout.nodes) {
      final entity = entityById[node.id];
      if (entity == null) continue;
      final screenRadius = node.radius * scale;
      if (screenRadius < 7) continue;
      final focused = selectedId == node.id || focusId == node.id;
      final dim = _nodeDim(node.id, hopMap, focused);
      if (dim <= 0.05) continue;
      final glyph = _firstGlyph(entity.name);
      if (glyph.isEmpty) continue;
      final fontSize = (screenRadius * 0.82).clamp(9.0, 20.0);
      final kind = EntityKind.parse(entity.kind);
      final color = kind
          .color(dark ? Brightness.dark : Brightness.light)
          .withValues(alpha: 0.92 * dim);
      final key = 'glyph-${entity.id}-${(fontSize * 2).round()}';
      final painter = labelCache.get(
        key,
        glyph,
        TextStyle(
          fontSize: fontSize,
          height: 1,
          fontWeight: FontWeight.w600,
          color: color,
          fontFamily: Serif.family,
          fontFamilyFallback: Serif.fallback,
        ),
      );
      final center = _screen(node.x, node.y);
      painter.paint(
        canvas,
        Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
      );
    }
  }

  void _paintEdgeLabels(
    Canvas canvas,
    Size size,
    GraphDetail detail,
    Map<int, int>? hops,
  ) {
    if (!showEdgeLabel(detail, force: forceLabels)) return;
    var drawn = 0;
    for (var i = 0; i < layout.edges.length; i++) {
      if (drawn >= 28) break;
      final edge = layout.edges[i];
      final a = layout.nodes[edge.a];
      final b = layout.nodes[edge.b];
      if (!_edgeVisible(a.id, b.id, hops)) continue;
      if (hops != null && hops[a.id] != null && hops[a.id]! > 1) continue;
      final start = _screen(a.x, a.y);
      final end = _screen(b.x, b.y);
      if ((end - start).distance < 46) continue;
      final label = RelationKind.parse(relationLabel(i)).label;
      final family = graphFamilyOf(relationLabel(i));
      final painter = labelCache.get(
        'edge-$i',
        label,
        TextStyle(
          fontSize: 9.5,
          height: 1.2,
          color: graphFamilyColor(family, dark: dark, colorblind: colorblind)
              .withValues(alpha: 0.9),
        ),
      );
      final center = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
      final left = center.dx - painter.width / 2;
      final top = center.dy - painter.height / 2;
      if (left < -80 ||
          top < -20 ||
          left > size.width + 80 ||
          top > size.height + 20) {
        continue;
      }
      _paintHalo(canvas, left, top, painter.width, painter.height);
      painter.paint(canvas, Offset(left, top));
      drawn++;
    }
  }

  void _paintNodeLabels(
    Canvas canvas,
    Size size,
    GraphDetail detail,
    Map<int, int>? hops,
  ) {
    for (final node in layout.nodes) {
      final entity = entityById[node.id];
      if (entity == null) continue;
      final focused = selectedId == node.id || focusId == node.id;
      if (hops != null) {
        final hop = hops[node.id];
        if (hop == null || hop > 2) continue;
      }
      final degree = _degreeOf(node.id);
      if (!showNodeName(
        detail,
        importance: entity.importance,
        degree: degree,
        focused: focused,
      )) {
        continue;
      }
      final kind = EntityKind.parse(entity.kind);
      final kindColor = kind.color(dark ? Brightness.dark : Brightness.light);
      final screen = _screen(node.x, node.y);
      final radius = node.radius * scale;
      if (screen.dx < -140 || screen.dy < -80) continue;
      if (screen.dx > size.width + 140 || screen.dy > size.height + 80)
        continue;

      final color = focused
          ? Color.alphaBlend(kindColor.withValues(alpha: 0.30), _ink)
          : _ink.withValues(alpha: 0.9);
      final namePainter = labelCache.get(
        'name-${entity.id}-${focused ? 'f' : 'n'}',
        entity.name,
        TextStyle(
          fontSize: focused ? 13.5 : 12,
          height: 1.2,
          fontWeight: focused ? FontWeight.w600 : FontWeight.w500,
          color: color,
          fontFamily: Serif.family,
          fontFamilyFallback: Serif.fallback,
        ),
      );
      final top = screen.dy + radius + 3;
      final left = screen.dx - namePainter.width / 2;
      _paintHalo(canvas, left, top, namePainter.width, namePainter.height);
      namePainter.paint(canvas, Offset(left, top));

      if (showNodeKindLabel(
        detail,
        importance: entity.importance,
        degree: degree,
        focused: focused,
      )) {
        final count = mentionCounts[entity.id] ?? 0;
        final typeText =
            focused && count > 0 ? '${kind.label} · 正文 $count 次' : kind.label;
        final typePainter = labelCache.get(
          'type-${entity.id}-${focused ? 'f' : 'n'}-$count',
          typeText,
          TextStyle(fontSize: 9.5, height: 1.2, color: _muted),
        );
        final typeTop = top + namePainter.height + 1.5;
        final typeLeft = screen.dx - typePainter.width / 2;
        _paintHalo(
            canvas, typeLeft, typeTop, typePainter.width, typePainter.height);
        typePainter.paint(canvas, Offset(typeLeft, typeTop));
      }
    }
  }

  // ───────────────────────────── 状态计算 ─────────────────────────────

  int _degreeOf(int entityId) {
    var degree = 0;
    for (final edge in layout.edges) {
      if (layout.nodes[edge.a].id == entityId ||
          layout.nodes[edge.b].id == entityId) {
        degree++;
      }
    }
    return degree;
  }

  double _nodeDim(int id, Map<int, int>? hops, bool focused) {
    if (focused) return 1;
    if (hops != null) {
      final hop = hops[id];
      if (hop == null) return 0.12;
      if (hop <= 1) return 1;
      if (hop == 2) return 0.55;
      return 0.12;
    }
    if (selection.isNotEmpty) {
      return selection.contains(id) ? 1 : 0.3;
    }
    return 1;
  }

  double _edgeDim(int a, int b, Map<int, int>? hops, Set<int> pathNodes) {
    if (pathIds.length > 1) {
      return _onPath(a, b) ? 1 : 0.10;
    }
    if (hops != null) {
      final ha = hops[a];
      final hb = hops[b];
      if (ha == null && hb == null) return 0.06;
      final worst = math.max(ha ?? 99, hb ?? 99);
      if (worst <= 1) return 1;
      if (worst == 2) return 0.5;
      return 0.06;
    }
    if (selection.isNotEmpty) {
      return selection.contains(a) || selection.contains(b) ? 1 : 0.25;
    }
    return 1;
  }

  bool _edgeVisible(int a, int b, Map<int, int>? hops) {
    if (hops == null) return true;
    final ha = hops[a] ?? 99;
    final hb = hops[b] ?? 99;
    return math.max(ha, hb) <= 2;
  }

  bool _onPath(int a, int b) {
    if (pathIds.length < 2) return false;
    for (var i = 0; i + 1 < pathIds.length; i++) {
      final p = pathIds[i];
      final q = pathIds[i + 1];
      if ((p == a && q == b) || (p == b && q == a)) return true;
    }
    return false;
  }

  Offset _screen(double x, double y) =>
      Offset(x * scale + offset.dx, y * scale + offset.dy);

  void _paintHalo(
    Canvas canvas,
    double left,
    double top,
    double width,
    double height,
  ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left - 4, top - 1.5, width + 8, height + 3),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, Paint()..color = _paper.withValues(alpha: 0.78));
  }

  // ───────────────────────────── 几何小工具 ─────────────────────────────

  List<Offset> _convexHull(List<Offset> points) {
    if (points.length < 3) return const [];
    final sorted = points.toList()
      ..sort(
          (a, b) => a.dx == b.dx ? a.dy.compareTo(b.dy) : a.dx.compareTo(b.dx));
    double cross(Offset o, Offset a, Offset b) =>
        (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final lower = <Offset>[];
    for (final point in sorted) {
      while (lower.length >= 2 &&
          cross(lower[lower.length - 2], lower.last, point) <= 0) {
        lower.removeLast();
      }
      lower.add(point);
    }
    final upper = <Offset>[];
    for (final point in sorted.reversed) {
      while (upper.length >= 2 &&
          cross(upper[upper.length - 2], upper.last, point) <= 0) {
        upper.removeLast();
      }
      upper.add(point);
    }
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  Offset _centroid(List<Offset> points) {
    var x = 0.0;
    var y = 0.0;
    for (final point in points) {
      x += point.dx;
      y += point.dy;
    }
    return Offset(x / points.length, y / points.length);
  }

  List<Offset> _chaikin(List<Offset> points, int iterations) {
    var current = points;
    for (var i = 0; i < iterations; i++) {
      if (current.length < 3) return current;
      final next = <Offset>[];
      for (var j = 0; j < current.length; j++) {
        final p = current[j];
        final q = current[(j + 1) % current.length];
        next.add(p * 0.75 + q * 0.25);
        next.add(p * 0.25 + q * 0.75);
      }
      current = next;
    }
    return current;
  }

  Path _closedPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();
    return path;
  }

  void _paintDashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  void _paintDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double dash,
    double gap,
  ) {
    final delta = end - start;
    final length = delta.distance;
    if (length < 1) return;
    final unit = delta / length;
    var distance = 0.0;
    while (distance < length) {
      final next = math.min(distance + dash, length);
      canvas.drawLine(start + unit * distance, start + unit * next, paint);
      distance = next + gap;
    }
  }

  void _paintDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
    double dash,
    double gap,
  ) {
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    _paintDashedPath(canvas, path, paint, dash, gap);
  }

  String _firstGlyph(String name) {
    if (name.isEmpty) return '';
    final rune = name.runes.first;
    return String.fromCharCode(rune);
  }

  @override
  bool shouldRepaint(GraphPainter old) => true;
}

/// TextPainter 缓存：布局一次，逐帧复用。
class LabelCache {
  final _painters = <String, TextPainter>{};

  TextPainter get(String key, String text, TextStyle style) {
    final cached = _painters[key];
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 140);
    _painters[key] = painter;
    return painter;
  }

  void clear() => _painters.clear();
}
