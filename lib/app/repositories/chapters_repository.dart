import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 章节聚合：正文/元数据、版本、提及与段落的索引与检索。
class ChaptersRepository extends _RepositoryBase {
  ChaptersRepository(super.db);

  Future<List<Chapter>> chaptersOf(int projectId) => db.chaptersOf(projectId);

  Future<Chapter?> getChapter(int id) => db.getChapter(id);

  Future<int> createChapter({
    required int projectId,
    required String title,
    String body = '',
    int? volumeId,
  }) =>
      db.createChapter(
          projectId: projectId, title: title, body: body, volumeId: volumeId);

  Future<int> nextChapterIndex(int projectId) =>
      db.nextChapterIndex(projectId);

  Future<bool> reorderChapters(int projectId, List<int> orderedIds) =>
      db.reorderChapters(projectId, orderedIds);

  Future<void> deleteChapter(int id) => db.deleteChapter(id);

  Future<void> saveChapterBody(int id, String body) =>
      db.saveChapterBody(id, body);

  Future<void> saveChapterContent({
    required int chapterId,
    required int projectId,
    required String body,
    List<MentionSpan>? mentions,
    bool reindex = true,
  }) =>
      db.saveChapterContent(
          chapterId: chapterId,
          projectId: projectId,
          body: body,
          mentions: mentions,
          reindex: reindex);

  Future<void> updateChapterMeta(
    int id, {
    String? title,
    String? status,
    String? note,
  }) =>
      db.updateChapterMeta(id, title: title, status: status, note: note);

  Future<List<ChapterVersion>> versionsOf(int chapterId) =>
      db.versionsOf(chapterId);

  Future<int> recordChapterVersion({
    required int chapterId,
    required int projectId,
    required String body,
    String source = 'manual',
    int keep = 30,
  }) =>
      db.recordChapterVersion(
          chapterId: chapterId,
          projectId: projectId,
          body: body,
          source: source,
          keep: keep);

  Future<void> deleteVersion(int id) => db.deleteVersion(id);

  Future<void> replaceMentions(int chapterId, List<MentionSpan> spans) =>
      db.replaceMentions(chapterId, spans);

  Future<void> reindexParagraphs({
    required int chapterId,
    required int projectId,
    required String body,
  }) =>
      db.reindexParagraphs(
          chapterId: chapterId, projectId: projectId, body: body);

  Future<List<Mention>> allMentions(int projectId) =>
      db.allMentions(projectId);

  Future<List<ParagraphHit>> searchParagraphs(
    int projectId,
    String query, {
    int? entityId,
    int limit = 200,
  }) =>
      db.searchParagraphs(projectId, query, entityId: entityId, limit: limit);

}
