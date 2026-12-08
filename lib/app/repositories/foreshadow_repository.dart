import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 伏笔聚合。
class ForeshadowRepository extends _RepositoryBase {
  ForeshadowRepository(super.db);

  Future<List<Foreshadow>> foreshadowsOf(int projectId) =>
      db.foreshadowsOf(projectId);

  Future<int> createForeshadow({
    required int projectId,
    required String hook,
    int plantedChapter = 1,
    int? resolvedChapter,
    String note = '',
  }) =>
      db.createForeshadow(
          projectId: projectId,
          hook: hook,
          plantedChapter: plantedChapter,
          resolvedChapter: resolvedChapter,
          note: note);

  Future<void> updateForeshadow(Foreshadow row) => db.updateForeshadow(row);

  Future<void> deleteForeshadow(int id) => db.deleteForeshadow(id);

  Future<void> setForeshadowStatus(int id, String status) =>
      db.setForeshadowStatus(id, status);

  Future<void> resolveForeshadow(int id, int chapter) =>
      db.resolveForeshadow(id, chapter);

}
