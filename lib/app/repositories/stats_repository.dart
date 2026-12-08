import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 统计聚合：每日目标等。
class StatsRepository extends _RepositoryBase {
  StatsRepository(super.db);

  Future<void> setDailyGoal(int projectId, int goal) =>
      db.setDailyGoal(projectId, goal);

}
