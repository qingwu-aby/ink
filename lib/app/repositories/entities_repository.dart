import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 实体聚合：实体/设定事实/关系/候选与实体检索。
class EntitiesRepository extends _RepositoryBase {
  EntitiesRepository(super.db);

  Future<List<Entity>> entitiesOf(int projectId) => db.entitiesOf(projectId);

  Future<Entity?> getEntity(int id) => db.getEntity(id);

  Future<int> createEntity({
    required int projectId,
    required String name,
    String kind = 'character',
    List<String> aliases = const [],
    String summary = '',
    int importance = 3,
    String status = 'alive',
    int? deathChapter,
  }) =>
      db.createEntity(
          projectId: projectId,
          name: name,
          kind: kind,
          aliases: aliases,
          summary: summary,
          importance: importance,
          status: status,
          deathChapter: deathChapter);

  Future<void> updateEntity(Entity row) => db.updateEntity(row);

  Future<void> deleteEntity(int id) => db.deleteEntity(id);

  Future<int> upsertFact({
    int? id,
    required int projectId,
    required int entityId,
    required String factKey,
    String valueText = '',
    double? numericValue,
    int sinceChapter = 1,
    String note = '',
  }) =>
      db.upsertFact(
          id: id,
          projectId: projectId,
          entityId: entityId,
          factKey: factKey,
          valueText: valueText,
          numericValue: numericValue,
          sinceChapter: sinceChapter,
          note: note);

  Future<void> deleteFact(int id) => db.deleteFact(id);

  Future<List<Relation>> relationsOf(int projectId) =>
      db.relationsOf(projectId);

  Future<int> upsertRelation({
    int? id,
    required int projectId,
    required int fromId,
    required int toId,
    String kind = 'other',
    int strength = 3,
    String note = '',
    int validFrom = 1,
    int? validTo,
  }) =>
      db.upsertRelation(
          id: id,
          projectId: projectId,
          fromId: fromId,
          toId: toId,
          kind: kind,
          strength: strength,
          note: note,
          validFrom: validFrom,
          validTo: validTo);

  Future<void> deleteRelation(int id) => db.deleteRelation(id);

  Future<List<Entity>> searchEntities(int projectId, String query) =>
      db.searchEntities(projectId, query);

  Future<void> replaceCandidates({
    required int projectId,
    required int chapterId,
    required List<ExtractionCandidateDraft> drafts,
  }) =>
      db.replaceCandidates(
          projectId: projectId, chapterId: chapterId, drafts: drafts);

  Future<void> setCandidateStatus(int id, String status) =>
      db.setCandidateStatus(id, status);

}
