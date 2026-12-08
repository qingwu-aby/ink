import '../../data/db/app_database.dart';

/// 图谱体检的一条结论。
enum InsightKind { deadMention, stale, missingEdge, isolated }

extension InsightKindInfo on InsightKind {
  /// 严重程度：3 是「设定打架/明显疏漏」，1 是「提个醒」。
  int get severity => switch (this) {
        InsightKind.deadMention => 3,
        InsightKind.stale => 2,
        InsightKind.missingEdge => 2,
        InsightKind.isolated => 1,
      };
}

class GraphInsight {
  const GraphInsight({
    required this.kind,
    required this.title,
    required this.detail,
    this.entityIds = const [],
    this.chapterIds = const [],
  });

  final InsightKind kind;

  /// 一句话结论，直接当卡片标题。
  final String title;

  /// 支撑细节（几个名字、第几章、几次）。
  final String detail;

  /// 点进去要定位的实体。缺边类会带两个，方便多选。
  final List<int> entityIds;
  final List<int> chapterIds;

  int get severity => kind.severity;
}

/// 一次体检的完整结果。
class GraphInsightReport {
  const GraphInsightReport({
    this.items = const [],
    this.isolatedEntities = 0,
    this.missingEdges = 0,
    this.staleEntities = 0,
    this.deadMentions = 0,
    this.neverMentioned = 0,
  });

  final List<GraphInsight> items;
  final int isolatedEntities;
  final int missingEdges;
  final int staleEntities;
  final int deadMentions;

  /// 关系与设定里有、正文里从来没提过——图谱上画虚线圈的那批。
  final int neverMentioned;

  int get total => items.length;

  int get alertCount => items.where((item) => item.severity >= 2).length;
}

/// 按四条规则体检：
/// 1. 已故仍在场：status=dead 且在 deathChapter 之后仍被提及；
/// 2. 角色断档：存活，但最后出场比最新章节落后超过 [staleGap] 章；
/// 3. 同框未连线：两个实体在同一章被提及 ≥2 次（≥2 章），图谱上却没有关系；
/// 4. 孤岛：一条关系都没有的实体。
///
/// 只输出前 [maxItems] 条，但各计数按全量统计。
GraphInsightReport buildGraphInsights({
  required List<Entity> entities,
  required List<Relation> relations,
  required List<Chapter> chapters,
  required List<Mention> mentions,
  Map<int, int> mentionCounts = const {},
  int staleGap = 10,
  int maxItems = 6,
}) {
  if (entities.isEmpty) return const GraphInsightReport();

  final entityById = <int, Entity>{
    for (final entity in entities) entity.id: entity
  };
  final chapterIndex = <int, int>{
    for (final chapter in chapters) chapter.id: chapter.index
  };
  final chapterTitle = <int, String>{
    for (final chapter in chapters) chapter.id: chapter.title
  };

  final degree = <int, int>{};
  final linked = <int, Set<int>>{};
  for (final relation in relations) {
    degree[relation.fromId] = (degree[relation.fromId] ?? 0) + 1;
    degree[relation.toId] = (degree[relation.toId] ?? 0) + 1;
    linked.putIfAbsent(relation.fromId, () => <int>{}).add(relation.toId);
    linked.putIfAbsent(relation.toId, () => <int>{}).add(relation.fromId);
  }

  // 实体 → 出场过的章节序号（只统计认识的章节）
  final chaptersOf = <int, List<int>>{};
  // 章节 → 同章提到的实体集合（算「同框」）
  final entitiesOfChapter = <int, Set<int>>{};
  // 实体 → 各章提及次数（已故后仍提及要看次数）
  final mentionCountByEntityChapter = <int, Map<int, int>>{};
  for (final mention in mentions) {
    if (!entityById.containsKey(mention.entityId)) continue;
    final index = chapterIndex[mention.chapterId];
    if (index == null) continue;
    (chaptersOf[mention.entityId] ??= <int>[]).add(index);
    (entitiesOfChapter[mention.chapterId] ??= <int>{}).add(mention.entityId);
    final perChapter =
        mentionCountByEntityChapter[mention.entityId] ??= <int, int>{};
    perChapter[mention.chapterId] = (perChapter[mention.chapterId] ?? 0) + 1;
  }

  var maxIndex = 0;
  for (final chapter in chapters) {
    if (chapter.index > maxIndex) maxIndex = chapter.index;
  }

  final items = <GraphInsight>[];

  // 1. 已故仍在场
  for (final entity in entities) {
    if (entity.status != 'dead' || entity.deathChapter == null) continue;
    final late = <int>[];
    for (final entry
        in (mentionCountByEntityChapter[entity.id] ?? const {}).entries) {
      final index = chapterIndex[entry.key];
      if (index != null && index > entity.deathChapter!) {
        late.add(entry.value);
      }
    }
    if (late.isEmpty) continue;
    final total = late.fold<int>(0, (sum, value) => sum + value);
    items.add(GraphInsight(
      kind: InsightKind.deadMention,
      title: '${entity.name} 已故仍在场',
      detail: '第 ${entity.deathChapter} 章离场，之后又被提到 $total 次',
      entityIds: [entity.id],
    ));
  }

  // 2. 角色断档（只看存活；最后出场落后最新章节超过 staleGap）
  var staleEntities = 0;
  for (final entity in entities) {
    if (entity.status != 'alive') continue;
    final seen = chaptersOf[entity.id];
    if (seen == null || seen.isEmpty) continue;
    final last = seen.reduce((a, b) => a > b ? a : b);
    if (maxIndex - last <= staleGap) continue;
    staleEntities++;
    items.add(GraphInsight(
      kind: InsightKind.stale,
      title: '${entity.name} 断档',
      detail: '最后出现在第 $last 章，之后 ${maxIndex - last} 章没露面',
      entityIds: [entity.id],
    ));
  }

  // 3. 同框未连线：先统计同章共现次数
  final shared = <int, int>{}; // key = a * 100000 + b（a<b）
  final firstChapter = <int, int>{};
  for (final entry in entitiesOfChapter.entries) {
    final ids = entry.value.toList()..sort();
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = ids[i];
        final b = ids[j];
        if (linked[a]?.contains(b) ?? false) continue;
        final key = a * 100000 + b;
        shared[key] = (shared[key] ?? 0) + 1;
        firstChapter[key] = entry.key;
      }
    }
  }
  final candidates = shared.entries.where((entry) => entry.value >= 2).toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      if (byCount != 0) return byCount;
      return a.key.compareTo(b.key);
    });
  String nameOf(int id) => entityById[id]?.name ?? '?';
  for (final candidate in candidates) {
    final a = candidate.key ~/ 100000;
    final b = candidate.key % 100000;
    items.add(GraphInsight(
      kind: InsightKind.missingEdge,
      title: '${nameOf(a)} 与 ${nameOf(b)} 同框未连线',
      detail:
          '「${chapterTitle[firstChapter[candidate.key]] ?? '某章'}」等 ${candidate.value} 章同框，图谱上还没有关系',
      entityIds: [a, b],
      chapterIds: [firstChapter[candidate.key]!],
    ));
  }

  // 4. 孤岛：一条关系都没有的实体，合并成一条提醒
  final isolated =
      entities.where((entity) => (degree[entity.id] ?? 0) == 0).toList()
        ..sort((a, b) {
          final byImportance = b.importance.compareTo(a.importance);
          if (byImportance != 0) return byImportance;
          return a.name.compareTo(b.name);
        });
  if (isolated.isNotEmpty) {
    final names = isolated.take(3).map((entity) => entity.name).join('、');
    items.add(GraphInsight(
      kind: InsightKind.isolated,
      title: '${isolated.length} 个孤岛实体',
      detail: isolated.length <= 3
          ? '$names 还没有任何关系'
          : '$names 等 ${isolated.length} 个实体还没有任何关系',
      entityIds: [for (final entity in isolated) entity.id],
    ));
  }

  items.sort((a, b) {
    final bySeverity = b.severity.compareTo(a.severity);
    if (bySeverity != 0) return bySeverity;
    return a.kind.index.compareTo(b.kind.index);
  });

  final missingEdges = candidates.length;
  var neverMentioned = 0;
  for (final entity in entities) {
    if ((mentionCounts[entity.id] ?? 0) == 0) neverMentioned++;
  }

  return GraphInsightReport(
    items: List<GraphInsight>.unmodifiable(
      items.length > maxItems ? items.sublist(0, maxItems) : items,
    ),
    isolatedEntities: isolated.length,
    missingEdges: missingEdges,
    staleEntities: staleEntities,
    deadMentions:
        items.where((item) => item.kind == InsightKind.deadMention).length,
    neverMentioned: neverMentioned,
  );
}
