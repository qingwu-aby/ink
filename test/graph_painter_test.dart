import 'dart:ui' as ui;
import 'dart:ui' show Canvas, Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/graph/force_layout.dart';
import 'package:kedao/domain/graph/graph_builder.dart';
import 'package:kedao/features/graph/graph_painter.dart';
import 'package:kedao/features/graph/graph_style.dart';

// 绘制层是纯 Canvas 代码，最容易出两类问题：空数据把界面画崩，以及
// 「看起来画了但其实什么都没画出来」。这里用 PictureRecorder 真画一遍，
// 再检查像素不是全空。

DateTime get _now => DateTime(2025, 1, 1);

Entity entity(int id, String name, {String kind = 'character'}) => Entity(
      id: id,
      projectId: 1,
      kind: kind,
      name: name,
      aliases: '',
      summary: '',
      importance: 3,
      status: 'alive',
      tags: '',
      createdAt: _now,
      updatedAt: _now,
    );

Relation relation(int id, int fromId, int toId,
        {String kind = 'friend', int strength = 3}) =>
    Relation(
      id: id,
      projectId: 1,
      fromId: fromId,
      toId: toId,
      kind: kind,
      strength: strength,
      note: '',
      validFrom: 1,
      updatedAt: _now,
    );

GraphPainter painterFor(
  GraphScene scene, {
  double scale = 1,
  bool dark = false,
  Map<int, int> mentionCounts = const {},
}) =>
    GraphPainter(
      layout: scene.layout,
      entityById: scene.entityById,
      relationLabel: (index) =>
          index < scene.edgeKinds.length ? scene.edgeKinds[index] : 'other',
      scale: scale,
      offset: Offset.zero,
      dark: dark,
      selectedId: null,
      focusId: null,
      mentionCounts: mentionCounts,
      highlightKinds: const {},
      labelCache: LabelCache(),
      forceLabels: true,
      clusters: const [],
      showClusters: false,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('空布局可以绘制，不抛异常', () {
    final painter = painterFor(
      GraphScene(
        layout: ForceLayout(nodes: const [], edges: const []),
        edgeRelations: const [],
        entityById: const {},
      ),
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    expect(
      () => painter.paint(canvas, const Size(600, 400)),
      returnsNormally,
    );
    recorder.endRecording().dispose();
  });

  test('单节点 + 提及计数：真画出来，且中心像素不是背景色', () async {
    final scene = buildGraphScene(
      [entity(1, '沈砚'), entity(2, '柳氏', kind: 'location')],
      [relation(9, 1, 2)],
    );
    scene.layout.seed(spacing: 80);
    for (var i = 0; i < 200; i++) {
      scene.layout.step();
    }
    expect(scene.layout.nodes.length, 2);

    // 把图放到画布中心，避免节点跑出可视区
    final bounds = scene.layout.bounds();
    final painter = GraphPainter(
      layout: scene.layout,
      entityById: scene.entityById,
      relationLabel: (index) =>
          index < scene.edgeKinds.length ? scene.edgeKinds[index] : 'other',
      scale: 1.4,
      offset: const Offset(300, 220) - bounds.center * 1.4,
      dark: false,
      selectedId: 1,
      focusId: 1,
      mentionCounts: const {1: 12, 2: 3},
      highlightKinds: const {},
      labelCache: LabelCache(),
      forceLabels: true,
    );

    final recorder = ui.PictureRecorder();
    const size = Size(600, 440);
    painter.paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(600, 440);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bytes, isNotNull);
    expect(bytes!.lengthInBytes, 600 * 440 * 4);

    // 统计非纸色像素：画了东西就不该是整张纯底色
    final pixels = bytes.buffer.asUint8List();
    var painted = 0;
    for (var i = 0; i < pixels.length; i += 4) {
      final r = pixels[i];
      final g = pixels[i + 1];
      final b = pixels[i + 2];
      if ((r - 255).abs() > 6 || (g - 255).abs() > 6 || (b - 255).abs() > 6) {
        painted++;
      }
    }
    expect(painted, greaterThan(200));

    image.dispose();
    picture.dispose();
  });

  test('高亮过滤与聚焦压暗参数都能安全接受', () {
    final scene = buildGraphScene(
      [entity(1, '甲'), entity(2, '乙')],
      [relation(1, 1, 2)],
    );
    scene.layout.seed();
    for (var i = 0; i < 60; i++) {
      scene.layout.step();
    }
    final painter = GraphPainter(
      layout: scene.layout,
      entityById: scene.entityById,
      relationLabel: (_) => 'friend',
      scale: 0.3,
      offset: const Offset(100, 100),
      dark: true,
      selectedId: 2,
      focusId: 1,
      mentionCounts: const {},
      highlightKinds: const {'character'},
      labelCache: LabelCache(),
      selection: const {2},
      pathIds: const [1, 2],
      hopMap: const {1: 0, 2: 1},
      colorblind: true,
      showClusters: true,
      clusters: const [],
    );
    final recorder = ui.PictureRecorder();
    expect(
      () => painter.paint(Canvas(recorder), const Size(400, 300)),
      returnsNormally,
    );
    recorder.endRecording().dispose();
  });

  test('线宽与透明度随强度单调（视觉语法回归）', () {
    expect(graphEdgeWidth(5), greaterThan(graphEdgeWidth(1)));
    expect(graphEdgeAlpha(5), greaterThan(graphEdgeAlpha(1)));
  });
}
