import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/palette.dart';
import '../../app/models.dart';
import '../../domain/graph/graph_builder.dart';
import '../../domain/graph/graph_clusters.dart';
import '../../domain/graph/graph_insights.dart';
import '../graph/graph_painter.dart';
import '../graph/graph_style.dart';

/// 把一张图谱渲染成 PNG。用独立的布局实例，不干扰屏幕上那张图的状态。
Future<Uint8List> renderGraphPng({
  required List<Entity> entities,
  required List<Relation> relations,
  required Map<int, int> mentionCounts,
  required String title,
  List<Chapter> chapters = const [],
  List<Mention> mentions = const [],
  Size size = const Size(1400, 1000),
  double pixelRatio = 2,
  bool dark = false,
  bool colorblind = false,
}) async {
  final scene = buildGraphScene(entities, relations);
  final layout = scene.layout;
  layout.seed(spacing: 110);

  // 静默跑到收敛：导出不需要动画，只要一张稳定的图
  var guard = 0;
  while (!layout.isSettled && guard < 1500) {
    layout.step();
    guard++;
  }

  final clusters = clusterEntities(entities: entities, relations: relations);
  final insights = buildGraphInsights(
    entities: entities,
    relations: relations,
    chapters: chapters,
    mentions: mentions,
    mentionCounts: mentionCounts,
  );

  final bounds = layout.bounds();
  const outer = 64.0;
  const header = 92.0;
  const footer = 58.0;
  final scale = math
      .min(
        (size.width - outer * 2) / math.max(bounds.width, 1),
        (size.height - outer * 2 - header - footer) /
            math.max(bounds.height, 1),
      )
      .clamp(0.08, 3.0);
  final offset = Offset(
        size.width / 2,
        header + (size.height - header - footer) / 2,
      ) -
      bounds.center * scale;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(pixelRatio);

  GraphPainter(
    layout: layout,
    entityById: scene.entityById,
    relationLabel: (index) =>
        index < scene.edgeKinds.length ? scene.edgeKinds[index] : 'other',
    scale: scale,
    offset: offset,
    dark: dark,
    selectedId: null,
    focusId: null,
    mentionCounts: mentionCounts,
    highlightKinds: const {},
    labelCache: LabelCache(),
    clusters: clusters,
    showClusters: clusters.length > 1,
    colorblind: colorblind,
    forceLabels: true,
  ).paint(canvas, size);

  _paintHeader(
    canvas,
    size: size,
    title: title,
    entities: entities.length,
    relations: relations.length,
    chapters: chapters.length,
    mentions: mentions.length,
    clusters: clusters.length,
    alerts: insights.alertCount,
    dark: dark,
  );
  _paintLegend(canvas, size: size, dark: dark, colorblind: colorblind);
  _paintFooter(canvas, size: size, dark: dark);

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (size.width * pixelRatio).round(),
    (size.height * pixelRatio).round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List();
}

void _paintHeader(
  Canvas canvas, {
  required Size size,
  required String title,
  required int entities,
  required int relations,
  required int chapters,
  required int mentions,
  required int clusters,
  required int alerts,
  required bool dark,
}) {
  final ink = dark ? Mo.nightInk : Mo.ink;
  final muted = dark ? Mo.nightInkMuted : Mo.inkMuted;

  final titlePainter = TextPainter(
    text: TextSpan(
      text: '《$title》图谱',
      style: TextStyle(
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: ink,
        fontFamily: Serif.family,
        fontFamilyFallback: Serif.fallback,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 900);
  titlePainter.paint(canvas, const Offset(44, 30));

  final subPainter = TextPainter(
    text: TextSpan(
      text: '$entities 个实体 · $relations 条关系 · $chapters 章 · $mentions 处提及',
      style: TextStyle(fontSize: 13.5, color: muted, height: 1.4),
    ),
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
  )..layout(maxWidth: 900);
  subPainter.paint(canvas, Offset(45, 30 + titlePainter.height + 4));

  final scanPainter = TextPainter(
    text: TextSpan(
      text: '圈屿 $clusters · 体检 ${alerts > 0 ? '$alerts 条异常' : '无异常'}',
      style: TextStyle(fontSize: 13.5, color: muted, height: 1.4),
    ),
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
    textAlign: TextAlign.right,
  )..layout(maxWidth: 420);
  scanPainter.paint(
    canvas,
    Offset(size.width - 44 - scanPainter.width, 30),
  );

  final line = Paint()
    ..color = (dark ? Mo.nightLine : Mo.line)
    ..strokeWidth = 1;
  canvas.drawLine(const Offset(44, 76), Offset(44 + 300, 76), line);
}

void _paintLegend(
  Canvas canvas, {
  required Size size,
  required bool dark,
  required bool colorblind,
}) {
  final y = size.height - 40.0;
  var x = 44.0;
  for (final family in GraphFamily.values) {
    final color = graphFamilyColor(
      family,
      dark: dark,
      colorblind: colorblind,
    );
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 20, y),
      Paint()
        ..color = color
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    final label = TextPainter(
      text: TextSpan(
        text: family.label,
        style: TextStyle(
          fontSize: 12,
          color: dark ? Mo.nightInkMuted : Mo.inkMuted,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(x + 26, y - 8));
    x += 26 + label.width + 20;
  }
}

void _paintFooter(
  Canvas canvas, {
  required Size size,
  required bool dark,
}) {
  final muted = dark ? Mo.nightInkMuted : Mo.inkMuted;
  final footer = TextPainter(
    text: TextSpan(
      text: '可道 · ink 导出',
      style: TextStyle(fontSize: 11, color: muted),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout();
  footer.paint(
      canvas, Offset(size.width - 44 - footer.width, size.height - 36));
}
