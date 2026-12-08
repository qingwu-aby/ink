library;

import 'package:flutter/material.dart';

/// 关系的五个视觉家族。14 种关系压到 5 种颜色，是为了让人一眼扫出
/// 「哪条线是亲缘、哪条是敌对」，而不是去认 14 种色相。
enum GraphFamily { kin, ally, hostile, love, other }

extension GraphFamilyInfo on GraphFamily {
  String get label => switch (this) {
        GraphFamily.kin => '亲缘',
        GraphFamily.ally => '同盟',
        GraphFamily.hostile => '敌对',
        GraphFamily.love => '倾心',
        GraphFamily.other => '其他',
      };
}

const _familyLight = <GraphFamily, Color>{
  GraphFamily.kin: Color(0xFF37596B),
  GraphFamily.ally: Color(0xFF3F7A6E),
  GraphFamily.hostile: Color(0xFFB03A2E),
  GraphFamily.love: Color(0xFF7A4E6E),
  GraphFamily.other: Color(0xFFA8792B),
};

const _familyDark = <GraphFamily, Color>{
  GraphFamily.kin: Color(0xFF6D93AC),
  GraphFamily.ally: Color(0xFF6FB3A4),
  GraphFamily.hostile: Color(0xFFDD7A69),
  GraphFamily.love: Color(0xFFB08AA4),
  GraphFamily.other: Color(0xFFD9A84E),
};

/// 色弱友好配色（Okabe-Ito 派生）：蓝/绿/朱/紫/橙。
/// 刻意避开难分的红绿对，仍保留「冷暖」直觉。
const _familyColorblind = <GraphFamily, Color>{
  GraphFamily.kin: Color(0xFF0072B2),
  GraphFamily.ally: Color(0xFF009E73),
  GraphFamily.hostile: Color(0xFFD55E00),
  GraphFamily.love: Color(0xFFCC79A7),
  GraphFamily.other: Color(0xFFE69F00),
};

Color graphFamilyColor(
  GraphFamily family, {
  required bool dark,
  bool colorblind = false,
}) {
  if (colorblind) return _familyColorblind[family]!;
  return (dark ? _familyDark : _familyLight)[family]!;
}

/// 关系类型 → 视觉家族。14 种关系一个都不能漏，测试里逐条核对。
GraphFamily graphFamilyOf(String relationKind) {
  switch (relationKind) {
    case 'parent':
    case 'sibling':
    case 'clan':
    case 'spouse':
    case 'mentor':
      return GraphFamily.kin;
    case 'friend':
    case 'ally':
    case 'peer':
    case 'liege':
      return GraphFamily.ally;
    case 'enemy':
    case 'rival':
      return GraphFamily.hostile;
    case 'crush':
      return GraphFamily.love;
    case 'knows':
    case 'other':
    default:
      return GraphFamily.other;
  }
}

/// 线宽：强度 1–5 对应 1.3–2.9px（屏幕像素，绘制时按缩放折算）。
double graphEdgeWidth(double strength) =>
    (0.9 + strength.clamp(1, 5) * 0.38).clamp(1.1, 3.0);

/// 线的不透明度：弱关系退到背景里，强关系立起来。
double graphEdgeAlpha(double strength) =>
    (0.30 + strength.clamp(1, 5) * 0.09).clamp(0.3, 0.85);

/// 缩放三级：结构模式（<0.42，只看骨架与圈屿）→ 核心（<0.78，重要节点带名）
/// → 全量（全部标签）。
enum GraphDetail { structure, core, all }

GraphDetail graphDetailForScale(double scale) => scale < 0.42
    ? GraphDetail.structure
    : (scale < 0.78 ? GraphDetail.core : GraphDetail.all);

/// 名字标签的显示规则。
bool showNodeName(
  GraphDetail detail, {
  required int importance,
  required int degree,
  bool focused = false,
}) {
  if (focused) return true;
  return switch (detail) {
    GraphDetail.structure => false,
    GraphDetail.core => importance >= 3 || degree >= 3,
    GraphDetail.all => true,
  };
}

/// 类型标签（名字下面那行小字）的显示规则：比名字更克制。
bool showNodeKindLabel(
  GraphDetail detail, {
  required int importance,
  required int degree,
  bool focused = false,
}) {
  if (focused) return true;
  return detail == GraphDetail.all && (importance >= 2 || degree >= 2);
}

/// 关系标签（线中间的关系名）只在全量层级出现，否则会糊成一片。
bool showEdgeLabel(GraphDetail detail, {bool force = false}) =>
    force || detail == GraphDetail.all;

/// 圈屿（连通分量）凸包外扩的像素。
const double graphHullPadding = 26;

/// 聚焦卡的热力条档位配色需要跟热力图一致，这里只给「档位→透明度」的
/// 映射（颜色在 UI 层乘上去）。
const List<double> graphHeatOpacities = [0, 0.16, 0.34, 0.56, 0.82];
