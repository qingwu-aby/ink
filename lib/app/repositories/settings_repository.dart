import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 应用设置聚合：键值设置的读写。
class SettingsRepository extends _RepositoryBase {
  SettingsRepository(super.db);

  Future<String?> getSetting(String key) => db.getSetting(key);

  Future<void> setSetting(String key, String value) =>
      db.setSetting(key, value);

  Future<void> removeSetting(String key) => db.removeSetting(key);

}
