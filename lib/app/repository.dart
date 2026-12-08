import 'dart:io';

import '../data/db/app_database.dart';
import 'settings/sync_settings.dart';
import '../domain/sync/sync_service.dart';
import '../domain/seed/demo_seed.dart';
import '../domain/backup/backup_service.dart';
import '../domain/lore/lore_import.dart';
import '../domain/lore/lore_parser.dart';
import '../domain/outline/book_outline_import.dart' as book_outline_import;
import '../domain/outline/book_outline_parser.dart';
import '../domain/outline/outline_import.dart' as chapter_outline_import;
import '../domain/outline/outline_parser.dart';

/// 应用层数据访问仓储（仓储层第一步）。
///
/// features 与 UI 只通过本类读写数据，不再直接 `import`
/// `data/db/app_database.dart`，也不再自行 `ref.read(databaseProvider)`。
/// 目的：把 SQLite/drift 的可见面收在应用层；后续可按聚合拆成
/// ProjectRepository / OutlineRepository / EntityRepository 等更小的仓储。
///
/// 这里不是 AppDatabase 的镜像：新增方法前先想清楚它属于哪个聚合、
/// 哪个用例需要它。
class WorkspaceRepository {
  WorkspaceRepository(this._db);

  final AppDatabase _db;

  /// 在单个事务里执行一组写操作（失败整体回滚）。
  Future<void> deleteRelation(int id) => _db.deleteRelation(id);

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<List<Mention>> allMentions(int projectId) =>
      _db.allMentions(projectId);

  Future<List<Project>> allProjects() => _db.allProjects();

  Future<void> assignChaptersToVolume({
    required int projectId,
    required List<int> chapterIds,
    int? volumeId,
  }) =>
      _db.assignChaptersToVolume(
          projectId: projectId, chapterIds: chapterIds, volumeId: volumeId);

  Future<int> backfillSummaries(int projectId, {bool onlyEmpty = true}) =>
      _db.backfillSummaries(projectId, onlyEmpty: onlyEmpty);

  Future<int> backfillVolumeSummaries(int projectId, {bool onlyEmpty = true}) =>
      _db.backfillVolumeSummaries(projectId, onlyEmpty: onlyEmpty);

  Future<BookPlan?> bookPlanOf(int projectId) => _db.bookPlanOf(projectId);

  Future<List<Chapter>> chaptersOf(int projectId) => _db.chaptersOf(projectId);

  Future<int> createChapter({
    required int projectId,
    required String title,
    String body = '',
    int? volumeId,
  }) =>
      _db.createChapter(
          projectId: projectId, title: title, body: body, volumeId: volumeId);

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
      _db.createEntity(
          projectId: projectId,
          name: name,
          kind: kind,
          aliases: aliases,
          summary: summary,
          importance: importance,
          status: status,
          deathChapter: deathChapter);

  Future<int> createEvent({
    required int projectId,
    int? chapterId,
    required String title,
    String detail = '',
    List<String> participants = const [],
    String whenText = '',
    String kind = 'plot',
  }) =>
      _db.createEvent(
          projectId: projectId,
          chapterId: chapterId,
          title: title,
          detail: detail,
          participants: participants,
          whenText: whenText,
          kind: kind);

  Future<int> createForeshadow({
    required int projectId,
    required String hook,
    int plantedChapter = 1,
    int? resolvedChapter,
    String note = '',
  }) =>
      _db.createForeshadow(
          projectId: projectId,
          hook: hook,
          plantedChapter: plantedChapter,
          resolvedChapter: resolvedChapter,
          note: note);

  Future<int> createPlotline({
    required int projectId,
    required String title,
    String color = '',
  }) =>
      _db.createPlotline(projectId: projectId, title: title, color: color);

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
  }) =>
      _db.createScene(
          projectId: projectId,
          chapterId: chapterId,
          title: title,
          goal: goal,
          conflict: conflict,
          outcome: outcome,
          pov: pov,
          note: note,
          status: status);

  Future<int> createVolume({
    required int projectId,
    String title = '',
    String goal = '',
    String summary = '',
    int wordBudget = 0,
    int expectedChaptersMin = 0,
    int expectedChaptersMax = 0,
    String realmSpan = '',
    int? index,
  }) =>
      _db.createVolume(
          projectId: projectId,
          title: title,
          goal: goal,
          summary: summary,
          wordBudget: wordBudget,
          expectedChaptersMin: expectedChaptersMin,
          expectedChaptersMax: expectedChaptersMax,
          realmSpan: realmSpan,
          index: index);

  Future<void> deleteChapter(int id) => _db.deleteChapter(id);

  Future<void> deleteVolume(int id) => _db.deleteVolume(id);

  Future<List<Entity>> entitiesOf(int projectId) => _db.entitiesOf(projectId);

  Future<List<Foreshadow>> foreshadowsOf(int projectId) =>
      _db.foreshadowsOf(projectId);

  Future<Chapter?> getChapter(int id) => _db.getChapter(id);

  Future<Entity?> getEntity(int id) => _db.getEntity(id);

  Future<String?> getSetting(String key) => _db.getSetting(key);

  Future<int> nextChapterIndex(int projectId) =>
      _db.nextChapterIndex(projectId);

  Future<List<ChapterOutlineCard>> outlineCardsOf(int projectId) =>
      _db.outlineCardsOf(projectId);

  Future<ChapterOutline?> outlineOf(int chapterId) => _db.outlineOf(chapterId);

  Future<void> purgeProject(int id, {String deviceId = ''}) =>
      _db.purgeProject(id, deviceId: deviceId);

  Future<int> recordChapterVersion({
    required int chapterId,
    required int projectId,
    required String body,
    String source = 'manual',
    int keep = 30,
  }) =>
      _db.recordChapterVersion(
          chapterId: chapterId,
          projectId: projectId,
          body: body,
          source: source,
          keep: keep);

  Future<void> reindexParagraphs({
    required int chapterId,
    required int projectId,
    required String body,
  }) =>
      _db.reindexParagraphs(
          chapterId: chapterId, projectId: projectId, body: body);

  Future<List<Relation>> relationsOf(int projectId) =>
      _db.relationsOf(projectId);

  Future<void> removeSetting(String key) => _db.removeSetting(key);

  Future<void> reorderVolumes(int projectId, List<int> orderedIds) =>
      _db.reorderVolumes(projectId, orderedIds);

  Future<void> replaceMentions(int chapterId, List<MentionSpan> spans) =>
      _db.replaceMentions(chapterId, spans);

  Future<void> resolveForeshadow(int id, int chapter) =>
      _db.resolveForeshadow(id, chapter);

  Future<void> saveBookPlan({
    required int projectId,
    String? logline,
    String? theme,
    String? premise,
    String? mainArc,
    String? ending,
    String? tone,
    String? notes,
    String source = 'manual',
    bool touchProjectAfter = true,
  }) =>
      _db.saveBookPlan(
          projectId: projectId,
          logline: logline,
          theme: theme,
          premise: premise,
          mainArc: mainArc,
          ending: ending,
          tone: tone,
          notes: notes,
          source: source,
          touchProjectAfter: touchProjectAfter);

  Future<void> saveChapterBody(int id, String body) =>
      _db.saveChapterBody(id, body);

  Future<void> saveChapterContent({
    required int chapterId,
    required int projectId,
    required String body,
    List<MentionSpan>? mentions,
    bool reindex = true,
  }) =>
      _db.saveChapterContent(
          chapterId: chapterId,
          projectId: projectId,
          body: body,
          mentions: mentions,
          reindex: reindex);

  Future<void> saveOutline({
    required int projectId,
    required int chapterId,
    String? goal,
    String? conflict,
    String? hook,
    String? payoff,
    String? pov,
    int? wordBudget,
    String? summary,
    String? note,
    String source = 'manual',
  }) =>
      _db.saveOutline(
          projectId: projectId,
          chapterId: chapterId,
          goal: goal,
          conflict: conflict,
          hook: hook,
          payoff: payoff,
          pov: pov,
          wordBudget: wordBudget,
          summary: summary,
          note: note,
          source: source);

  Future<List<Scene>> scenesOfChapter(int chapterId) =>
      _db.scenesOfChapter(chapterId);

  Future<List<Entity>> searchEntities(int projectId, String query) =>
      _db.searchEntities(projectId, query);

  Future<List<ParagraphHit>> searchParagraphs(
    int projectId,
    String query, {
    int? entityId,
    int limit = 200,
  }) =>
      _db.searchParagraphs(projectId, query, entityId: entityId, limit: limit);

  Future<void> setCandidateStatus(int id, String status) =>
      _db.setCandidateStatus(id, status);

  Future<void> setForeshadowStatus(int id, String status) =>
      _db.setForeshadowStatus(id, status);

  Future<void> setSetting(String key, String value) =>
      _db.setSetting(key, value);

  Future<void> updateChapterMeta(
    int id, {
    String? title,
    String? status,
    String? note,
  }) =>
      _db.updateChapterMeta(id, title: title, status: status, note: note);

  Future<void> updateEntity(Entity row) => _db.updateEntity(row);

  Future<void> updateEvent(StoryEvent row) => _db.updateEvent(row);

  Future<void> updateForeshadow(Foreshadow row) => _db.updateForeshadow(row);

  Future<void> updatePlotline(Plotline row) => _db.updatePlotline(row);

  Future<void> updateScene(Scene row) => _db.updateScene(row);

  Future<void> updateVolume(Volume row) => _db.updateVolume(row);

  Future<int> upsertFact({
    int? id,
    required int projectId,
    required int entityId,
    required String factKey,
    String valueText = '',
    double? numericValue,
    int sinceChapter = 1,
    String note = '',
  }) =>
      _db.upsertFact(
          id: id,
          projectId: projectId,
          entityId: entityId,
          factKey: factKey,
          valueText: valueText,
          numericValue: numericValue,
          sinceChapter: sinceChapter,
          note: note);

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
  }) =>
      _db.upsertRelation(
          id: id,
          projectId: projectId,
          fromId: fromId,
          toId: toId,
          kind: kind,
          strength: strength,
          note: note,
          validFrom: validFrom,
          validTo: validTo);

  Future<List<ChapterVersion>> versionsOf(int chapterId) =>
      _db.versionsOf(chapterId);

  Future<List<VolumeCard>> volumeCardsOf(int projectId) =>
      _db.volumeCardsOf(projectId);

  Future<Volume?> volumeOf(int id) => _db.volumeOf(id);

  Future<List<Volume>> volumesOf(int projectId) => _db.volumesOf(projectId);

  Stream<List<Project>> watchProjects() => _db.watchProjects();
  Future<void> setReviewIssueStatus(int id, String status) =>
      _db.setReviewIssueStatus(id, status);
  Future<void> deleteVersion(int id) => _db.deleteVersion(id);
  Future<bool> reorderChapters(int projectId, List<int> orderedIds) =>
      _db.reorderChapters(projectId, orderedIds);
  Future<void> replaceChapterReviewIssues({
    required int projectId,
    required int chapterId,
    required List<AiFinding> findings,
  }) =>
      _db.replaceChapterReviewIssues(
          projectId: projectId, chapterId: chapterId, findings: findings);
  Future<void> deleteEntity(int id) => _db.deleteEntity(id);
  Future<void> deleteFact(int id) => _db.deleteFact(id);
  Future<void> deleteForeshadow(int id) => _db.deleteForeshadow(id);
  Future<void> replaceCandidates({
    required int projectId,
    required int chapterId,
    required List<ExtractionCandidateDraft> drafts,
  }) =>
      _db.replaceCandidates(
          projectId: projectId, chapterId: chapterId, drafts: drafts);
  Future<int> createProject({
    required String title,
    String genre = '',
    String synopsis = '',
    int wordGoal = 0,
  }) =>
      _db.createProject(
          title: title, genre: genre, synopsis: synopsis, wordGoal: wordGoal);
  Future<void> deleteProject(int id) => _db.deleteProject(id);
  Future<void> restoreProject(int id) => _db.restoreProject(id);
  Future<void> deletePlotline(int id) => _db.deletePlotline(id);
  Future<int> upsertBeat({
    int? id,
    required int plotlineId,
    required int projectId,
    required int chapterId,
    String label = '',
    String kind = 'beat',
  }) =>
      _db.upsertBeat(
          id: id,
          plotlineId: plotlineId,
          projectId: projectId,
          chapterId: chapterId,
          label: label,
          kind: kind);
  Future<void> deleteBeat(int id) => _db.deleteBeat(id);
  Future<int> distributeWordBudget(int projectId) =>
      _db.distributeWordBudget(projectId);
  Future<void> deleteOutline(int chapterId) => _db.deleteOutline(chapterId);
  Future<void> reorderScenes(int chapterId, List<int> orderedIds) =>
      _db.reorderScenes(chapterId, orderedIds);
  Future<void> deleteScene(int id) => _db.deleteScene(id);
  Future<void> setDailyGoal(int projectId, int goal) =>
      _db.setDailyGoal(projectId, goal);
  Future<void> deleteEvent(int id) => _db.deleteEvent(id);

  // ---- 导入编排（领域服务需要 AppDatabase 全量能力，UI 只认识仓储）----

  Future<bool> readPlaceholderChapters() =>
      book_outline_import.readPlaceholderChaptersSetting(_db);

  Future<void> writePlaceholderChapters(bool enabled) =>
      book_outline_import.writePlaceholderChaptersSetting(_db, enabled);

  Future<chapter_outline_import.OutlineImportPlan> planChapterImport({
    required int projectId,
    required OutlineParseResult parsed,
  }) async {
    final chapters = await _db.chaptersOf(projectId);
    return chapter_outline_import.planOutlineImport(
      chapters: chapters,
      parsed: parsed,
    );
  }

  Future<chapter_outline_import.OutlineImportOutcome> applyChapterImport({
    required int projectId,
    required chapter_outline_import.OutlineImportPlan plan,
    chapter_outline_import.OutlineFillMode mode =
        chapter_outline_import.OutlineFillMode.skipExisting,
    bool createMissingChapters = true,
  }) =>
      chapter_outline_import.applyOutlineImport(
        _db,
        projectId: projectId,
        plan: plan,
        mode: mode,
        createMissingChapters: createMissingChapters,
      );

  Future<book_outline_import.BookOutlineImportPlan> planBookImport({
    required int projectId,
    required BookOutlineParseResult result,
    bool importEntities = true,
  }) =>
      book_outline_import.planBookOutlineImport(
        _db,
        projectId: projectId,
        result: result,
        importEntities: importEntities,
      );

  Future<book_outline_import.BookOutlineImportOutcome> applyBookImport({
    required int projectId,
    required book_outline_import.BookOutlineImportPlan plan,
    chapter_outline_import.OutlineFillMode mode =
        chapter_outline_import.OutlineFillMode.skipExisting,
    bool importEntities = true,
    bool createPlaceholderChapters = false,
  }) =>
      book_outline_import.applyBookOutlineImport(
        _db,
        projectId: projectId,
        plan: plan,
        mode: mode,
        importEntities: importEntities,
        createPlaceholderChapters: createPlaceholderChapters,
      );

  // ---- 设置 / 维护 / 同步编排（设置页只依赖仓储）----

  SyncSettingsStore syncSettingsStore() => SyncSettingsStore(_db);

  Future<SyncOutcome> runSyncWith(
    SyncSettingsStore store, {
    Map<String, ConflictResolution>? resolutions,
  }) =>
      runSync(db: _db, store: store, resolutions: resolutions);

  Future<File> exportBackupToFile(String destPath) =>
      BackupService.exportBundle(db: _db, destPath: destPath);

  Future<bool> scheduleBackupImport(String path) async {
    final support = await BackupService.defaultSupportDirectory();
    return BackupService.scheduleImportForNextLaunch(path, support);
  }

  Future<void> reseedDemoData() async {
    await _db.removeSetting('demo.seeded');
    final projects = await _db.watchProjects().first;
    final deviceId = await _db.getSetting('sync.deviceId') ?? '';
    for (final project in projects) {
      if (project.title == DemoSeed.projectTitle) {
        // 重建示例 = 真的不要了，直接彻底删除
        await _db.purgeProject(project.id, deviceId: deviceId);
      }
    }
    await DemoSeed.ensure(_db);
  }

  Future<void> wipeAllProjects() async {
    final deviceId = await _db.getSetting('sync.deviceId') ?? '';
    final projects = await _db.allProjects();
    for (final project in projects) {
      await _db.purgeProject(project.id, deviceId: deviceId);
    }
    await _db.setSetting('demo.seeded', '1');
  }

  Future<LoreImportOutcome> importLoreDocument({
    required int projectId,
    required List<LoreEntry> entries,
    required List<LoreEntryRelation> relations,
    required String worldview,
  }) =>
      importLore(
        db: _db,
        projectId: projectId,
        entries: entries,
        relations: relations,
        worldview: worldview,
      );
}
