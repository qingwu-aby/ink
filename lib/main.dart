import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/db/database_location.dart';
import 'domain/backup/backup_service.dart';
import 'domain/seed/demo_seed.dart';
import 'domain/text/mention_backfill.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint('数据目录：${(await DatabaseLocation.directory()).path}');
  } catch (_) {
    // 目录问题会在开库时给出更具体的报错，这里只做提示
  }

  // 备份恢复：有「下次启动导入」标记时先换库文件，再打开数据库。
  // 必须在 AppDatabase() 之前，否则 Windows 上 sqlite 已占住文件。
  await _applyPendingImport();

  final db = AppDatabase();
  try {
    await DemoSeed.ensure(db);
  } catch (error, stack) {
    debugPrint('示例数据初始化失败：$error\n$stack');
    try {
      debugPrint('数据库位置：${await DatabaseLocation.filePath()}');
    } catch (_) {
      // 连路径都取不到就算了，别在启动期再抛一次
    }
  }

  // 老库补建段落索引（一次性，之后随保存增量维护）
  try {
    await db.backfillParagraphs();
  } catch (error) {
    debugPrint('段落索引补建失败：$error');
  }

  // 老库/同步导入后补建正文提及索引：图谱和检索要靠它才对得上
  try {
    await backfillMentions(db);
  } catch (error) {
    debugPrint('提及索引补建失败：$error');
  }

  // 回收站到期清理：超过 30 天没人管就真正删掉
  try {
    final deviceId = await db.getSetting('sync.deviceId') ?? '';
    await db.purgeExpiredTrash(deviceId: deviceId);
  } catch (error) {
    debugPrint('回收站清理失败：$error');
  }

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MopuApp(),
    ),
  );
}

/// 有「下次启动导入」标记就在开库前换掉 mopu.sqlite。///
/// 任何异常都吞掉：导入失败绝不能挡住启动，标记保留、下次启动重试。
Future<void> _applyPendingImport() async {
  try {
    final support = await BackupService.defaultSupportDirectory();
    final dbFile = File(await DatabaseLocation.filePath());
    final applied = await BackupService.applyPendingImportOnStartup(
      supportDir: support,
      dbFile: dbFile,
    );
    if (applied) {
      debugPrint('[backup] 待导入备份已生效，旧库留在 ${dbFile.path}.bak-*');
    }
  } catch (error) {
    debugPrint('[backup] 启动期导入失败：$error');
  }
}
