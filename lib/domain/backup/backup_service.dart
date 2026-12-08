import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../../data/db/app_database.dart';
import '../../data/db/database_location.dart';

/// 备份相关操作失败时抛这个，界面可以直接拿 [message] 展示。
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 本地整库备份：把 sqlite 文件 + manifest 打成一个 zip，导入时反着来。
///
/// 数据库由 `driftDatabase(name: 'mopu')` 建在应用文档目录下
/// （`getApplicationDocumentsDirectory()/mopu.sqlite`）；拿不到时用
/// `PRAGMA database_list` 兜底，避免换平台后路径写死。
///
/// 导入不能直接覆盖正在被打开的文件，所以分成两步：
/// [scheduleImportForNextLaunch] 只写一个标记，真正替换在下次启动、
/// 数据库还没打开之前由 [applyPendingImportOnStartup] 完成。
class BackupService {
  const BackupService._();

  /// 写进 manifest 与界面提示里的版本号。
  ///
  /// 手抄自 pubspec 的 `version: 1.1.0+1`，避免为了一个字符串引入
  /// package_info 这种带平台通道的依赖（备份逻辑要能在单测里裸跑）。
  static const String appVersion = '1.1.0';

  /// manifest 里的固定标记，用来拒绝不是可道导出的 zip。
  static const String magic = 'kedao.backup';

  /// manifest 结构版本，字段变了就加一。
  static const int formatVersion = 1;

  static const String dbFileName = DatabaseLocation.fileName;
  static const String manifestFileName = 'manifest.json';
  static const String pendingImportFileName = 'pending_import.json';

  /// 打进 manifest 的表计数，用于导入后核对与用户确认。
  static const List<String> countedTables = <String>[
    'projects',
    'chapters',
    'paragraphs',
    'entities',
    'relations',
    'daily_words',
  ];

  // ───────────────────────────── 路径 ─────────────────────────────

  /// 数据库所在目录（和 [DatabaseLocation] 同一处，备份/导入才不会拿错库）。
  static Future<Directory> defaultSupportDirectory() =>
      DatabaseLocation.directory();

  /// 当前数据库文件的绝对路径；内存库或查不到时返回 null。
  static Future<String?> databaseFilePath(AppDatabase db) async {
    try {
      final rows = await db.customSelect('PRAGMA database_list').get();
      for (final row in rows) {
        final name = row.data['name'];
        final file = row.data['file'];
        if (name == 'main' && file is String && file.isNotEmpty) {
          return file;
        }
      }
    } catch (_) {
      // 有的连接实现不接受 PRAGMA 查询，继续走目录兜底
    }
    try {
      final dir = await defaultSupportDirectory();
      return p.join(dir.path, dbFileName);
    } catch (_) {
      return null;
    }
  }

  static File pendingImportFile(Directory supportDir) =>
      File(p.join(supportDir.path, pendingImportFileName));

  /// 备份文件名：`kedao-backup-20260304-091500.zip` 这种，纯函数可测。
  static String backupFileName([DateTime? at]) =>
      'kedao-backup-${timestampSuffix(at ?? DateTime.now())}.zip';

  /// 时间戳后缀 `yyyyMMdd-HHmmss`，用于文件名与 `.bak` 后缀。
  static String timestampSuffix(DateTime at) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${at.year.toString().padLeft(4, '0')}${two(at.month)}${two(at.day)}'
        '-${two(at.hour)}${two(at.minute)}${two(at.second)}';
  }

  // ───────────────────────────── manifest ─────────────────────────────

  /// manifest 的纯构造函数，方便单测直接比对字段。
  static Map<String, dynamic> buildManifest({
    required DateTime now,
    required String appVersion,
    required int schemaVersion,
    required int dbBytes,
    required Map<String, int> tableCounts,
  }) {
    return <String, dynamic>{
      'magic': magic,
      'formatVersion': formatVersion,
      'app': 'kedao',
      'appVersion': appVersion,
      'schemaVersion': schemaVersion,
      'exportedAt': now.toIso8601String(),
      'dbFile': dbFileName,
      'dbBytes': dbBytes,
      'tableCounts': tableCounts,
    };
  }

  /// 是不是一份可道导出的备份。字段缺失、magic 不对都算无效。
  static bool isValidManifest(Map<String, dynamic>? manifest) {
    if (manifest == null) return false;
    return manifest['magic'] == magic && manifest['dbFile'] == dbFileName;
  }

  /// 解析 manifest JSON 文本；坏 JSON 返回 null，不抛。
  static Map<String, dynamic>? parseManifest(String text) {
    try {
      final decoded = jsonDecode(text);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// 表计数：某张表不存在时跳过，不让整个 manifest 失败。
  static Future<Map<String, int>> tableCounts(AppDatabase db) async {
    final counts = <String, int>{};
    for (final table in countedTables) {
      try {
        final row = await db
            .customSelect('SELECT COUNT(*) AS c FROM $table')
            .getSingle();
        counts[table] = row.data['c'] as int? ?? 0;
      } catch (_) {
        // 旧库可能还没有这张表，忽略
      }
    }
    return counts;
  }

  // ───────────────────────────── 导出 ─────────────────────────────

  /// 把整库打成 zip 写到 [destPath]，返回写好的文件。
  ///
  /// 拷文件之前先 `PRAGMA wal_checkpoint(FULL)`，把 WAL 里未落盘的事务刷进
  /// 主库，否则备份会缺最近几次写入。
  static Future<File> exportBundle({
    required AppDatabase db,
    required String destPath,
  }) async {
    // 先 VACUUM INTO 一份一致快照再打包：直接拷活库文件时，自动同步或
    // 自动保存可能正写到一半，拷出来的可能是撕裂的快照（恢复后丢章节）。
    // 旧 sqlite 没有 VACUUM INTO 时退回 checkpoint + 拷文件。
    Uint8List dbBytes;
    final snapshot = File('$destPath.snapshot-${timestampSuffix(DateTime.now())}');
    var snapshotReady = false;
    try {
      await snapshot.parent.create(recursive: true);
      if (await snapshot.exists()) await snapshot.delete();
      await db.customStatement('VACUUM INTO ?', [snapshot.path]);
      dbBytes = await snapshot.readAsBytes();
      snapshotReady = true;
    } catch (_) {
      try {
        await db.customStatement('PRAGMA wal_checkpoint(FULL)');
      } catch (_) {
        // 非 WAL 模式或连接不支持时无妨，文件本身仍是完整的
      }
      final dbPath = await databaseFilePath(db);
      if (dbPath == null || dbPath.isEmpty) {
        throw const BackupException('找不到数据库文件位置，无法备份');
      }
      final dbFile = File(dbPath);
      if (!await dbFile.exists()) {
        throw BackupException('数据库文件不存在：$dbPath');
      }
      dbBytes = await dbFile.readAsBytes();
    } finally {
      if (snapshotReady) {
        try {
          await snapshot.delete();
        } catch (_) {
          // 临时快照删不掉不影响导出结果
        }
      } else if (await snapshot.exists()) {
        try {
          await snapshot.delete();
        } catch (_) {
          // 同上
        }
      }
    }

    final manifest = buildManifest(
      now: DateTime.now(),
      appVersion: appVersion,
      schemaVersion: db.schemaVersion,
      dbBytes: dbBytes.length,
      tableCounts: await tableCounts(db),
    );

    final archive = Archive()
      ..add(ArchiveFile.bytes(dbFileName, dbBytes))
      ..add(ArchiveFile.string(
        manifestFileName,
        const JsonEncoder.withIndent('  ').convert(manifest),
      ));

    final zipped = ZipEncoder().encodeBytes(archive);
    final target = File(destPath);
    await target.parent.create(recursive: true);
    // 先写临时文件再改名：中途失败时旧备份仍然完好，不会出现半个 zip。
    final staged = File('${target.path}.part');
    await staged.writeAsBytes(zipped, flush: true);
    try {
      await staged.rename(target.path);
    } on FileSystemException {
      await target.writeAsBytes(zipped, flush: true);
      if (await staged.exists()) await staged.delete();
    }
    return target;
  }

  // ───────────────────────────── 导入 ─────────────────────────────

  /// 解压 → 校验 manifest → 把当前库备份成 `.bak-<时间戳>` → 覆盖成包里的库。
  ///
  /// 只应在数据库没被打开时调用（启动期或测试里）。返回 false 表示这个包
  /// 不是有效备份（manifest 不对 / 没有 sqlite 条目），不会动现有数据。
  static Future<bool> importBundle({
    required String zipPath,
    required File targetDbPath,
  }) async {
    final zipFile = File(zipPath);
    if (!await zipFile.exists()) {
      throw BackupException('备份文件不存在：$zipPath');
    }

    final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
    final manifestEntry = archive.find(manifestFileName);
    if (manifestEntry == null) return false;

    final manifestText = utf8.decode(manifestEntry.readBytes() ?? Uint8List(0),
        allowMalformed: true);
    final manifest = parseManifest(manifestText);
    if (!isValidManifest(manifest)) return false;

    final dbEntry = archive.find(dbFileName);
    if (dbEntry == null) return false;
    final sqliteBytes = dbEntry.readBytes();
    if (sqliteBytes == null || !_looksLikeSqlite(sqliteBytes)) return false;

    // 覆盖之前留一份当前库，导入错了还能捞回来
    if (await targetDbPath.exists()) {
      await targetDbPath
          .copy('${targetDbPath.path}.bak-${timestampSuffix(DateTime.now())}');
    }
    await targetDbPath.parent.create(recursive: true);
    // 先落临时文件再改名：写一半崩溃时现有库保持原样，不会变成半截 sqlite。
    final staged = File('${targetDbPath.path}.import-${timestampSuffix(DateTime.now())}.tmp');
    await staged.writeAsBytes(sqliteBytes, flush: true);
    try {
      await staged.rename(targetDbPath.path);
    } on FileSystemException {
      await targetDbPath.writeAsBytes(sqliteBytes, flush: true);
      if (await staged.exists()) await staged.delete();
    }

    // 旧的 WAL/SHM 属于被替换掉的那个库，不清掉会污染新库
    for (final suffix in const <String>['-wal', '-shm']) {
      final sidecar = File('${targetDbPath.path}$suffix');
      if (await sidecar.exists()) {
        try {
          await sidecar.delete();
        } catch (_) {
          // 删不掉也不致命，下次启动 sqlite 会自己校验
        }
      }
    }
    return true;
  }

  /// 登记「下次启动时导入」。此时不碰数据库，只写一个标记文件。
  ///
  /// 先快速校验压缩包里确实有 manifest 与 sqlite 条目，不合格直接返回 false
  /// 且不写标记，免得用户重启之后才发现导不进去。返回 true 表示已登记。
  static Future<bool> scheduleImportForNextLaunch(
      String zipPath, Directory supportDir) async {
    if (!await _isValidBundle(zipPath)) return false;
    final marker = pendingImportFile(supportDir);
    await marker.parent.create(recursive: true);
    final payload = <String, dynamic>{
      'magic': magic,
      'zipPath': zipPath,
      'requestedAt': DateTime.now().toIso8601String(),
    };
    await marker.writeAsString(
        const JsonEncoder.withIndent('  ').convert(payload),
        flush: true);
    return true;
  }

  /// 不解压到磁盘，只判断 zip 里有没有合格的 manifest 与 sqlite 数据。
  static Future<bool> _isValidBundle(String zipPath) async {
    final file = File(zipPath);
    if (!await file.exists()) return false;
    try {
      final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
      final manifestEntry = archive.find(manifestFileName);
      final dbEntry = archive.find(dbFileName);
      if (manifestEntry == null || dbEntry == null) return false;
      final manifest = parseManifest(
        utf8.decode(manifestEntry.readBytes() ?? Uint8List(0),
            allowMalformed: true),
      );
      if (!isValidManifest(manifest)) return false;
      final bytes = dbEntry.readBytes();
      return bytes != null && _looksLikeSqlite(bytes);
    } catch (_) {
      return false;
    }
  }

  /// 读回待导入标记；没有或内容坏了返回 null。
  static Future<Map<String, dynamic>?> pendingImport(
      Directory supportDir) async {
    final marker = pendingImportFile(supportDir);
    if (!await marker.exists()) return null;
    try {
      return parseManifest(await marker.readAsString());
    } catch (_) {
      return null;
    }
  }

  /// 启动期调用：有标记就在数据库打开之前把库换掉。
  ///
  /// 调用方负责传 `dbFile`（同 [databaseFilePath] 的返回值）。成功时删掉
  /// 标记；失败时保留标记，下次启动再试，用户也可以在备份页重新选包覆盖。
  static Future<bool> applyPendingImportOnStartup({
    required Directory supportDir,
    required File dbFile,
  }) async {
    final info = await pendingImport(supportDir);
    final zipPath = info?['zipPath'];
    if (info == null || zipPath is! String || zipPath.isEmpty) return false;

    final applied = await importBundle(zipPath: zipPath, targetDbPath: dbFile);
    if (applied) {
      try {
        await pendingImportFile(supportDir).delete();
      } catch (_) {
        // 标记删不掉最多下次再导一遍，importBundle 会重新留 .bak
      }
    }
    return applied;
  }

  static bool _looksLikeSqlite(Uint8List bytes) {
    const header = 'SQLite format 3\u0000';
    if (bytes.length < header.length) return false;
    for (var i = 0; i < header.length; i++) {
      if (bytes[i] != header.codeUnitAt(i)) return false;
    }
    return true;
  }
}
