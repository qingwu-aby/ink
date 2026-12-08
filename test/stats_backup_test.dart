import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/backup/backup_service.dart';
import 'package:kedao/features/stats/stats_screen.dart';

/// 带正确 sqlite 文件头的假库，导入校验只认这 16 个字节。
Uint8List _sqliteBytes([int seed = 7]) => Uint8List.fromList(<int>[
      ...utf8.encode('SQLite format 3\u0000'),
      0x10,
      0x00,
      0x01,
      0x01,
      seed,
    ]);

/// 按 [BackupService.exportBundle] 的格式造一个备份包。
File _writeBundle(Directory dir, {bool valid = true, int seed = 7}) {
  final sqlite = _sqliteBytes(seed);
  final manifest = valid
      ? BackupService.buildManifest(
          now: DateTime.utc(2026, 8, 12, 1, 2, 3),
          appVersion: BackupService.appVersion,
          schemaVersion: 7,
          dbBytes: sqlite.length,
          tableCounts: const {'projects': 1, 'chapters': 2},
        )
      : <String, dynamic>{'magic': 'not-kedao'};
  final archive = Archive()
    ..add(ArchiveFile.bytes(BackupService.dbFileName, sqlite))
    ..add(ArchiveFile.string(
        BackupService.manifestFileName, jsonEncode(manifest)));
  final file = File('${dir.path}${Platform.pathSeparator}kedao.zip')
    ..writeAsBytesSync(ZipEncoder().encodeBytes(archive));
  return file;
}

Future<Directory> _tempDir() async {
  final dir = await Directory.systemTemp.createTemp('kedao_stats_backup_');
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  return dir;
}

void main() {
  group('streak 连续码字天数', () {
    final today = DateTime(2026, 8, 12); // 周三

    test('从今天往前数，words>0 的连续日', () {
      final words = {
        dayKeyOf(today): 120,
        dayKeyOf(DateTime(2026, 8, 11)): 300,
        dayKeyOf(DateTime(2026, 8, 10)): 10,
        dayKeyOf(DateTime(2026, 8, 9)): 0, // 断
        dayKeyOf(DateTime(2026, 8, 8)): 999,
      };
      expect(computeStreak(words, today: today), 3);
    });

    test('今天还没写，但从昨天往前连续，不算断', () {
      final words = {
        dayKeyOf(DateTime(2026, 8, 11)): 50,
        dayKeyOf(DateTime(2026, 8, 10)): 50,
        dayKeyOf(DateTime(2026, 8, 9)): 50,
        dayKeyOf(DateTime(2026, 8, 8)): 50,
      };
      expect(computeStreak(words, today: today), 4);
    });

    test('昨天今天都没写就是 0，隔天有记录也不连', () {
      final words = {
        dayKeyOf(DateTime(2026, 8, 9)): 50,
        dayKeyOf(DateTime(2026, 8, 8)): 50,
      };
      expect(computeStreak(words, today: today), 0);
    });

    test('只有今天是 1', () {
      expect(computeStreak({dayKeyOf(today): 1}, today: today), 1);
    });

    test('空记录是 0', () {
      expect(computeStreak(const {}, today: today), 0);
    });
  });

  group('近 30 天补零', () {
    final today = DateTime(2026, 8, 12, 21, 30);

    test('固定 30 条，升序，缺的日子补 0，最后一条是今天', () {
      final days = recentDays(
        {dayKeyOf(today): 88, dayKeyOf(DateTime(2026, 8, 3)): 12},
        today: today,
        days: 30,
      );
      expect(days.length, 30);
      expect(days.last.day, '2026-08-12');
      expect(days.last.words, 88);
      expect(days.first.day, '2026-07-14');
      expect(days.first.words, 0);
      expect(days[20].day, '2026-08-03'); // 8/12 往前 9 天
      expect(days[20].words, 12);
      expect(days.where((day) => day.words == 0).length, 28);
      // 降序检查：每天都比前一天晚一天
      for (var index = 1; index < days.length; index++) {
        expect(days[index].day.compareTo(days[index - 1].day), greaterThan(0));
      }
    });

    test('负净增（删改）也保留原值', () {
      final days = recentDays(
        {dayKeyOf(today): -30},
        today: today,
        days: 7,
      );
      expect(days.last.words, -30);
      expect(days.length, 7);
    });
  });

  group('周 / 月汇总', () {
    final today = DateTime(2026, 8, 12); // 周三，本周一 8/10
    final words = {
      dayKeyOf(DateTime(2026, 8, 10)): 100, // 本周一
      dayKeyOf(DateTime(2026, 8, 12)): 25, // 今天
      dayKeyOf(DateTime(2026, 8, 17)): 999, // 下周，不该被算进来
      dayKeyOf(DateTime(2026, 8, 3)): 40, // 上周
      dayKeyOf(DateTime(2026, 7, 20)): 300, // 上个月
      dayKeyOf(DateTime(2026, 7, 1)): 200,
    };

    test('最近 4 周：本周只统计到今天，未来的日子不算', () {
      final weeks = weeklyTotals(words, today: today, weeks: 4);
      expect(weeks.length, 4);
      expect(weeks.last.words, 125); // 100 + 25
      expect(weeks[2].words, 40);
      expect(weeks.last.label, '8月10日 – 8月16日');
      expect(weeks[2].label, '8月3日 – 8月9日');
    });

    test('最近 3 个月：本月只统计到今天', () {
      final months = monthlyTotals(words, today: today, months: 3);
      expect(months.length, 3);
      expect(months.last.label, '2026年8月');
      expect(months.last.words, 165); // 100 + 25 + 8/3 的 40，8/17 未来不算
      expect(months[1].label, '2026年7月');
      expect(months[1].words, 500);
      expect(months.first.words, 0);
    });
  });

  group('热力图格子', () {
    final today = DateTime(2026, 8, 12); // 周三

    test('7 行 × 12 列 = 84 格，周一在行首', () {
      final cells = buildHeatmapCells(today: today, weeks: 12);
      expect(cells.length, 84);
      final monday =
          cells.firstWhere((cell) => cell.row == 0 && cell.col == 0).day;
      expect(monday, isNotNull);
      expect(monday!.weekday, DateTime.monday);
      // 每周一都比上一列晚 7 天
      for (var col = 1; col < 12; col++) {
        final day =
            cells.firstWhere((cell) => cell.row == 0 && cell.col == col).day;
        expect(day, monday.add(Duration(days: col * 7)));
      }
    });

    test('最后一列是本周，今天之后的格子为 null', () {
      final cells = buildHeatmapCells(today: today, weeks: 12);
      final thisWeek = cells.where((cell) => cell.col == 11).toList();
      expect(thisWeek.length, 7);
      expect(thisWeek.first.day, DateTime(2026, 8, 10)); // 本周一
      expect(thisWeek[2].day, today); // 周三
      expect(thisWeek[3].day, isNull); // 周四往后都还没到
      expect(thisWeek.last.day, isNull);
      expect(cells.where((cell) => cell.day == null).length, 4);
    });
  });

  group('热力图色阶', () {
    test('按相对最大值分四档', () {
      expect(heatLevel(0, 100), 0);
      expect(heatLevel(10, 100), 1);
      expect(heatLevel(25, 100), 1);
      expect(heatLevel(26, 100), 2);
      expect(heatLevel(50, 100), 2);
      expect(heatLevel(75, 100), 3);
      expect(heatLevel(76, 100), 4);
      expect(heatLevel(100, 100), 4);
    });

    test('没有最大值时有字就算第一档', () {
      expect(heatLevel(5, 0), 1);
      expect(heatLevel(0, 0), 0);
    });
  });

  group('备份 manifest', () {
    test('构造的 manifest 可以序列化、校验、反序列化', () {
      final manifest = BackupService.buildManifest(
        now: DateTime.utc(2026, 8, 12, 1, 2, 3),
        appVersion: '1.0.0',
        schemaVersion: 7,
        dbBytes: 4096,
        tableCounts: const {'projects': 2, 'chapters': 30},
      );
      final text = jsonEncode(manifest);
      final decoded = BackupService.parseManifest(text);
      expect(decoded, isNotNull);
      expect(BackupService.isValidManifest(decoded), isTrue);
      expect(decoded!['magic'], BackupService.magic);
      expect(decoded['formatVersion'], BackupService.formatVersion);
      expect(decoded['appVersion'], '1.0.0');
      expect(decoded['schemaVersion'], 7);
      expect(decoded['dbFile'], BackupService.dbFileName);
      expect(decoded['dbBytes'], 4096);
      expect(decoded['tableCounts'], {'projects': 2, 'chapters': 30});
      expect(decoded['exportedAt'],
          DateTime.utc(2026, 8, 12, 1, 2, 3).toIso8601String());
    });

    test('坏 JSON 解析成 null，不会抛', () {
      expect(BackupService.parseManifest('{not json'), isNull);
      expect(BackupService.parseManifest('[]'), isNull);
    });

    test('magic 或 dbFile 不对就无效', () {
      expect(BackupService.isValidManifest(null), isFalse);
      expect(BackupService.isValidManifest(const {}), isFalse);
      expect(
        BackupService.isValidManifest(
            const {'magic': 'x', 'dbFile': 'mopu.sqlite'}),
        isFalse,
      );
      expect(
        BackupService.isValidManifest(
            const {'magic': 'kedao.backup', 'dbFile': 'other.sqlite'}),
        isFalse,
      );
    });

    test('文件名与时间戳是纯函数', () {
      final at = DateTime(2026, 8, 12, 9, 5, 3);
      expect(BackupService.timestampSuffix(at), '20260812-090503');
      expect(
          BackupService.backupFileName(at), 'kedao-backup-20260812-090503.zip');
      expect(BackupService.backupFileName(), endsWith('.zip'));
    });

    test('表计数：空库的表都在，值是 0', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final counts = await BackupService.tableCounts(db);
      expect(counts.keys, containsAll(BackupService.countedTables));
      expect(counts.values.every((count) => count == 0), isTrue);
    });
  });

  group('待导入标记', () {
    test('没有标记时读回 null', () async {
      final dir = await _tempDir();
      expect(await BackupService.pendingImport(dir), isNull);
      expect(await BackupService.pendingImportFile(dir).exists(), isFalse);
    });

    test('合法的包才能登记，登记后能读回路径', () async {
      final dir = await _tempDir();
      final bundle = _writeBundle(dir, seed: 9);

      final scheduled =
          await BackupService.scheduleImportForNextLaunch(bundle.path, dir);
      expect(scheduled, isTrue);

      final marker = BackupService.pendingImportFile(dir);
      expect(await marker.exists(), isTrue);
      final pending = await BackupService.pendingImport(dir);
      expect(pending, isNotNull);
      expect(pending!['zipPath'], bundle.path);
      expect(pending['magic'], BackupService.magic);
    });

    test('不是备份的 zip / 不存在的文件不登记，也不留标记', () async {
      final dir = await _tempDir();
      final bogus = File('${dir.path}/bogus.txt')..writeAsStringSync('hello');
      expect(await BackupService.scheduleImportForNextLaunch(bogus.path, dir),
          isFalse);
      expect(await BackupService.pendingImportFile(dir).exists(), isFalse);

      final wrongManifest = _writeBundle(dir, valid: false);
      expect(
          await BackupService.scheduleImportForNextLaunch(
              wrongManifest.path, dir),
          isFalse);
      expect(await BackupService.pendingImportFile(dir).exists(), isFalse);

      expect(
        await BackupService.scheduleImportForNextLaunch(
            '${dir.path}/missing.zip', dir),
        isFalse,
      );
    });
  });

  group('导入', () {
    test('importBundle 覆盖目标库并留下 .bak', () async {
      final dir = await _tempDir();
      final bundle = _writeBundle(dir, seed: 42);
      final target = File('${dir.path}/mopu.sqlite')
        ..writeAsBytesSync(Uint8List.fromList(utf8.encode('old database')));

      final applied = await BackupService.importBundle(
        zipPath: bundle.path,
        targetDbPath: target,
      );
      expect(applied, isTrue);
      expect(await target.readAsBytes(), _sqliteBytes(42));

      final backups = dir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.contains('.bak-'))
          .toList();
      expect(backups.length, 1);
      expect(await backups.single.readAsString(), 'old database');
    });

    test('manifest 不对不动现有数据', () async {
      final dir = await _tempDir();
      final bundle = _writeBundle(dir, valid: false);
      final target = File('${dir.path}/mopu.sqlite')
        ..writeAsBytesSync(Uint8List.fromList(utf8.encode('keep me')));

      expect(
        await BackupService.importBundle(
            zipPath: bundle.path, targetDbPath: target),
        isFalse,
      );
      expect(await target.readAsString(), 'keep me');
    });

    test('启动期：有标记就替换库并清掉标记', () async {
      final dir = await _tempDir();
      final bundle = _writeBundle(dir, seed: 3);
      expect(await BackupService.scheduleImportForNextLaunch(bundle.path, dir),
          isTrue);

      final dbFile = File('${dir.path}/mopu.sqlite')
        ..writeAsBytesSync(Uint8List.fromList(utf8.encode('current')));
      final applied = await BackupService.applyPendingImportOnStartup(
        supportDir: dir,
        dbFile: dbFile,
      );
      expect(applied, isTrue);
      expect(await dbFile.readAsBytes(), _sqliteBytes(3));
      expect(await BackupService.pendingImportFile(dir).exists(), isFalse);
      expect(await BackupService.pendingImport(dir), isNull);
    });

    test('启动期：没有标记就是空操作', () async {
      final dir = await _tempDir();
      final dbFile = File('${dir.path}/mopu.sqlite')
        ..writeAsBytesSync(Uint8List.fromList(utf8.encode('current')));
      expect(
        await BackupService.applyPendingImportOnStartup(
            supportDir: dir, dbFile: dbFile),
        isFalse,
      );
      expect(await dbFile.readAsString(), 'current');
    });
  });
}
