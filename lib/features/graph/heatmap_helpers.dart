/// 实体 × 章节 出场热力的纯逻辑。
///
/// 这个文件刻意不依赖 Flutter / drift，`test/heatmap_helpers_test.dart`
/// 直接调用即可验证——热力图的颜色只是「次数 → 档位」的映射，
/// 真正容易算错的是「哪些实体该出现、列和行怎么对齐」，所以把这层单独拎出来。
library;

/// 实体在矩阵里的一行所需的静态信息。
class HeatEntityRef {
  const HeatEntityRef({required this.id, required this.name, required this.kind});

  final int id;
  final String name;
  final String kind;
}

/// 一行热力：counts 与 EntityHeatMatrix.chapterIds 同序对齐。
class EntityHeatRow {
  const EntityHeatRow({
    required this.entityId,
    required this.name,
    required this.kind,
    required this.counts,
  });

  final int entityId;
  final String name;
  final String kind;

  /// 每章的出场次数；章节按 index 升序。
  final List<int> counts;

  /// 全书总出场次数。
  int get total => counts.fold(0, (sum, value) => sum + value);

  /// 有出场的章节数——用来区分「某章刷了 30 次」和「三十章都出现」。
  int get activeChapters => counts.where((value) => value > 0).length;

  /// 单章最高出场次数，用于显示「最密的一章」。
  int get peak => counts.isEmpty
      ? 0
      : counts.reduce((a, b) => a > b ? a : b);
}

/// 一张完整的出场热力矩阵。
class EntityHeatMatrix {
  const EntityHeatMatrix({required this.chapterIds, required this.rows});

  /// 列：章节 id，按章节序号升序。
  final List<int> chapterIds;

  /// 行：实体，按总出场次数降序（同数按名字排）。
  final List<EntityHeatRow> rows;

  int get maxTotal => rows.isEmpty
      ? 0
      : rows.map((row) => row.total).reduce((a, b) => a > b ? a : b);

  int get maxCell => rows.isEmpty
      ? 0
      : rows
          .map((row) => row.peak)
          .reduce((a, b) => a > b ? a : b);

  /// 所有行加起来的总出场次数。
  int get grandTotal => rows.fold(0, (sum, row) => sum + row.total);
}

/// 次数 → 热力档位（0 空、1~4 由浅到深）。
///
/// 档位边界按「一章里一个实体被提到几次」的真实分布定：
/// 1 次是最常见的一笔带过，2~3 次算有戏份，4~6 次是重头，7 次以上基本是
/// 整章围着它转。分档而不是线性插值，是为了让矩阵一眼扫得出节奏。
int heatLevel(int count) {
  if (count <= 0) return 0;
  if (count == 1) return 1;
  if (count <= 3) return 2;
  if (count <= 6) return 3;
  return 4;
}

/// 档位 → 透明度（0 表示不画）。
double heatOpacity(int level) {
  switch (level) {
    case 1:
      return 0.16;
    case 2:
      return 0.34;
    case 3:
      return 0.56;
    case 4:
      return 0.82;
    default:
      return 0;
  }
}

/// 构建矩阵。
///
/// 容错策略：mentions 里出现不认识的实体或章节 id 时直接跳过——导入旧同步包、
/// 或用户在别的设备删了章节，都可能留下这种孤儿提及，不能让页面整个崩掉。
/// [onlyMentioned] 为 true 时只保留有出场的实体（默认），否则连零出场的也列出来
/// （用来回答「谁在设定里但正文从没出现」）。
/// [limit] 限制行数（默认 120），超出按总出场降序截断，避免千实体图书卡死。
EntityHeatMatrix buildEntityHeatMatrix({
  required List<HeatEntityRef> entities,
  required List<int> chapterIds,
  required Iterable<MentionRef> mentions,
  bool onlyMentioned = true,
  int limit = 120,
}) {
  final columnOf = <int, int>{
    for (var i = 0; i < chapterIds.length; i++) chapterIds[i]: i,
  };
  final known = <int, HeatEntityRef>{for (final entity in entities) entity.id: entity};

  final cells = <int, List<int>>{};
  for (final mention in mentions) {
    if (!known.containsKey(mention.entityId)) continue;
    final column = columnOf[mention.chapterId];
    if (column == null) continue;
    final row = cells[mention.entityId] ??=
        List<int>.filled(chapterIds.length, 0);
    row[column] += 1;
  }

  final rows = <EntityHeatRow>[];
  for (final entity in entities) {
    final counts =
        cells[entity.id] ?? List<int>.filled(chapterIds.length, 0);
    final total = counts.fold(0, (sum, value) => sum + value);
    if (onlyMentioned && total == 0) continue;
    rows.add(
      EntityHeatRow(
        entityId: entity.id,
        name: entity.name,
        kind: entity.kind,
        counts: List<int>.unmodifiable(counts),
      ),
    );
  }

  rows.sort((a, b) {
    final byTotal = b.total.compareTo(a.total);
    if (byTotal != 0) return byTotal;
    return a.name.compareTo(b.name);
  });

  final limited =
      limit > 0 && rows.length > limit ? rows.sublist(0, limit) : rows;
  return EntityHeatMatrix(
    chapterIds: List<int>.unmodifiable(chapterIds),
    rows: List<EntityHeatRow>.unmodifiable(limited),
  );
}

/// 提及的最小信息（Mention 表里需要的两列）。
class MentionRef {
  const MentionRef({required this.entityId, required this.chapterId});

  final int entityId;
  final int chapterId;
}
