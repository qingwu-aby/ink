import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 项目聚合：项目增删改、回收站与彻底清理。
class ProjectsRepository extends _RepositoryBase {
  ProjectsRepository(super.db);

  Future<List<Project>> allProjects() => db.allProjects();

  Stream<List<Project>> watchProjects() => db.watchProjects();

  Future<int> createProject({
    required String title,
    String genre = '',
    String synopsis = '',
    int wordGoal = 0,
  }) =>
      db.createProject(
          title: title, genre: genre, synopsis: synopsis, wordGoal: wordGoal);

  Future<void> deleteProject(int id) => db.deleteProject(id);

  Future<void> restoreProject(int id) => db.restoreProject(id);

  Future<void> purgeProject(int id, {String deviceId = ''}) =>
      db.purgeProject(id, deviceId: deviceId);

}
