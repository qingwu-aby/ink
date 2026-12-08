import 'dart:io';

import '../../data/db/app_database.dart';
import '../../domain/backup/backup_service.dart';
import '../../domain/seed/demo_seed.dart';
import '../../domain/sync/sync_service.dart';
import '../settings/sync_settings.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 维护编排：同步、备份、示例数据、清空。
class MaintenanceRepository extends _RepositoryBase {
  MaintenanceRepository(super.db);

  SyncSettingsStore syncSettingsStore() => SyncSettingsStore(db);

  Future<SyncOutcome> runSyncWith(
    SyncSettingsStore store, {
    Map<String, ConflictResolution>? resolutions,
  }) =>
      runSync(db: db, store: store, resolutions: resolutions);

  Future<File> exportBackupToFile(String destPath) =>
      BackupService.exportBundle(db: db, destPath: destPath);

  Future<bool> scheduleBackupImport(String path) async {
    final support = await BackupService.defaultSupportDirectory();
    return BackupService.scheduleImportForNextLaunch(path, support);
  }

  Future<void> reseedDemoData() async {
    await db.removeSetting('demo.seeded');
    final projects = await db.watchProjects().first;
    final deviceId = await db.getSetting('sync.deviceId') ?? '';
    for (final project in projects) {
      if (project.title == DemoSeed.projectTitle) {
        // 重建示例 = 真的不要了，直接彻底删除
        await db.purgeProject(project.id, deviceId: deviceId);
      }
    }
    await DemoSeed.ensure(db);
  }

  Future<void> wipeAllProjects() async {
    final deviceId = await db.getSetting('sync.deviceId') ?? '';
    final projects = await db.allProjects();
    for (final project in projects) {
      await db.purgeProject(project.id, deviceId: deviceId);
    }
    await db.setSetting('demo.seeded', '1');
  }

}
