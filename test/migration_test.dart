import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:kedao/data/db/app_database.dart';

/// 回归测试：从 v1 的老库一路升级到当前版本。
///
/// SQLite 不允许 `ALTER TABLE ADD COLUMN ... UNIQUE`，第一次写迁移就是这么挂的；
/// v7 又在既有表上加列（events / foreshadows / projects），所以这里必须造一个
/// **结构完整**的旧库——只建 projects 的话，升级脚本里的 ALTER TABLE events 会直接报
/// 「no such table」，测出来的失败和真实用户遇到的完全不是一回事。
void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('mopu_migration_');
    dbFile = File('${tempDir.path}/mopu.sqlite');
  });

  tearDown(() async {
    if (!tempDir.existsSync()) return;
    try {
      await tempDir.delete(recursive: true);
    } on FileSystemException {
      // Windows 上 sqlite 句柄偶尔还没完全释放，临时目录留给系统清理即可
    }
  });

  /// v1 时期的表结构：没有 sync_id / deleted_at / daily_goal，
  /// 也没有 scenes、章节历史、审校结果、情节线、数值事实这些新表。
  void buildV1Schema(Database raw) {
    raw.execute('''
      CREATE TABLE projects (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        genre TEXT NOT NULL DEFAULT '',
        synopsis TEXT NOT NULL DEFAULT '',
        word_goal INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL DEFAULT (unixepoch()),
        updated_at INTEGER NOT NULL DEFAULT (unixepoch())
      )
    ''');
    raw.execute('''
      CREATE TABLE chapters (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        "index" INTEGER NOT NULL,
        title TEXT NOT NULL DEFAULT '',
        body TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'draft',
        word_count INTEGER NOT NULL DEFAULT 0,
        note TEXT NOT NULL DEFAULT '',
        updated_at INTEGER NOT NULL DEFAULT (unixepoch())
      )
    ''');
    raw.execute('''
      CREATE TABLE entities (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        kind TEXT NOT NULL DEFAULT 'character',
        name TEXT NOT NULL,
        aliases TEXT NOT NULL DEFAULT '[]',
        summary TEXT NOT NULL DEFAULT '',
        importance INTEGER NOT NULL DEFAULT 3,
        status TEXT NOT NULL DEFAULT 'alive',
        death_chapter INTEGER,
        tags TEXT NOT NULL DEFAULT '[]',
        created_at INTEGER NOT NULL DEFAULT (unixepoch()),
        updated_at INTEGER NOT NULL DEFAULT (unixepoch())
      )
    ''');
    raw.execute('''
      CREATE TABLE relations (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        from_id INTEGER NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
        to_id INTEGER NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
        kind TEXT NOT NULL DEFAULT 'other',
        strength INTEGER NOT NULL DEFAULT 3,
        note TEXT NOT NULL DEFAULT '',
        valid_from INTEGER NOT NULL DEFAULT 1,
        valid_to INTEGER,
        updated_at INTEGER NOT NULL DEFAULT (unixepoch())
      )
    ''');
    raw.execute('''
      CREATE TABLE mentions (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
        entity_id INTEGER NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
        start INTEGER NOT NULL,
        "end" INTEGER NOT NULL,
        surface TEXT NOT NULL DEFAULT ''
      )
    ''');
    raw.execute('''
      CREATE TABLE foreshadows (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        hook TEXT NOT NULL,
        planted_chapter INTEGER NOT NULL DEFAULT 1,
        resolved_chapter INTEGER,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');
    raw.execute('''
      CREATE TABLE events (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        chapter_id INTEGER,
        title TEXT NOT NULL,
        detail TEXT NOT NULL DEFAULT '',
        participants TEXT NOT NULL DEFAULT '[]',
        "order" INTEGER NOT NULL DEFAULT 0
      )
    ''');
    raw.execute('''
      CREATE TABLE settings (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  test('v1 老库升级后保留数据、补上 syncId，并建出所有新表', () async {
    final raw = sqlite3.open(dbFile.path);
    buildV1Schema(raw);
    raw.execute(
      'INSERT INTO projects (title, genre, synopsis, word_goal, created_at, updated_at) '
      "VALUES ('旧书', '武侠', '', 10000, 0, 0)",
    );
    raw.execute(
      'INSERT INTO chapters (project_id, "index", title, body, status, word_count, note) '
      "VALUES (1, 1, '第一章', '雨下了三日。', 'draft', 6, '')",
    );
    raw.execute(
      'INSERT INTO entities (project_id, kind, name, summary, importance) '
      "VALUES (1, 'character', '沈砚之', '主角', 5)",
    );
    raw.execute('PRAGMA user_version = 1');
    raw.dispose();

    final db = AppDatabase.forTesting(NativeDatabase(dbFile));
    final projects = await db.allProjects();

    expect(projects.length, 1);
    expect(projects.first.title, '旧书');
    expect(projects.first.syncId, isNotNull);
    expect(projects.first.syncId, isNotEmpty);

    // 旧数据还在
    expect((await db.chaptersOf(projects.first.id)).length, 1);
    expect((await db.entitiesOf(projects.first.id)).single.name, '沈砚之');

    // 再写一次，确认唯一索引没有挡住正常插入
    final second = await db.createProject(title: '新书');
    expect(second, greaterThan(0));
    expect((await db.allProjects()).length, 2);

    final indexes = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='index' AND name='idx_projects_sync_id'")
        .get();
    expect(indexes.length, 1);

    // v7 新建的表必须真的存在（存在性检查比「能跑」更能防回归）
    final tables = {
      for (final row in await db
          .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
          .get())
        row.read<String>('name'),
    };
    for (final name in [
      'scenes',
      'chapter_versions',
      'review_issues',
      'extraction_candidates',
      'daily_words',
      'plotlines',
      'plotline_beats',
      'entity_facts',
      'paragraphs',
      'sync_marks',
      'project_tombstones',
      'chapter_outlines',
      'volumes',
      'book_plans',
    ]) {
      expect(tables, contains(name), reason: '升级后缺少表 $name');
    }

    // 旧表补上的新列也能正常写读：事件时间线、伏笔状态、日目标
    final eventId = await db.createEvent(
      projectId: projects.first.id,
      title: '升级后新建的事件',
      whenText: '某年某月',
      kind: 'backstory',
    );
    expect(eventId, greaterThan(0));
    final foreshadowId = await db.createForeshadow(
      projectId: projects.first.id,
      hook: '升级后新建的伏笔',
    );
    await db.setForeshadowStatus(foreshadowId, 'abandoned');
    final foreshadows = await db.foreshadowsOf(projects.first.id);
    expect(foreshadows.single.status, 'abandoned');
    await db.setDailyGoal(projects.first.id, 1500);

    // v9 在既有 chapters 上加了 volume_id：老章默认「未分卷」，升级后能直接归档
    final volumeId = await db.createVolume(
      projectId: projects.first.id,
      title: '卷一',
    );
    final chapterId = (await db.chaptersOf(projects.first.id)).single.id;
    await db.assignChaptersToVolume(
      projectId: projects.first.id,
      chapterIds: [chapterId],
      volumeId: volumeId,
    );
    expect((await db.chaptersOf(projects.first.id)).single.volumeId, volumeId);
    await db.saveBookPlan(projectId: projects.first.id, logline: '升级后补的总纲');
    expect((await db.bookPlanOf(projects.first.id))!.logline, '升级后补的总纲');

    // v10 在 volumes 上加了预期章数区间与境界跃迁：老卷默认 0/空，升级后能直接写读
    final upgradedVolume = (await db.volumeOf(volumeId))!;
    expect(upgradedVolume.expectedChaptersMin, 0);
    expect(upgradedVolume.expectedChaptersMax, 0);
    expect(upgradedVolume.realmSpan, isEmpty);
    await db.updateVolume(
      upgradedVolume.copyWith(
        expectedChaptersMin: 25,
        expectedChaptersMax: 30,
        realmSpan: '蕴灵 → 铭印',
      ),
    );
    final rereadVolume = (await db.volumeOf(volumeId))!;
    expect(rereadVolume.expectedChaptersMin, 25);
    expect(rereadVolume.expectedChaptersMax, 30);
    expect(rereadVolume.realmSpan, '蕴灵 → 铭印');

    await db.close();
  });
}
