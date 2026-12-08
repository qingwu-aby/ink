import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/features/graph/heatmap_helpers.dart';

// 热力图最容易错的是三件事：列对齐、档位边界、以及「不该出现的数据让页面崩掉」。
// 这里把这三件事钉死，界面层只负责画格子。

HeatEntityRef e(int id, String name, {String kind = 'character'}) =>
    HeatEntityRef(id: id, name: name, kind: kind);

MentionRef m(int entityId, int chapterId) =>
    MentionRef(entityId: entityId, chapterId: chapterId);

void main() {
  group('heatLevel 档位', () {
    test('0 次不画', () {
      expect(heatLevel(0), 0);
      expect(heatLevel(-3), 0);
      expect(heatOpacity(0), 0);
    });

    test('按 1 / 2~3 / 4~6 / 7+ 分四档，且透明度单调递增', () {
      expect(heatLevel(1), 1);
      expect(heatLevel(2), 2);
      expect(heatLevel(3), 2);
      expect(heatLevel(4), 3);
      expect(heatLevel(6), 3);
      expect(heatLevel(7), 4);
      expect(heatLevel(99), 4);

      final opacities = [1, 2, 3, 4].map(heatOpacity).toList();
      for (var i = 1; i < opacities.length; i++) {
        expect(opacities[i], greaterThan(opacities[i - 1]));
      }
    });
  });

  group('buildEntityHeatMatrix', () {
    test('行列对齐：counts 与 chapterIds 同序，总次数、出场章数、峰值都对', () {
      final matrix = buildEntityHeatMatrix(
        // 故意把章节 id 顺序打乱：矩阵必须按传入顺序（调用方按 index 排好）对齐
        chapterIds: const [11, 33, 22],
        entities: [e(1, '沈砚'), e(2, '柳氏')],
        mentions: [
          m(1, 33),
          m(1, 33),
          m(1, 11),
          m(2, 22),
          m(2, 22),
          m(2, 22),
          m(2, 22),
        ],
      );

      expect(matrix.chapterIds, [11, 33, 22]);
      expect(matrix.rows.length, 2);

      final shen = matrix.rows.firstWhere((row) => row.entityId == 1);
      // 11 -> 1 次，33 -> 2 次，22 -> 0 次
      expect(shen.counts, [1, 2, 0]);
      expect(shen.total, 3);
      expect(shen.activeChapters, 2);
      expect(shen.peak, 2);

      final liu = matrix.rows.firstWhere((row) => row.entityId == 2);
      expect(liu.counts, [0, 0, 4]);
      expect(liu.peak, 4);
    });

    test('行按总出场降序，同数按名字排', () {
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [1],
        entities: [e(3, '丙'), e(1, '甲'), e(2, '乙')],
        mentions: [m(3, 1), m(2, 1), m(1, 1), m(1, 1)],
      );
      // 同次数按名字排（Dart 字符串默认按码点比较：丙 U+4E19 < 乙 U+4E59）
      expect(matrix.rows.map((row) => row.name).toList(), ['甲', '丙', '乙']);
    });

    test('onlyMentioned=false 时零出场实体也在，且排到最后', () {
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [1, 2],
        entities: [e(1, '在场'), e(2, '设定里存在但没写')],
        mentions: [m(1, 1)],
        onlyMentioned: false,
      );
      expect(matrix.rows.length, 2);
      expect(matrix.rows.last.entityId, 2);
      expect(matrix.rows.last.total, 0);
      expect(matrix.rows.last.counts, [0, 0]);
    });

    test('孤儿提及（未知实体/未知章节）被跳过而不是崩', () {
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [1],
        entities: [e(1, '沈砚')],
        mentions: [m(1, 1), m(999, 1), m(1, 404)],
      );
      expect(matrix.rows.single.counts, [1]);
      expect(matrix.grandTotal, 1);
    });

    test('没有任何章节时返回空矩阵，不抛异常', () {
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [],
        entities: [e(1, '沈砚')],
        mentions: [m(1, 1)],
      );
      // 只有章节集合为空，列数就是 0，行会被 onlyMentioned 过滤掉
      expect(matrix.chapterIds, isEmpty);
      expect(matrix.rows, isEmpty);
      expect(matrix.maxTotal, 0);
      expect(matrix.maxCell, 0);
    });

    test('limit 截断按总出场降序取前 N 行', () {
      final entities = [for (var i = 1; i <= 5; i++) e(i, '角色$i')];
      final mentions = [
        for (var i = 1; i <= 5; i++) ...[
          for (var n = 0; n < i; n++) m(i, 1),
        ],
      ];
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [1],
        entities: entities,
        mentions: mentions,
        limit: 3,
      );
      expect(matrix.rows.length, 3);
      expect(matrix.rows.map((row) => row.entityId).toList(), [5, 4, 3]);
      expect(matrix.maxTotal, 5);
    });

    test('空实体列表不崩', () {
      final matrix = buildEntityHeatMatrix(
        chapterIds: const [1, 2],
        entities: const [],
        mentions: const [],
      );
      expect(matrix.rows, isEmpty);
      expect(matrix.grandTotal, 0);
    });
  });
}
