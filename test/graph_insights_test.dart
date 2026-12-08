import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/graph/graph_insights.dart';

// 图谱体检是「替作者盯着设定」的功能，误报会让人不再信任它。
// 四条规则各测正例与反例，边界（差距正好 staleGap 章）也钉住。

DateTime get _now => DateTime(2025, 1, 1);

Entity entity(
  int id,
  String name, {
  String kind = 'character',
  int importance = 3,
  String status = 'alive',
  int? deathChapter,
}) =>
    Entity(
      id: id,
      projectId: 1,
      kind: kind,
      name: name,
      aliases: '',
      summary: '',
      importance: importance,
      status: status,
      deathChapter: deathChapter,
      tags: '',
      createdAt: _now,
      updatedAt: _now,
    );

Chapter chapter(int id, int index) => Chapter(
      id: id,
      projectId: 1,
      index: index,
      title: '第$index章',
      body: '',
      status: 'draft',
      wordCount: 0,
      note: '',
      updatedAt: _now,
    );

Relation relation(
  int id,
  int fromId,
  int toId, {
  String kind = 'friend',
  int strength = 3,
  int validFrom = 1,
}) =>
    Relation(
      id: id,
      projectId: 1,
      fromId: fromId,
      toId: toId,
      kind: kind,
      strength: strength,
      note: '',
      validFrom: validFrom,
      updatedAt: _now,
    );

Mention mention(int entityId, int chapterId, {int id = 1}) => Mention(
      id: id,
      chapterId: chapterId,
      entityId: entityId,
      start: 0,
      end: 1,
      surface: '',
    );

void main() {
  test('没有实体时返回空报告', () {
    final report = buildGraphInsights(
      entities: const [],
      relations: const [],
      chapters: const [],
      mentions: const [],
    );
    expect(report.items, isEmpty);
    expect(report.total, 0);
    expect(report.alertCount, 0);
  });

  group('已故仍在场', () {
    test('死后被提及时给出严重提醒', () {
      final report = buildGraphInsights(
        entities: [entity(1, '沈砚', status: 'dead', deathChapter: 5)],
        relations: const [],
        chapters: [chapter(10, 5), chapter(11, 6), chapter(12, 7)],
        mentions: [
          mention(1, 10),
          mention(1, 11, id: 2),
          mention(1, 11, id: 3),
        ],
      );
      final dead = report.items
          .where((item) => item.kind == InsightKind.deadMention)
          .toList();
      expect(dead.length, 1);
      expect(dead.single.title, contains('已故仍在场'));
      expect(dead.single.severity, 3);
      expect(dead.single.detail, contains('2 次'));
    });

    test('只在死前出现不算', () {
      final report = buildGraphInsights(
        entities: [entity(1, '沈砚', status: 'dead', deathChapter: 5)],
        relations: const [],
        chapters: [chapter(10, 5)],
        mentions: [mention(1, 10)],
      );
      expect(
        report.items.where((item) => item.kind == InsightKind.deadMention),
        isEmpty,
      );
    });

    test('没写死亡章节的死者不算（信息不足，不猜）', () {
      final report = buildGraphInsights(
        entities: [entity(1, '沈砚', status: 'dead')],
        relations: const [],
        chapters: [chapter(10, 5), chapter(11, 9)],
        mentions: [mention(1, 11)],
      );
      expect(
        report.items.where((item) => item.kind == InsightKind.deadMention),
        isEmpty,
      );
    });
  });

  group('角色断档', () {
    test('落后正好 staleGap 章不算，超过 1 章才算', () {
      final chapters = [for (var i = 1; i <= 15; i++) chapter(i, i)];
      final border = buildGraphInsights(
        entities: [entity(1, '柳氏')],
        relations: const [],
        chapters: chapters,
        mentions: [mention(1, 5)],
        staleGap: 10,
      );
      // 15 - 5 = 10，不算断档
      expect(
        border.items.where((item) => item.kind == InsightKind.stale),
        isEmpty,
      );

      final stale = buildGraphInsights(
        entities: [entity(1, '柳氏')],
        relations: const [],
        chapters: chapters,
        mentions: [mention(1, 4)],
        staleGap: 10,
      );
      final items =
          stale.items.where((item) => item.kind == InsightKind.stale).toList();
      expect(items.length, 1);
      expect(items.single.title, contains('断档'));
      expect(stale.staleEntities, 1);
    });

    test('从没出场的不算断档（那是另一类问题）', () {
      final report = buildGraphInsights(
        entities: [entity(1, '柳氏')],
        relations: const [],
        chapters: [chapter(1, 1), chapter(2, 12)],
        mentions: const [],
        mentionCounts: const {1: 0},
      );
      expect(
        report.items.where((item) => item.kind == InsightKind.stale),
        isEmpty,
      );
      expect(report.neverMentioned, 1);
    });
  });

  group('同框未连线', () {
    test('两章同框且没有关系时提醒，带两个实体 id', () {
      final report = buildGraphInsights(
        entities: [entity(1, '林北'), entity(2, '沈青')],
        relations: const [],
        chapters: [chapter(10, 1), chapter(11, 2)],
        mentions: [
          mention(1, 10),
          mention(2, 10, id: 2),
          mention(1, 11, id: 3),
          mention(2, 11, id: 4),
        ],
      );
      final items = report.items
          .where((item) => item.kind == InsightKind.missingEdge)
          .toList();
      expect(items.length, 1);
      expect(items.single.entityIds, containsAll([1, 2]));
      expect(items.single.title, contains('同框未连线'));
      expect(report.missingEdges, 1);
    });

    test('已有关系就不再提醒；只同框一章也不够', () {
      final linked = buildGraphInsights(
        entities: [entity(1, '林北'), entity(2, '沈青')],
        relations: [relation(9, 1, 2)],
        chapters: [chapter(10, 1), chapter(11, 2)],
        mentions: [
          mention(1, 10),
          mention(2, 10, id: 2),
          mention(1, 11, id: 3),
          mention(2, 11, id: 4),
        ],
      );
      expect(
        linked.items.where((item) => item.kind == InsightKind.missingEdge),
        isEmpty,
      );

      final once = buildGraphInsights(
        entities: [entity(1, '林北'), entity(2, '沈青')],
        relations: const [],
        chapters: [chapter(10, 1)],
        mentions: [mention(1, 10), mention(2, 10, id: 2)],
      );
      expect(
        once.items.where((item) => item.kind == InsightKind.missingEdge),
        isEmpty,
      );
    });
  });

  group('孤岛与汇总', () {
    test('没有关系的实体合并成一条孤岛提醒', () {
      final report = buildGraphInsights(
        entities: [
          entity(1, '甲'),
          entity(2, '乙', importance: 5),
          entity(3, '丙', importance: 1),
        ],
        relations: const [],
        chapters: [chapter(10, 1)],
        mentions: [mention(1, 10)],
      );
      final items = report.items
          .where((item) => item.kind == InsightKind.isolated)
          .toList();
      expect(items.length, 1);
      expect(report.isolatedEntities, 3);
      expect(items.single.entityIds.length, 3);
      // 重要度高的排前面，名字进标题
      expect(items.single.detail, startsWith('乙、甲、丙'));
    });

    test('超过 maxItems 只输出前几条，但计数仍按全量', () {
      final entities = [
        for (var i = 1; i <= 8; i++)
          entity(i, '死者$i', status: 'dead', deathChapter: 1),
      ];
      final chapters = [chapter(10, 1), chapter(11, 2)];
      final mentions = [
        for (var i = 1; i <= 8; i++) mention(i, 11, id: i),
      ];
      final report = buildGraphInsights(
        entities: entities,
        relations: const [],
        chapters: chapters,
        mentions: mentions,
        maxItems: 6,
      );
      expect(report.items.length, 6);
      expect(report.deadMentions, 8);
      expect(report.alertCount, 6);
    });

    test('严重度高的排在前面', () {
      final report = buildGraphInsights(
        entities: [
          entity(1, '孤岛甲'),
          entity(2, '亡者', status: 'dead', deathChapter: 1),
        ],
        relations: const [],
        chapters: [chapter(10, 1), chapter(11, 2)],
        mentions: [mention(2, 11)],
      );
      expect(report.items.first.kind, InsightKind.deadMention);
      expect(report.items.last.kind, InsightKind.isolated);
    });
  });
}
