import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/features/graph/graph_style.dart';

// 视觉语法是整个图谱的「共同语言」：画布、图例、矩阵、导出都从这里取值。
// 这些规则一旦歪了，界面会悄悄变成两套说法，所以逐条钉死。

void main() {
  group('关系家族映射', () {
    test('十四种关系都有归属', () {
      const expected = {
        'parent': GraphFamily.kin,
        'sibling': GraphFamily.kin,
        'clan': GraphFamily.kin,
        'spouse': GraphFamily.kin,
        'mentor': GraphFamily.kin,
        'friend': GraphFamily.ally,
        'ally': GraphFamily.ally,
        'peer': GraphFamily.ally,
        'liege': GraphFamily.ally,
        'enemy': GraphFamily.hostile,
        'rival': GraphFamily.hostile,
        'crush': GraphFamily.love,
        'knows': GraphFamily.other,
        'other': GraphFamily.other,
      };
      expected.forEach((kind, family) {
        expect(graphFamilyOf(kind), family, reason: kind);
      });
      expect(graphFamilyOf('no_such_kind'), GraphFamily.other);
    });

    test('五个家族的名字不重复且都不为空', () {
      final labels = GraphFamily.values.map((family) => family.label).toList();
      expect(labels.toSet().length, labels.length);
      expect(labels.every((label) => label.trim().isNotEmpty), isTrue);
    });
  });

  group('颜色', () {
    test('五族同主题内互不相同，亮暗两套都如此', () {
      final light = {
        for (final family in GraphFamily.values)
          graphFamilyColor(family, dark: false),
      };
      final dark = {
        for (final family in GraphFamily.values)
          graphFamilyColor(family, dark: true),
      };
      expect(light.length, GraphFamily.values.length);
      expect(dark.length, GraphFamily.values.length);
    });

    test('色弱配色与默认配色不同，且本身五色互异', () {
      final normal = {
        for (final family in GraphFamily.values)
          graphFamilyColor(family, dark: false),
      };
      final colorblind = {
        for (final family in GraphFamily.values)
          graphFamilyColor(family, dark: false, colorblind: true),
      };
      expect(colorblind.length, GraphFamily.values.length);
      expect(colorblind, isNot(equals(normal)));
    });
  });

  group('线宽与不透明度', () {
    test('强度越大线越粗、越不透明，且落在合理区间', () {
      for (var strength = 1; strength < 5; strength++) {
        expect(
          graphEdgeWidth(strength + 1.0),
          greaterThan(graphEdgeWidth(strength.toDouble())),
        );
        expect(
          graphEdgeAlpha(strength + 1.0),
          greaterThan(graphEdgeAlpha(strength.toDouble())),
        );
      }
      expect(graphEdgeWidth(1), inInclusiveRange(1.1, 3.0));
      expect(graphEdgeWidth(99), inInclusiveRange(1.1, 3.0));
      expect(graphEdgeAlpha(1), greaterThanOrEqualTo(0.3));
      expect(graphEdgeAlpha(99), lessThanOrEqualTo(0.85));
    });
  });

  group('缩放三级', () {
    test('阈值切分正确', () {
      expect(graphDetailForScale(0.1), GraphDetail.structure);
      expect(graphDetailForScale(0.419), GraphDetail.structure);
      expect(graphDetailForScale(0.42), GraphDetail.core);
      expect(graphDetailForScale(0.779), GraphDetail.core);
      expect(graphDetailForScale(0.78), GraphDetail.all);
      expect(graphDetailForScale(1.6), GraphDetail.all);
    });

    test('结构层不画名字，核心层只画重要的，全量层都画', () {
      expect(
        showNodeName(GraphDetail.structure, importance: 5, degree: 9),
        isFalse,
      );
      expect(
        showNodeName(GraphDetail.core, importance: 3, degree: 0),
        isTrue,
      );
      expect(
        showNodeName(GraphDetail.core, importance: 1, degree: 0),
        isFalse,
      );
      expect(
        showNodeName(GraphDetail.core, importance: 1, degree: 3),
        isTrue,
      );
      expect(
        showNodeName(GraphDetail.all, importance: 1, degree: 0),
        isTrue,
      );
      expect(
        showNodeName(GraphDetail.structure,
            importance: 1, degree: 0, focused: true),
        isTrue,
      );
    });

    test('类型小字比名字更克制；关系标签只在全量层出现', () {
      expect(
        showNodeKindLabel(GraphDetail.core, importance: 5, degree: 5),
        isFalse,
      );
      expect(
        showNodeKindLabel(GraphDetail.all, importance: 2, degree: 0),
        isTrue,
      );
      expect(
        showNodeKindLabel(GraphDetail.all, importance: 1, degree: 1),
        isFalse,
      );
      expect(showEdgeLabel(GraphDetail.all), isTrue);
      expect(showEdgeLabel(GraphDetail.core), isFalse);
      expect(showEdgeLabel(GraphDetail.structure, force: true), isTrue);
    });
  });

  test('热力档位单调递增且从 0 起步', () {
    expect(graphHeatOpacities.first, 0);
    for (var i = 1; i < graphHeatOpacities.length; i++) {
      expect(
        graphHeatOpacities[i],
        greaterThan(graphHeatOpacities[i - 1]),
      );
    }
  });
}
