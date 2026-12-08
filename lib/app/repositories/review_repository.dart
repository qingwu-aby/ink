import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 审稿问题聚合。
class ReviewRepository extends _RepositoryBase {
  ReviewRepository(super.db);

  Future<void> setReviewIssueStatus(int id, String status) =>
      db.setReviewIssueStatus(id, status);

  Future<void> replaceChapterReviewIssues({
    required int projectId,
    required int chapterId,
    required List<AiFinding> findings,
  }) =>
      db.replaceChapterReviewIssues(
          projectId: projectId, chapterId: chapterId, findings: findings);

}
