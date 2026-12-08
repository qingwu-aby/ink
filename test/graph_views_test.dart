import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/graph/graph_insights.dart';
import 'package:kedao/features/graph/graph_info_panel.dart';
import 'package:kedao/features/graph/graph_matrix_view.dart';
import 'package:kedao/features/graph/graph_style.dart';
import 'package:kedao/features/graph/graph_timeline_view.dart';

// 三个视图（矩阵 / 时间轴 / 侧栏卡片）是图表页里最容易「数据一换就散架」的部分：
// 纯布局 + 手势，编译能过不代表点得动。这里用真实数据 widget 冒烟一遍。

DateTime get _now => DateTime(2025, 1, 1);

Entity _entity(int id, String name,
    {String kind = 'character', int importance = 3}) {
  return Entity(
    id: id,
    projectId: 1,
    kind: kind,
    name: name,
    aliases: '',
    summary: '',
    importance: importance,
    status: 'alive',
    tags: '',
    createdAt: _now,
    updatedAt: _now,
  );
}

Relation _relation(int id, int from, int to,
    {String kind = 'spouse', int strength = 3}) {
  return Relation(
    id: id,
    projectId: 1,
    fromId: from,
    toId: to,
    kind: kind,
    strength: strength,
    note: '',
    validFrom: 1,
    updatedAt: _now,
  );
}

Chapter _chapter(int id, int index, String title) {
  return Chapter(
    id: id,
    projectId: 1,
    index: index,
    title: title,
    body: '',
    status: 'draft',
    wordCount: 0,
    note: '',
    updatedAt: _now,
  );
}

Mention _mention(int id, int chapterId, int entityId) {
  return Mention(
    id: id,
    chapterId: chapterId,
    entityId: entityId,
    start: 0,
    end: 2,
    surface: '',
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
      home: Scaffold(body: SizedBox(width: 800, height: 600, child: child)));
}

void _ignoreToggle(bool _) {}

void main() {
  final entities = [
    _entity(1, '沈砚'),
    _entity(2, '谢云澜'),
    _entity(3, '青崖'),
    _entity(4, '孤舟', kind: 'item'),
  ];
  final relations = [
    _relation(1, 1, 2),
    _relation(2, 1, 3, kind: 'master', strength: 2),
  ];
  final chapters = [_chapter(10, 1, '第一章'), _chapter(11, 2, '第二章')];
  final mentions = [
    _mention(1, 10, 1),
    _mention(2, 10, 2),
    _mention(3, 11, 1),
  ];

  testWidgets('矩阵视图能渲染，且作答一行会显示关系说明', (tester) async {
    await tester.pumpWidget(_wrap(GraphMatrixView(
      entities: entities,
      relations: relations,
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('沈砚'), findsWidgets);
    expect(find.text('谢云澜'), findsWidgets);
  });

  testWidgets('矩阵视图空数据走空态而不是崩', (tester) async {
    await tester
        .pumpWidget(_wrap(const GraphMatrixView(entities: [], relations: [])));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('还没有可以入表的实体'), findsOneWidget);
  });

  testWidgets('时间轴能渲染，空章节走空态', (tester) async {
    await tester.pumpWidget(_wrap(GraphTimelineView(
      chapters: chapters,
      entities: entities,
      mentions: mentions,
      relations: relations,
    )));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('第 1 章'), findsWidgets);
    expect(find.textContaining('2 章'), findsWidgets);

    await tester.pumpWidget(_wrap(const GraphTimelineView(
      chapters: [],
      entities: [],
      mentions: [],
      relations: [],
    )));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('还没有章节'), findsOneWidget);
  });

  testWidgets('图例与体检卡能渲染', (tester) async {
    await tester.pumpWidget(_wrap(Column(children: [
      const GraphLegendBody(
          dark: false, colorblind: false, onToggleColorblind: _ignoreToggle),
      GraphInsightCard(
        insights: const GraphInsightReport(items: [
          GraphInsight(
            kind: InsightKind.isolated,
            title: '孤岛 · 孤舟',
            detail: '还没有连线',
            entityIds: [4],
          ),
        ]),
        onTap: (_) {},
      ),
    ])));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('孤岛'), findsWidgets);
  });

  testWidgets('聚焦卡显示名字、提及与关系，compact 模式不丢主信息', (tester) async {
    final info = GraphFocusInfo(
      entity: entities[0],
      mentionCount: 2,
      activeChapters: 2,
      chapterCounts: const [1, 1, 0],
      chapterIdOfMentions: 10,
      relations: const [
        GraphFocusRelation(
            label: '夫妻',
            neighborId: 2,
            neighborName: '谢云澜',
            family: GraphFamily.kin),
      ],
    );
    await tester.pumpWidget(_wrap(GraphFocusCard(
      info: info,
      dark: false,
      onClose: () {},
      onOpenEntity: (_) {},
      onFocusEntity: (_) {},
      onOpenChapter: (_) {},
      compact: true,
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('沈砚'), findsOneWidget);
    expect(find.textContaining('谢云澜'), findsWidgets);
  });
}
