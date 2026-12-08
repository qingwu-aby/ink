import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/utils/ids.dart';
import '../../domain/search/paragraph_splitter.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database_location.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// 一条正文检索结果。
class ParagraphHit {
  const ParagraphHit({
    required this.paragraphId,
    required this.chapterId,
    required this.chapterIndex,
    required this.chapterTitle,
    required this.start,
    required this.end,
    required this.content,
  });

  final int paragraphId;
  final int chapterId;
  final int chapterIndex;
  final String chapterTitle;

  /// 段落在章节正文里的区间，用来跳回原文
  final int start;
  final int end;
  final String content;
}

/// 一次提及（正文里的实体出现位置）。
class MentionSpan {
  const MentionSpan({
    required this.entityId,
    required this.start,
    required this.end,
    required this.surface,
  });

  final int entityId;
  final int start;
  final int end;
  final String surface;
}

/// 书架卡片用的汇总数字。
class ProjectStats {
  const ProjectStats({
    required this.entityCount,
    required this.relationCount,
    required this.chapterCount,
    required this.wordCount,
    required this.openForeshadows,
    required this.kindCounts,
    required this.lastChapterIndex,
  });

  final int entityCount;
  final int relationCount;
  final int chapterCount;
  final int wordCount;
  final int openForeshadows;
  final Map<String, int> kindCounts;
  final int lastChapterIndex;

  static const empty = ProjectStats(
    entityCount: 0,
    relationCount: 0,
    chapterCount: 0,
    wordCount: 0,
    openForeshadows: 0,
    kindCounts: {},
    lastChapterIndex: 0,
  );
}

/// 一次 AI 审校给出的问题（还没落库前的形状）。
class AiFinding {
  const AiFinding({
    required this.title,
    this.detail = '',
    this.severity = 'warning',
    this.fingerprint = '',
  });

  final String title;
  final String detail;

  /// error / warning / hint
  final String severity;

  /// 去重指纹：同一章同一问题重复出现时更新而不是再插一条
  final String fingerprint;
}

/// AI 抽取出来、等待作者确认的实体/关系。
class ExtractionCandidateDraft {
  const ExtractionCandidateDraft({
    required this.kind,
    required this.payload,
    this.evidence = '',
  });

  /// entity / relation
  final String kind;
  final Map<String, dynamic> payload;
  final String evidence;
}

@DriftDatabase(
  tables: [
    Projects,
    Chapters,
    Entities,
    Relations,
    Mentions,
    Events,
    Foreshadows,
    Paragraphs,
    ProjectTombstones,
    SyncMarks,
    Settings,
    Scenes,
    ChapterVersions,
    ReviewIssues,
    ExtractionCandidates,
    DailyWords,
    Plotlines,
    PlotlineBeats,
    EntityFacts,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// 桌面端用应用支持目录（Windows：%APPDATA%\\Kedao\\Mopu），移动端沿用文档目录。
  /// 父目录由 [DatabaseLocation] 负责创建，避免 sqlite 打不开库（SQLITE_CANTOPEN）。
  AppDatabase()
      : super(driftDatabase(
          name: 'mopu',
          native: DriftNativeOptions(
            databaseDirectory: DatabaseLocation.directory,
          ),
        ));

  /// 测试用：传内存数据库。
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 7;

  /// FTS5 是否可用。极少数裁剪过的 sqlite 构建没有 FTS5，此时检索退回 LIKE。
  bool _ftsAvailable = false;

  bool get ftsAvailable => _ftsAvailable;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureParagraphFts();
        },
        onUpgrade: (m, from, to) async {
          // v2：给项目加跨设备标识，老数据补号。
          //
          // 注意：SQLite 不允许 ALTER TABLE 直接加 UNIQUE 列，
          // 所以这里加普通列 + 唯一索引（新建库仍走表定义里的 UNIQUE）。
          if (from < 2) {
            try {
              await customStatement('ALTER TABLE "projects" ADD COLUMN "sync_id" TEXT');
            } catch (_) {
              // 列已存在（上次迁移中断过），继续往后走
            }
            await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_projects_sync_id ON "projects" ("sync_id")',
            );
          }
          // v3：删除墓碑，让删除也能跨设备传播
          if (from < 3) {
            await m.createTable(projectTombstones);
          }
          // v4：回收站（软删除）+ 墓碑记设备
          if (from == 3) {
            await m.addColumn(projectTombstones, projectTombstones.deviceId);
          }
          if (from < 4) {
            await m.addColumn(projects, projects.deletedAt);
          }
          // v5：段落索引（正文检索 + 按实体聚合段落）
          if (from < 5) {
            await m.createTable(paragraphs);
          }
          // v6：同步水位，用来区分"我改了"和"他改了"
          if (from < 6) {
            await m.createTable(syncMarks);
          }
          // v7：场景卡 / 事件时间线 / 伏笔状态 / 章节历史 / 审校结果 /
          //     抽取候选 / 每日字数 / 情节线 / 数值事实 / 每日目标
          if (from < 7) {
            await m.createTable(scenes);
            await m.createTable(chapterVersions);
            await m.createTable(reviewIssues);
            await m.createTable(extractionCandidates);
            await m.createTable(dailyWords);
            await m.createTable(plotlines);
            await m.createTable(plotlineBeats);
            await m.createTable(entityFacts);
            await m.addColumn(projects, projects.dailyGoal);
            await m.addColumn(events, events.whenText);
            await m.addColumn(events, events.kind);
            await m.addColumn(events, events.updatedAt);
            await m.addColumn(foreshadows, foreshadows.status);
            await m.addColumn(foreshadows, foreshadows.updatedAt);
            await _ensureParagraphFts();
          }
          // 补号必须放在所有加列之后：ensureSyncIds 会按当前表结构（含 v7 新列）
          // 去读 projects，提前跑会撞上「列不存在」。
          await ensureSyncIds();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          final rows = await customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'paragraph_fts'",
            readsFrom: {},
          ).get();
          _ftsAvailable = rows.isNotEmpty;
          // 老库可能在建表后从没建过索引（v5 之前的库），补齐一次
          if (_ftsAvailable && details.wasCreated == false) {
            await _backfillParagraphFts();
          }
        },
      );

  /// 段落全文索引（FTS5 trigram）。
  ///
  /// 中文没有空格，默认分词器把整段当一个词；trigram 直接按三字滑窗建索引，
  /// 支持任意子串匹配，正好适合「想起半句要找回它在哪章」。
  /// rowid 直接复用 paragraphs.id，删改段落时同步维护。
  Future<void> _ensureParagraphFts() async {
    try {
      await customStatement(
        "CREATE VIRTUAL TABLE IF NOT EXISTS paragraph_fts USING fts5(content, tokenize='trigram')",
      );
      _ftsAvailable = true;
    } catch (_) {
      // 没有 FTS5：检索走 LIKE，功能不受影响，只是大书慢一点
      _ftsAvailable = false;
      return;
    }
    await _backfillParagraphFts();
  }

  Future<void> _backfillParagraphFts() async {
    if (!_ftsAvailable) return;
    try {
      await customStatement(
        'INSERT INTO paragraph_fts(rowid, content) '
        'SELECT p.id, p.content FROM paragraphs p '
        'WHERE p.id NOT IN (SELECT rowid FROM paragraph_fts)',
      );
    } catch (_) {
      // 索引坏掉不应该挡住打开数据库，重建交给 reindexParagraphs
    }
  }

  Future<Set<int>> _paragraphIdsOfChapter(int chapterId) async {
    if (!_ftsAvailable) return const {};
    final rows = await customSelect(
      'SELECT id FROM paragraphs WHERE chapter_id = ?',
      variables: [Variable.withInt(chapterId)],
      readsFrom: {paragraphs},
    ).get();
    return {for (final row in rows) row.read<int>('id')};
  }

  Future<void> _deleteFtsRows(Set<int> ids) async {
    if (!_ftsAvailable || ids.isEmpty) return;
    try {
      await customStatement(
        'DELETE FROM paragraph_fts WHERE rowid IN (${ids.join(',')})',
      );
    } catch (_) {
      // 索引不存在或不可写：下一次全量重建会补上
    }
  }

  Future<void> deleteFtsForChapter(int chapterId) async =>
      _deleteFtsRows(await _paragraphIdsOfChapter(chapterId));

  Future<Set<int>> _paragraphIdsOfProject(int projectId) async {
    if (!_ftsAvailable) return const {};
    final rows = await customSelect(
      'SELECT id FROM paragraphs WHERE project_id = ?',
      variables: [Variable.withInt(projectId)],
      readsFrom: {paragraphs},
    ).get();
    return {for (final row in rows) row.read<int>('id')};
  }

  Future<void> deleteFtsForProject(int projectId) async =>
      _deleteFtsRows(await _paragraphIdsOfProject(projectId));

  // ───────────────────────────── 项目 ─────────────────────────────

  Stream<List<Project>> watchProjects() => (select(projects)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        ]))
      .watch();

  Future<Project?> getProject(int id) =>
      (select(projects)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> createProject({
    required String title,
    String genre = '',
    String synopsis = '',
    int wordGoal = 0,
  }) =>
      into(projects).insert(
        ProjectsCompanion.insert(
          syncId: Value(newSyncId()),
          title: title,
          genre: Value(genre),
          synopsis: Value(synopsis),
          wordGoal: Value(wordGoal),
        ),
        mode: InsertMode.insertOrReplace,
      );

  Future<void> updateProject(Project row) =>
      (update(projects)..where((t) => t.id.equals(row.id))).write(
        row.copyWith(updatedAt: DateTime.now()),
      );

  Future<void> touchProject(int id) => (update(projects)..where((t) => t.id.equals(id)))
      .write(ProjectsCompanion(updatedAt: Value(DateTime.now())));

  /// 移到回收站：数据还在，30 天内可以恢复。
  ///
  /// 同时抬一次 updatedAt，这样「删除」在项目级合并里能胜过别处的旧版本。
  Future<void> deleteProject(int id) =>
      (update(projects)..where((t) => t.id.equals(id))).write(
        ProjectsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> restoreProject(int id) =>
      (update(projects)..where((t) => t.id.equals(id))).write(
        ProjectsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Stream<List<Project>> watchTrash() => (select(projects)
        ..where((t) => t.deletedAt.isNotNull())
        ..orderBy([
          (t) => OrderingTerm(expression: t.deletedAt, mode: OrderingMode.desc),
        ]))
      .watch();

  Future<List<Project>> trashedProjects() => (select(projects)
        ..where((t) => t.deletedAt.isNotNull())
        ..orderBy([(t) => OrderingTerm(expression: t.deletedAt, mode: OrderingMode.desc)]))
      .get();

  /// 彻底删除：从库里抹掉，并留下墓碑，避免别的设备把它推回来。
  Future<void> purgeProject(int id, {String deviceId = ''}) async {
    final project = await getProject(id);
    await deleteFtsForProject(id);
    await (delete(projects)..where((t) => t.id.equals(id))).go();
    final syncId = project?.syncId;
    if (syncId != null && syncId.isNotEmpty) {
      await into(projectTombstones).insertOnConflictUpdate(
        ProjectTombstonesCompanion.insert(
          syncId: syncId,
          title: Value(project?.title ?? ''),
          deviceId: Value(deviceId),
          deletedAt: DateTime.now(),
        ),
      );
    }
  }

  /// 回收站到期清理：超过 [days] 天的自动彻底删除（并留墓碑）。
  Future<int> purgeExpiredTrash({int days = 30, String deviceId = ''}) async {
    final deadline = DateTime.now().subtract(Duration(days: days));
    final expired = await (select(projects)
          ..where((t) => t.deletedAt.isNotNull() & t.deletedAt.isSmallerThanValue(deadline)))
        .get();
    for (final project in expired) {
      await purgeProject(project.id, deviceId: deviceId);
    }
    return expired.length;
  }

  /// 同步内部用：只删行，不再写墓碑（墓碑已经在同步文件里了）。
  Future<void> deleteProjectRow(int id) =>
      (delete(projects)..where((t) => t.id.equals(id))).go();

  Future<void> removeTombstone(String syncId) =>
      (delete(projectTombstones)..where((t) => t.syncId.equals(syncId))).go();

  Future<Map<String, SyncMark>> allSyncMarks() async {
    final rows = await select(syncMarks).get();
    return {for (final row in rows) row.syncId: row};
  }

  /// 同步成功后重写水位：此时本地与远端内容一致。
  Future<void> replaceSyncMarks(Map<String, DateTime> updatedAtBySyncId) async {
    await transaction(() async {
      await delete(syncMarks).go();
      if (updatedAtBySyncId.isEmpty) return;
      await batch((b) => b.insertAll(
            syncMarks,
            updatedAtBySyncId.entries.map((entry) => SyncMarksCompanion.insert(
                  syncId: entry.key,
                  localUpdatedAt: entry.value,
                  remoteUpdatedAt: entry.value,
                )),
          ));
    });
  }

  Future<List<ProjectTombstone>> allTombstones() =>
      (select(projectTombstones)..orderBy([(t) => OrderingTerm(expression: t.deletedAt)]))
          .get();

  Future<ProjectTombstone?> tombstoneOf(String syncId) =>
      (select(projectTombstones)..where((t) => t.syncId.equals(syncId))).getSingleOrNull();

  Future<void> recordTombstone({
    required String syncId,
    required String title,
    required DateTime deletedAt,
  }) async {
    final existing = await tombstoneOf(syncId);
    if (existing != null && existing.deletedAt.isAfter(deletedAt)) return;
    await into(projectTombstones).insertOnConflictUpdate(
      ProjectTombstonesCompanion.insert(
        syncId: syncId,
        title: Value(title),
        deletedAt: deletedAt,
      ),
    );
  }

  /// 清掉过期墓碑，避免仓库里的同步文件无限长大。
  Future<int> pruneTombstones({required DateTime before}) =>
      (delete(projectTombstones)..where((t) => t.deletedAt.isSmallerThanValue(before))).go();

  Future<List<Project>> allProjects() =>
      (select(projects)..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  /// 老数据（或从别处导入的数据）没有 syncId 时补一个。
  Future<void> ensureSyncIds() async {
    final missing = await (select(projects)
          ..where((t) => t.syncId.isNull()))
        .get();
    for (final project in missing) {
      await (update(projects)..where((t) => t.id.equals(project.id)))
          .write(ProjectsCompanion(syncId: Value(newSyncId())));
    }
  }

  Future<Project?> projectBySyncId(String syncId) =>
      (select(projects)..where((t) => t.syncId.equals(syncId))).getSingleOrNull();

  Future<List<StoryEvent>> eventsOf(int projectId) =>
      (select(events)..where((t) => t.projectId.equals(projectId))).get();

  // ───────────────────────────── 章节 ─────────────────────────────

  Stream<List<Chapter>> watchChapters(int projectId) => (select(chapters)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm(expression: t.index)]))
      .watch();

  Future<Chapter?> getChapter(int id) =>
      (select(chapters)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Chapter> watchChapter(int id) =>
      (select(chapters)..where((t) => t.id.equals(id))).watchSingle();

  Future<int> nextChapterIndex(int projectId) async {
    final row = await customSelect(
      'SELECT COALESCE(MAX("index"), 0) AS idx FROM chapters WHERE project_id = ?',
      variables: [Variable.withInt(projectId)],
      readsFrom: {chapters},
    ).getSingle();
    return (row.read<int?>('idx') ?? 0) + 1;
  }

  Future<int> createChapter({
    required int projectId,
    required String title,
    String body = '',
  }) async {
    final index = await nextChapterIndex(projectId);
    final chapterId = await into(chapters).insert(
      ChaptersCompanion.insert(
        projectId: projectId,
        index: index,
        title: Value(title),
        body: Value(body),
        wordCount: Value(_count(body)),
      ),
    );
    await touchProject(projectId);
    return chapterId;
  }

  Future<void> saveChapterBody(int id, String body) async {
    final next = _count(body);
    await transaction(() async {
      final row =
          await (select(chapters)..where((t) => t.id.equals(id))).getSingleOrNull();
      final previous = row?.wordCount ?? 0;
      await (update(chapters)..where((t) => t.id.equals(id))).write(
        ChaptersCompanion(
          body: Value(body),
          wordCount: Value(next),
          updatedAt: Value(DateTime.now()),
        ),
      );
      // 码字统计按「净增」记：删字也会扣，热力图才反映真实进度
      if (row != null && next != previous) {
        await bumpDailyWords(row.projectId, next - previous);
      }
    });
  }

  Future<void> updateChapterMeta(
    int id, {
    String? title,
    String? status,
    String? note,
  }) =>
      (update(chapters)..where((t) => t.id.equals(id))).write(
        ChaptersCompanion(
          title: title == null ? const Value.absent() : Value(title),
          status: status == null ? const Value.absent() : Value(status),
          note: note == null ? const Value.absent() : Value(note),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> deleteChapter(int id) async {
    await deleteFtsForChapter(id);
    await (delete(chapters)..where((t) => t.id.equals(id))).go();
  }

  Future<List<Chapter>> chaptersOf(int projectId) => (select(chapters)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm(expression: t.index)]))
      .get();

  static int _count(String text) {
    if (text.isEmpty) return 0;
    final cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]').allMatches(text).length;
    final latin = RegExp(r"[A-Za-z0-9][A-Za-z0-9'\-]*").allMatches(text).length;
    return cjk + latin;
  }

  // ───────────────────────────── 实体 ─────────────────────────────

  Stream<List<Entity>> watchEntities(int projectId) => (select(entities)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.importance, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.name),
        ]))
      .watch();

  Future<List<Entity>> entitiesOf(int projectId) =>
      (select(entities)..where((t) => t.projectId.equals(projectId))).get();

  Future<Entity?> getEntity(int id) =>
      (select(entities)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Entity> watchEntity(int id) =>
      (select(entities)..where((t) => t.id.equals(id))).watchSingle();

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
      into(entities).insert(
        EntitiesCompanion.insert(
          projectId: projectId,
          name: name,
          kind: Value(kind),
          aliases: Value(_jsonList(aliases)),
          summary: Value(summary),
          importance: Value(importance),
          status: Value(status),
          deathChapter: Value(deathChapter),
        ),
      );

  Future<void> updateEntity(Entity row) =>
      (update(entities)..where((t) => t.id.equals(row.id))).write(
        row.copyWith(updatedAt: DateTime.now()),
      );

  Future<void> deleteEntity(int id) =>
      (delete(entities)..where((t) => t.id.equals(id))).go();

  Future<List<Entity>> searchEntities(int projectId, String query) async {
    final like = '%${query.replaceAll('%', '')}%';
    final rows = await customSelect(
      'SELECT * FROM entities WHERE project_id = ?1 AND (name LIKE ?2 OR aliases LIKE ?2 OR summary LIKE ?2) LIMIT 40',
      variables: [Variable.withInt(projectId), Variable.withString(like)],
      readsFrom: {entities},
    ).get();
    return Future.wait(rows.map((row) => entities.mapFromRow(row)));
  }

  /// 图谱要用的实体度（出现次数）统计。
  Future<Map<int, int>> mentionCounts(int projectId) async {
    final rows = await customSelect(
      '''SELECT m.entity_id AS eid, COUNT(*) AS c FROM mentions m
         JOIN chapters c ON c.id = m.chapter_id
         WHERE c.project_id = ? GROUP BY m.entity_id''',
      variables: [Variable.withInt(projectId)],
      readsFrom: {mentions, chapters},
    ).get();
    return {for (final r in rows) r.read<int>('eid'): r.read<int>('c')};
  }

  // ───────────────────────────── 关系 ─────────────────────────────

  Stream<List<Relation>> watchRelations(int projectId) =>
      (select(relations)..where((t) => t.projectId.equals(projectId))).watch();

  Future<List<Relation>> relationsOf(int projectId) =>
      (select(relations)..where((t) => t.projectId.equals(projectId))).get();

  Future<List<Relation>> relationsTouching(int entityId) => (select(relations)
        ..where((t) => t.fromId.equals(entityId) | t.toId.equals(entityId)))
      .get();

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
  }) async {
    if (id == null) {
      return into(relations).insert(
        RelationsCompanion.insert(
          projectId: projectId,
          fromId: fromId,
          toId: toId,
          kind: Value(kind),
          strength: Value(strength),
          note: Value(note),
          validFrom: Value(validFrom),
          validTo: Value(validTo),
        ),
      );
    }
    await (update(relations)..where((t) => t.id.equals(id))).write(
      RelationsCompanion(
        kind: Value(kind),
        strength: Value(strength),
        note: Value(note),
        validFrom: Value(validFrom),
        validTo: Value(validTo),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return id;
  }

  Future<void> deleteRelation(int id) =>
      (delete(relations)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 提及 ─────────────────────────────

  Stream<List<Mention>> watchMentionsOfChapter(int chapterId) => (select(mentions)
        ..where((t) => t.chapterId.equals(chapterId)))
      .watch();

  Future<List<Mention>> mentionsOfChapter(int chapterId) => (select(mentions)
        ..where((t) => t.chapterId.equals(chapterId)))
      .get();

  Future<List<Mention>> allMentions(int projectId) async {
    final rows = await customSelect(
      '''SELECT m.* FROM mentions m JOIN chapters c ON c.id = m.chapter_id
         WHERE c.project_id = ?''',
      variables: [Variable.withInt(projectId)],
      readsFrom: {mentions, chapters},
    ).get();
    return Future.wait(rows.map((row) => mentions.mapFromRow(row)));
  }

  Stream<List<Mention>> watchAllMentions(int projectId) => customSelect(
        '''SELECT m.* FROM mentions m JOIN chapters c ON c.id = m.chapter_id
           WHERE c.project_id = ?''',
        variables: [Variable.withInt(projectId)],
        readsFrom: {mentions, chapters},
      ).watch().asyncMap(
        (rows) => Future.wait(rows.map((row) => mentions.mapFromRow(row))),
      );

  /// 全文重建某一章的提及（保存时调用）。
  Future<void> replaceMentions(int chapterId, List<MentionSpan> spans) async {
    await transaction(() async {
      await (delete(mentions)..where((t) => t.chapterId.equals(chapterId))).go();
      if (spans.isEmpty) return;
      await batch((b) => b.insertAll(
            mentions,
            spans.map((s) => MentionsCompanion.insert(
                  chapterId: chapterId,
                  entityId: s.entityId,
                  start: s.start,
                  end: s.end,
                  surface: Value(s.surface),
                )),
          ));
    });
  }

  // ───────────────────────────── 段落索引 ─────────────────────────────

  /// 重建某一章的段落索引（保存正文后调用）。
  Future<void> reindexParagraphs({
    required int chapterId,
    required int projectId,
    required String body,
  }) async {
    final drafts = splitParagraphs(body);
    // FTS 里是旧段落 id，必须在删段落之前清掉（外部内容表不会跟着级联）
    final stale = await _paragraphIdsOfChapter(chapterId);
    await transaction(() async {
      await _deleteFtsRows(stale);
      await (delete(paragraphs)..where((t) => t.chapterId.equals(chapterId))).go();
      if (drafts.isEmpty) return;
      await batch((b) => b.insertAll(
            paragraphs,
            drafts.map((draft) => ParagraphsCompanion.insert(
                  chapterId: chapterId,
                  projectId: projectId,
                  index: draft.index,
                  start: draft.start,
                  end: draft.end,
                  content: draft.text,
                )),
          ));
      if (!_ftsAvailable) return;
      await customStatement(
        'INSERT INTO paragraph_fts(rowid, content) '
        'SELECT id, content FROM paragraphs WHERE chapter_id = ?',
        [chapterId],
      );
    });
  }

  /// 老库或同步导入的章节补建索引。
  Future<int> backfillParagraphs() async {
    final rows = await customSelect(
      'SELECT id, project_id, body FROM chapters '
      'WHERE id NOT IN (SELECT DISTINCT chapter_id FROM paragraphs)',
      readsFrom: {chapters, paragraphs},
    ).get();
    for (final row in rows) {
      await reindexParagraphs(
        chapterId: row.read<int>('id'),
        projectId: row.read<int>('project_id'),
        body: row.read<String>('body'),
      );
    }
    return rows.length;
  }

  /// 正文检索。[entityId] 非空时只在该实体出现过的段落里找。
  ///
  /// 关键词 ≥3 字且有 FTS5 时走 trigram 索引（20 万字也是毫秒级），
  /// 否则退回 LIKE —— 两字的名字用 trigram 反而查不到。
  Future<List<ParagraphHit>> searchParagraphs(
    int projectId,
    String query, {
    int? entityId,
    int limit = 200,
  }) async {
    final keyword = query.trim();
    if (keyword.isEmpty && entityId == null) return const [];

    final useFts = _ftsAvailable && keyword.runes.length >= 3;

    final variables = <Variable>[Variable.withInt(projectId)];
    var entityJoin = '';
    if (entityId != null) {
      entityJoin = 'JOIN mentions m ON m.chapter_id = p.chapter_id '
          'AND m.entity_id = ? AND m.start >= p.start AND m.end <= p.end';
      variables.add(Variable.withInt(entityId));
    }
    var keywordFilter = '';
    if (keyword.isNotEmpty) {
      if (useFts) {
        keywordFilter = 'AND paragraph_fts MATCH ? ';
        variables.add(Variable.withString('"${keyword.replaceAll('"', '""')}"'));
      } else {
        keywordFilter = "AND p.content LIKE ? ESCAPE '\\' ";
        variables.add(Variable.withString('%${_escapeLike(keyword)}%'));
      }
    }
    variables.add(Variable.withInt(limit));

    final ftsJoin = useFts ? 'JOIN paragraph_fts ON paragraph_fts.rowid = p.id ' : '';

    final rows = await customSelect(
      'SELECT DISTINCT p.id AS pid, p.chapter_id AS cid, p.start AS pstart, p.end AS pend, '
      'p.content AS pcontent, c."index" AS cindex, c.title AS ctitle '
      'FROM paragraphs p $ftsJoin JOIN chapters c ON c.id = p.chapter_id $entityJoin '
      'WHERE p.project_id = ? $keywordFilter'
      'ORDER BY c."index", p."index" LIMIT ?',
      variables: variables,
      readsFrom: {paragraphs, chapters, mentions},
    ).get();

    return [
      for (final row in rows)
        ParagraphHit(
          paragraphId: row.read<int>('pid'),
          chapterId: row.read<int>('cid'),
          chapterIndex: row.read<int>('cindex'),
          chapterTitle: row.read<String>('ctitle'),
          start: row.read<int>('pstart'),
          end: row.read<int>('pend'),
          content: row.read<String>('pcontent'),
        ),
    ];
  }

  /// 某个实体出现过的所有段落（按章节、段落顺序）。
  Future<List<ParagraphHit>> paragraphsForEntity(int projectId, int entityId, {int limit = 400}) =>
      searchParagraphs(projectId, '', entityId: entityId, limit: limit);

  static String _escapeLike(String raw) => raw
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  // ───────────────────────────── 伏笔 ─────────────────────────────

  Stream<List<Foreshadow>> watchForeshadows(int projectId) => (select(foreshadows)
        ..where((t) => t.projectId.equals(projectId)))
      .watch();

  Future<List<Foreshadow>> foreshadowsOf(int projectId) =>
      (select(foreshadows)..where((t) => t.projectId.equals(projectId))).get();

  Future<int> createForeshadow({
    required int projectId,
    required String hook,
    int plantedChapter = 1,
    int? resolvedChapter,
    String note = '',
  }) =>
      into(foreshadows).insert(
        ForeshadowsCompanion.insert(
          projectId: projectId,
          hook: hook,
          plantedChapter: Value(plantedChapter),
          resolvedChapter: Value(resolvedChapter),
          note: Value(note),
        ),
      );

  Future<void> resolveForeshadow(int id, int chapter) =>
      (update(foreshadows)..where((t) => t.id.equals(id))).write(
        ForeshadowsCompanion(
          resolvedChapter: Value(chapter),
          // 回收章一填，状态自然就是「已回收」，省得两处状态对不上
          status: const Value('resolved'),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// 改伏笔状态。
  ///
  /// 允许三种状态：open / resolved / abandoned。abandoned 表示这条线
  /// 决定不写了——它不该继续出现在「未回收」提醒里，否则越写越吵。
  Future<void> setForeshadowStatus(int id, String status) async {
    // 重新打开时顺手清掉回收章，避免「状态 open 但已回收」的矛盾数据
    const Value<int?> reopened = Value<int?>(null);
    const Value<int?> untouched = Value<int?>.absent();
    await (update(foreshadows)..where((t) => t.id.equals(id))).write(
      ForeshadowsCompanion(
        status: Value(status),
        resolvedChapter: status == 'open' ? reopened : untouched,
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// 整行更新（编辑 hook / 埋设章 / 备注时用）。
  Future<void> updateForeshadow(Foreshadow row) =>
      (update(foreshadows)..where((t) => t.id.equals(row.id)))
          .write(row.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> deleteForeshadow(int id) =>
      (delete(foreshadows)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 图谱 ─────────────────────────────

  /// 以 [entityId] 为中心取 [depth] 跳邻居（递归 CTE）。
  Future<List<Entity>> egoNeighbours(int projectId, int entityId, int depth) async {
    final rows = await customSelect(
        '''WITH RECURSIVE reach(eid, d) AS (
             SELECT ?1, 0
             UNION
             SELECT CASE WHEN r.from_id = reach.eid THEN r.to_id ELSE r.from_id END, reach.d + 1
             FROM relations r JOIN reach
               ON (r.from_id = reach.eid OR r.to_id = reach.eid)
             WHERE r.project_id = ?2 AND reach.d < ?3
           )
           SELECT DISTINCT e.* FROM entities e JOIN reach ON e.id = reach.eid''',
        variables: [
          Variable.withInt(entityId),
          Variable.withInt(projectId),
          Variable.withInt(depth),
        ],
        readsFrom: {relations, entities},
      ).get();
    return Future.wait(rows.map((row) => entities.mapFromRow(row)));
  }

  // ───────────────────────────── 统计 ─────────────────────────────

  Future<ProjectStats> statsOf(int projectId) async {
    final kindRows = await customSelect(
      'SELECT kind, COUNT(*) AS c FROM entities WHERE project_id = ? GROUP BY kind',
      variables: [Variable.withInt(projectId)],
      readsFrom: {entities},
    ).get();
    final kindCounts = <String, int>{
      for (final r in kindRows) r.read<String>('kind'): r.read<int>('c'),
    };

    final relRow = await customSelect(
      'SELECT COUNT(*) AS c FROM relations WHERE project_id = ?',
      variables: [Variable.withInt(projectId)],
      readsFrom: {relations},
    ).getSingle();
    final chRow = await customSelect(
      'SELECT COUNT(*) AS c, COALESCE(SUM(word_count), 0) AS w, COALESCE(MAX("index"), 0) AS mx FROM chapters WHERE project_id = ?',
      variables: [Variable.withInt(projectId)],
      readsFrom: {chapters},
    ).getSingle();
    final fsRow = await customSelect(
      "SELECT COUNT(*) AS c FROM foreshadows WHERE project_id = ? "
      "AND resolved_chapter IS NULL AND status != 'abandoned'",
      variables: [Variable.withInt(projectId)],
      readsFrom: {foreshadows},
    ).getSingle();

    return ProjectStats(
      entityCount: kindCounts.values.fold(0, (a, b) => a + b),
      relationCount: relRow.read<int>('c'),
      chapterCount: chRow.read<int>('c'),
      wordCount: chRow.read<int>('w'),
      openForeshadows: fsRow.read<int>('c'),
      kindCounts: kindCounts,
      lastChapterIndex: chRow.read<int>('mx'),
    );
  }

  // ───────────────────────────── 章节排序 ─────────────────────────────

  /// 按给定顺序重写章节 index（拖拽排序后调用）。
  ///
  /// 只做「整体重排」：传进来的 id 必须正好是这本书的全部章节，
  /// 否则直接放弃，避免半截数据把章节顺序搅乱。
  Future<bool> reorderChapters(int projectId, List<int> orderedIds) async {
    final rows = await chaptersOf(projectId);
    final byId = {for (final row in rows) row.id: row};
    if (orderedIds.length != rows.length) return false;
    if (!orderedIds.every(byId.containsKey)) return false;

    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        final nextIndex = i + 1;
        if (byId[id]!.index == nextIndex) continue;
        await (update(chapters)..where((t) => t.id.equals(id))).write(
          ChaptersCompanion(
            index: Value(nextIndex),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
      await touchProject(projectId);
    });
    return true;
  }

  // ───────────────────────────── 场景卡 ─────────────────────────────

  Stream<List<Scene>> watchScenes(int projectId) => (select(scenes)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.index),
          (t) => OrderingTerm(expression: t.id),
        ]))
      .watch();

  Future<List<Scene>> scenesOfChapter(int chapterId) => (select(scenes)
        ..where((t) => t.chapterId.equals(chapterId))
        ..orderBy([(t) => OrderingTerm(expression: t.index)]))
      .get();

  /// 每章有几个场景，给章节列表上的小徽标用。
  Future<Map<int, int>> sceneCounts(int projectId) async {
    final rows = await customSelect(
      'SELECT chapter_id AS cid, COUNT(*) AS c FROM scenes WHERE project_id = ? GROUP BY chapter_id',
      variables: [Variable.withInt(projectId)],
      readsFrom: {scenes},
    ).get();
    return {for (final row in rows) row.read<int>('cid'): row.read<int>('c')};
  }

  Future<int> createScene({
    required int projectId,
    required int chapterId,
    String title = '',
    String goal = '',
    String conflict = '',
    String outcome = '',
    String pov = '',
    String note = '',
    String status = 'planned',
  }) async {
    final row = await customSelect(
      'SELECT COALESCE(MAX("index"), -1) AS idx FROM scenes WHERE chapter_id = ?',
      variables: [Variable.withInt(chapterId)],
      readsFrom: {scenes},
    ).getSingle();
    final next = (row.read<int?>('idx') ?? -1) + 1;
    return into(scenes).insert(
      ScenesCompanion.insert(
        projectId: projectId,
        chapterId: chapterId,
        index: next,
        title: Value(title),
        goal: Value(goal),
        conflict: Value(conflict),
        outcome: Value(outcome),
        pov: Value(pov),
        note: Value(note),
        status: Value(status),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateScene(Scene row) =>
      (update(scenes)..where((t) => t.id.equals(row.id)))
          .write(row.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> deleteScene(int id) =>
      (delete(scenes)..where((t) => t.id.equals(id))).go();

  Future<void> reorderScenes(int chapterId, List<int> orderedIds) async {
    final rows = await scenesOfChapter(chapterId);
    final byId = {for (final row in rows) row.id: row};
    if (orderedIds.length != rows.length) return;
    if (!orderedIds.every(byId.containsKey)) return;
    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        if (byId[id]!.index == i) continue;
        await (update(scenes)..where((t) => t.id.equals(id))).write(
          ScenesCompanion(
            index: Value(i),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  // ───────────────────────────── 章节历史 ─────────────────────────────

  Stream<List<ChapterVersion>> watchVersions(int chapterId) =>
      (select(chapterVersions)
            ..where((t) => t.chapterId.equals(chapterId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<List<ChapterVersion>> versionsOf(int chapterId) =>
      (select(chapterVersions)
            ..where((t) => t.chapterId.equals(chapterId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            ]))
          .get();

  Future<ChapterVersion?> versionOf(int id) => (select(chapterVersions)
        ..where((t) => t.id.equals(id)))
      .getSingleOrNull();

  /// 留一份历史版本；每章最多保留最近 [keep] 份，旧的自然淘汰。
  Future<int> recordChapterVersion({
    required int chapterId,
    required int projectId,
    required String body,
    String source = 'manual',
    int keep = 30,
  }) async {
    final id = await into(chapterVersions).insert(
      ChapterVersionsCompanion.insert(
        projectId: projectId,
        chapterId: chapterId,
        body: body,
        wordCount: Value(_count(body)),
        source: Value(source),
      ),
    );
    final rows = await versionsOf(chapterId);
    if (rows.length > keep) {
      final stale = rows.skip(keep).map((row) => row.id).toList();
      await (delete(chapterVersions)..where((t) => t.id.isIn(stale))).go();
    }
    return id;
  }

  Future<void> deleteVersion(int id) =>
      (delete(chapterVersions)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── AI 审校结果 ─────────────────────────────

  Stream<List<ReviewIssue>> watchReviewIssues(int projectId) => (select(reviewIssues)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
      .watch();

  Future<List<ReviewIssue>> reviewIssuesOf(int projectId) =>
      (select(reviewIssues)..where((t) => t.projectId.equals(projectId))).get();

  /// 覆盖某一章的「待处理」审校结论：已修/忽略的保留，剩下的换新。
  Future<void> replaceChapterReviewIssues({
    required int projectId,
    required int chapterId,
    required List<AiFinding> findings,
  }) async {
    await transaction(() async {
      await (delete(reviewIssues)
            ..where((t) =>
                t.chapterId.equals(chapterId) &
                t.projectId.equals(projectId) &
                t.status.equals('open')))
          .go();
      if (findings.isEmpty) return;
      await batch((b) => b.insertAll(
            reviewIssues,
            findings.map((finding) => ReviewIssuesCompanion.insert(
                  projectId: projectId,
                  chapterId: chapterId,
                  title: finding.title,
                  detail: Value(finding.detail),
                  severity: Value(finding.severity),
                  fingerprint: Value(finding.fingerprint),
                )),
          ));
    });
  }

  Future<void> setReviewIssueStatus(int id, String status) =>
      (update(reviewIssues)..where((t) => t.id.equals(id))).write(
        ReviewIssuesCompanion(status: Value(status), updatedAt: Value(DateTime.now())),
      );

  Future<void> deleteReviewIssue(int id) =>
      (delete(reviewIssues)..where((t) => t.id.equals(id))).go();

  /// 每章未处理的审校条数，正文列表上打红点用。
  Future<Map<int, int>> openReviewIssueCounts(int projectId) async {
    final rows = await customSelect(
      'SELECT chapter_id AS cid, COUNT(*) AS c FROM ai_issues '
      'WHERE project_id = ? AND status = ? GROUP BY chapter_id',
      variables: [
        Variable.withInt(projectId),
        Variable.withString('open'),
      ],
      readsFrom: {reviewIssues},
    ).get();
    return {for (final row in rows) row.read<int>('cid'): row.read<int>('c')};
  }

  // ───────────────────────────── AI 抽取候选 ─────────────────────────────

  Future<void> replaceCandidates({
    required int projectId,
    required int chapterId,
    required List<ExtractionCandidateDraft> drafts,
  }) async {
    await transaction(() async {
      await (delete(extractionCandidates)
            ..where((t) =>
                t.chapterId.equals(chapterId) & t.status.equals('pending')))
          .go();
      if (drafts.isEmpty) return;
      await batch((b) => b.insertAll(
            extractionCandidates,
            drafts.map((draft) => ExtractionCandidatesCompanion.insert(
                  projectId: projectId,
                  chapterId: chapterId,
                  kind: draft.kind,
                  payload: jsonEncode(draft.payload),
                  evidence: Value(draft.evidence),
                )),
          ));
    });
  }

  Stream<List<ExtractionCandidate>> watchPendingCandidates(int projectId) =>
      (select(extractionCandidates)
            ..where((t) => t.projectId.equals(projectId) & t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.chapterId)]))
          .watch();

  Future<List<ExtractionCandidate>> pendingCandidates(int projectId) =>
      (select(extractionCandidates)
            ..where((t) => t.projectId.equals(projectId) & t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.chapterId)]))
          .get();

  Future<int> pendingCandidateCount(int projectId) async {
    final row = await customSelect(
      'SELECT COUNT(*) AS c FROM extraction_candidates WHERE project_id = ? AND status = ?',
      variables: [
        Variable.withInt(projectId),
        Variable.withString('pending'),
      ],
      readsFrom: {extractionCandidates},
    ).getSingle();
    return row.read<int>('c');
  }

  Future<void> setCandidateStatus(int id, String status) =>
      (update(extractionCandidates)..where((t) => t.id.equals(id)))
          .write(ExtractionCandidatesCompanion(status: Value(status)));

  Future<void> deleteCandidate(int id) =>
      (delete(extractionCandidates)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 码字统计 ─────────────────────────────

  static String dayKey(DateTime at) => '${at.year.toString().padLeft(4, '0')}-'
      '${at.month.toString().padLeft(2, '0')}-'
      '${at.day.toString().padLeft(2, '0')}';

  /// 记录今天净增字数。[delta] 可以为负（删改）。
  Future<void> bumpDailyWords(int projectId, int delta, {DateTime? at}) async {
    if (delta == 0) return;
    final day = dayKey(at ?? DateTime.now());
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await customStatement(
      'INSERT INTO daily_words (project_id, day, words, updated_at) VALUES (?, ?, ?, ?) '
      'ON CONFLICT(project_id, day) DO UPDATE SET '
      'words = words + excluded.words, updated_at = excluded.updated_at',
      [projectId, day, delta, nowSeconds],
    );
  }

  /// 同步导入用：同一天取两边较大的净增。
  ///
  /// 直接相加会重复计数（两台设备同步同一段历史时各算一次），
  /// 取最大值是保守而单调的选择，不会让日历倒流。
  Future<void> setDailyWord(int projectId, String day, int words) async {
    if (day.isEmpty) return;
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await customStatement(
      'INSERT INTO daily_words (project_id, day, words, updated_at) VALUES (?, ?, ?, ?) '
      'ON CONFLICT(project_id, day) DO UPDATE SET '
      'words = MAX(words, excluded.words), updated_at = excluded.updated_at',
      [projectId, day, words, nowSeconds],
    );
  }

  Stream<List<DailyWord>> watchDailyWords(int projectId) => (select(dailyWords)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm(expression: t.day)]))
      .watch();

  Future<List<DailyWord>> dailyWordsOf(
    int projectId, {
    String? fromDay,
    String? toDay,
  }) {
    final query = select(dailyWords)..where((t) => t.projectId.equals(projectId));
    if (fromDay != null) query.where((t) => t.day.isBiggerOrEqualValue(fromDay));
    if (toDay != null) query.where((t) => t.day.isSmallerOrEqualValue(toDay));
    query.orderBy([(t) => OrderingTerm(expression: t.day)]);
    return query.get();
  }

  Future<int> dailyWordTotal(int projectId, {String? fromDay, String? toDay}) async {
    final rows = await dailyWordsOf(projectId, fromDay: fromDay, toDay: toDay);
    return rows.fold<int>(0, (sum, row) => sum + row.words);
  }

  Future<void> setDailyGoal(int projectId, int goal) =>
      (update(projects)..where((t) => t.id.equals(projectId)))
          .write(ProjectsCompanion(dailyGoal: Value(goal)));

  // ───────────────────────────── 情节线 ─────────────────────────────

  Stream<List<Plotline>> watchPlotlines(int projectId) => (select(plotlines)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.sort),
          (t) => OrderingTerm(expression: t.id),
        ]))
      .watch();

  Future<List<Plotline>> plotlinesOf(int projectId) => (select(plotlines)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm(expression: t.sort)]))
      .get();

  Future<int> createPlotline({
    required int projectId,
    required String title,
    String color = '',
  }) async {
    final row = await customSelect(
      'SELECT COALESCE(MAX(sort), -1) AS m FROM plotlines WHERE project_id = ?',
      variables: [Variable.withInt(projectId)],
      readsFrom: {plotlines},
    ).getSingle();
    return into(plotlines).insert(
      PlotlinesCompanion.insert(
        projectId: projectId,
        title: title,
        color: Value(color),
        sort: Value((row.read<int?>('m') ?? -1) + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updatePlotline(Plotline row) =>
      (update(plotlines)..where((t) => t.id.equals(row.id)))
          .write(row.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> deletePlotline(int id) =>
      (delete(plotlines)..where((t) => t.id.equals(id))).go();

  Stream<List<PlotlineBeat>> watchBeats(int projectId) => (select(plotlineBeats)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm(expression: t.sort)]))
      .watch();

  Future<List<PlotlineBeat>> beatsOf(int projectId) =>
      (select(plotlineBeats)..where((t) => t.projectId.equals(projectId))).get();

  /// 矩阵里点一格：同一情节线 + 同一章只保留一条节拍（再点就是改内容）。
  Future<int> upsertBeat({
    int? id,
    required int plotlineId,
    required int projectId,
    required int chapterId,
    String label = '',
    String kind = 'beat',
  }) async {
    if (id != null) {
      await (update(plotlineBeats)..where((t) => t.id.equals(id))).write(
        PlotlineBeatsCompanion(
          label: Value(label),
          kind: Value(kind),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return id;
    }
    final existing = await (select(plotlineBeats)
          ..where((t) =>
              t.plotlineId.equals(plotlineId) & t.chapterId.equals(chapterId)))
        .getSingleOrNull();
    if (existing != null) {
      await (update(plotlineBeats)..where((t) => t.id.equals(existing.id))).write(
        PlotlineBeatsCompanion(
          label: Value(label),
          kind: Value(kind),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return existing.id;
    }
    return into(plotlineBeats).insert(
      PlotlineBeatsCompanion.insert(
        plotlineId: plotlineId,
        projectId: projectId,
        chapterId: chapterId,
        label: Value(label),
        kind: Value(kind),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteBeat(int id) =>
      (delete(plotlineBeats)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 数值事实 ─────────────────────────────

  Stream<List<EntityFact>> watchFactsOfEntity(int entityId) => (select(entityFacts)
        ..where((t) => t.entityId.equals(entityId))
        ..orderBy([(t) => OrderingTerm(expression: t.sinceChapter)]))
      .watch();

  Future<List<EntityFact>> factsOfEntity(int entityId) => (select(entityFacts)
        ..where((t) => t.entityId.equals(entityId))
        ..orderBy([(t) => OrderingTerm(expression: t.sinceChapter)]))
      .get();

  Future<List<EntityFact>> allFacts(int projectId) =>
      (select(entityFacts)..where((t) => t.projectId.equals(projectId))).get();

  Future<int> upsertFact({
    int? id,
    required int projectId,
    required int entityId,
    required String factKey,
    String valueText = '',
    double? numericValue,
    int sinceChapter = 1,
    String note = '',
  }) async {
    if (id != null) {
      await (update(entityFacts)..where((t) => t.id.equals(id))).write(
        EntityFactsCompanion(
          factKey: Value(factKey),
          valueText: Value(valueText),
          numericValue: Value(numericValue),
          sinceChapter: Value(sinceChapter),
          note: Value(note),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return id;
    }
    return into(entityFacts).insert(
      EntityFactsCompanion.insert(
        projectId: projectId,
        entityId: entityId,
        factKey: factKey,
        valueText: Value(valueText),
        numericValue: Value(numericValue),
        sinceChapter: Value(sinceChapter),
        note: Value(note),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteFact(int id) =>
      (delete(entityFacts)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 事件（时间线） ─────────────────────────────

  Stream<List<StoryEvent>> watchEvents(int projectId) => (select(events)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.chapterId),
          (t) => OrderingTerm(expression: t.order),
          (t) => OrderingTerm(expression: t.id),
        ]))
      .watch();

  Future<List<StoryEvent>> eventsOfChapter(int chapterId) => (select(events)
        ..where((t) => t.chapterId.equals(chapterId))
        ..orderBy([(t) => OrderingTerm(expression: t.order)]))
      .get();

  Future<int> createEvent({
    required int projectId,
    int? chapterId,
    required String title,
    String detail = '',
    List<String> participants = const [],
    String whenText = '',
    String kind = 'plot',
  }) async {
    final row = await customSelect(
      'SELECT COALESCE(MAX("order"), -1) AS m FROM events '
      'WHERE project_id = ? AND chapter_id IS ?',
      variables: [Variable.withInt(projectId), Variable.withInt(chapterId ?? -1)],
      readsFrom: {events},
    ).getSingle();
    return into(events).insert(
      EventsCompanion.insert(
        projectId: projectId,
        chapterId: Value(chapterId),
        title: title,
        detail: Value(detail),
        participants: Value(jsonEncode(participants)),
        whenText: Value(whenText),
        kind: Value(kind),
        order: Value((row.read<int?>('m') ?? -1) + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateEvent(StoryEvent row) =>
      (update(events)..where((t) => t.id.equals(row.id)))
          .write(row.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> deleteEvent(int id) =>
      (delete(events)..where((t) => t.id.equals(id))).go();

  // ───────────────────────────── 设置 ─────────────────────────────

  Future<String?> getSetting(String key) async {
    final row = await (select(settings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) => into(settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: Value(value)),
      );

  Stream<List<AppSetting>> watchAllSettings() =>
      (select(settings)..orderBy([(t) => OrderingTerm(expression: t.key)])).watch();

  Future<void> removeSetting(String key) =>
      (delete(settings)..where((t) => t.key.equals(key))).go();

  static String _jsonList(List<String> values) => jsonEncode(
        values.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList(),
      );
}
