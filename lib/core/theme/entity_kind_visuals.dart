import 'package:flutter/material.dart';

import '../../domain/taxonomy.dart';
import 'palette.dart';

/// 实体类型的颜色与图标属于「展示层」，放在 core/theme。
///
/// 这样 `domain/taxonomy.dart` 可以保持纯 Dart：解析器、数据层、导入/导出
/// 都能直接用 [EntityKind] 而不把 Flutter 拖进 domain。
extension EntityKindVisuals on EntityKind {
  IconData get icon => switch (this) {
        EntityKind.character => Icons.face_outlined,
        EntityKind.location => Icons.place_outlined,
        EntityKind.item => Icons.diamond_outlined,
        EntityKind.faction => Icons.flag_outlined,
        EntityKind.event => Icons.bolt_outlined,
        EntityKind.concept => Icons.auto_awesome_outlined,
      };

  Color get light => switch (this) {
        EntityKind.character => const Color(0xFFB03A2E),
        EntityKind.location => const Color(0xFF3F7A6E),
        EntityKind.item => const Color(0xFFA8792B),
        EntityKind.faction => const Color(0xFF37596B),
        EntityKind.event => const Color(0xFF7A4E6E),
        EntityKind.concept => const Color(0xFF6B665C),
      };

  Color get dark => switch (this) {
        EntityKind.character => const Color(0xFFDD7A69),
        EntityKind.location => const Color(0xFF6FB3A4),
        EntityKind.item => const Color(0xFFD9A84E),
        EntityKind.faction => const Color(0xFF6D93AC),
        EntityKind.event => const Color(0xFFB08AA4),
        EntityKind.concept => const Color(0xFFA39C90),
      };

  Color color(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  Color tint(Brightness brightness) {
    final base = color(brightness);
    return brightness == Brightness.dark
        ? Color.alphaBlend(base.withValues(alpha: 0.22), Mo.nightRaised)
        : Color.alphaBlend(base.withValues(alpha: 0.10), Mo.paperRaised);
  }
}
