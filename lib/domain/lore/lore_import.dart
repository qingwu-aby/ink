import 'dart:convert';

import '../../core/utils/import_merge.dart';
import '../../core/utils/text_utils.dart';
import '../../data/db/app_database.dart';
import '../taxonomy.dart';
import 'lore_parser.dart';

/// 设定导入的结果，用来给用户一句话交代「到底写了什么」。
class LoreImportOutcome {
  const LoreImportOutcome({
    this.createdEntities = 0,
    this.mergedEntities = 0,
    this.createdRelations = 0,
    this.skippedRelations = 0,
    this.worldviewWritten = false,
  });

  final int createdEntities;
  final int mergedEntities;
  final int createdRelations;

  /// 一端是文档里没提过的名字，没法连边，跳过（不瞎建实体）。
  final int skippedRelations;
  final bool worldviewWritten;

  int get totalEntities => createdEntities + mergedEntities;

  String get summaryText {
    final parts = <String>[];
    if (createdEntities > 0) parts.add('新增 $createdEntities 个条目');
    if (mergedEntities > 0) parts.add('补充 $mergedEntities 个已有条目');
    if (createdRelations > 0) parts.add('连了 $createdRelations 条关系');
    if (skippedRelations > 0) parts.add('$skippedRelations 条关系缺一端已跳过');
    if (worldviewWritten) parts.add('世界观写进总纲');
    return parts.isEmpty ? '没有可写入的内容' : parts.join('，');
  }
}

/// 把解析出来的设定写进知识库：**只动实体、关系和总纲，不建章节。**
///
/// - 同名（或命中已有别名）的实体不重复建，只补别名与空概要；
/// - 关系两端必须能对上已有 / 新建的实体，对不上就跳过并计数；
/// - 世界观：总纲「核心前提」还空着就写进去，否则追加到「备注」。
Future<LoreImportOutcome> importLore({
  required AppDatabase db,
  required int projectId,
  required List<LoreEntry> entries,
  required List<LoreEntryRelation> relations,
  String worldview = '',
}) async {
  // 一次设定导入一个事务：几十上百条实体/关系逐条 await，中途失败不能留半套知识库。
  return db.transaction(() async {
  final existing = await db.entitiesOf(projectId);
  final byName = <String, Entity>{};
  for (final entity in existing) {
    byName[normalizeImportName(entity.name)] = entity;
    for (final alias in decodeAliases(entity.aliases)) {
      byName.putIfAbsent(normalizeImportName(alias), () => entity);
    }
  }

  var createdEntities = 0;
  var mergedEntities = 0;

  for (final entry in entries) {
    final name = entry.name.trim();
    if (name.isEmpty) continue;
    final match = byName[normalizeImportName(name)];
    if (match != null) {
      final aliases = decodeAliases(match.aliases);
      final fresh = <String>[];
      for (final alias in entry.aliases) {
        final trimmed = alias.trim();
        if (trimmed.isEmpty) continue;
        if (trimmed == match.name) continue;
        if (aliases.contains(trimmed)) continue;
        if (byName.containsKey(normalizeImportName(trimmed))) continue;
        fresh.add(trimmed);
      }
      final wantSummary = match.summary.trim().isEmpty && entry.summary.isNotEmpty;
      if (fresh.isNotEmpty || wantSummary) {
        await db.updateEntity(
          match.copyWith(
            aliases: fresh.isEmpty
                ? match.aliases
                : jsonEncode([...aliases, ...fresh]),
            summary: wantSummary ? entry.summary : match.summary,
          ),
        );
        mergedEntities++;
      }
      continue;
    }

    final id = await db.createEntity(
      projectId: projectId,
      name: name,
      kind: entry.kind.key,
      aliases: entry.aliases,
      summary: entry.summary,
    );
    createdEntities++;
    final created = await db.getEntity(id);
    if (created != null) {
      byName[normalizeImportName(name)] = created;
      for (final alias in entry.aliases) {
        byName.putIfAbsent(normalizeImportName(alias), () => created);
      }
    }
  }

  final existingRelations = await db.relationsOf(projectId);
  final relationKeys = <String>{
    for (final relation in existingRelations)
      '${relation.fromId}|${relation.toId}|${relation.kind}',
  };

  var createdRelations = 0;
  var skippedRelations = 0;
  for (final relation in relations) {
    final from = byName[normalizeImportName(relation.from)];
    final to = byName[normalizeImportName(relation.to)];
    if (from == null || to == null || from.id == to.id) {
      skippedRelations++;
      continue;
    }
    final kind = _normalizeRelationKind(relation.kind);
    final key = '${from.id}|${to.id}|$kind';
    if (!relationKeys.add(key)) continue;
    await db.upsertRelation(
      projectId: projectId,
      fromId: from.id,
      toId: to.id,
      kind: kind,
      note: relation.note,
    );
    createdRelations++;
  }

  var worldviewWritten = false;
  final world = worldview.trim();
  if (world.isNotEmpty) {
    final plan = await db.bookPlanOf(projectId);
    if (plan == null || plan.premise.trim().isEmpty) {
      await db.saveBookPlan(projectId: projectId, premise: world, source: 'import');
    } else {
      final note = plan.notes.trim();
      final appended = note.isEmpty
          ? '## 世界观（导入）\n$world'
          : '$note\n\n## 世界观（导入）\n$world';
      await db.saveBookPlan(projectId: projectId, notes: appended, source: 'import');
    }
    worldviewWritten = true;
  }

  return LoreImportOutcome(
    createdEntities: createdEntities,
    mergedEntities: mergedEntities,
    createdRelations: createdRelations,
    skippedRelations: skippedRelations,
    worldviewWritten: worldviewWritten,
  );
  });
}

/// 实体表里 aliases 存的是 JSON 数组字符串。
List<String> decodeAliases(String raw) =>
    parseStringList(raw, splitSpaces: true);

String _normalizeRelationKind(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return 'other';
  for (final kind in RelationKind.all) {
    if (kind.key == text || kind.label == text) return kind.key;
  }
  return 'other';
}
