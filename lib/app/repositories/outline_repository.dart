import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 大纲聚合：章纲、总纲（BookPlan）与摘要回填。
class OutlineRepository extends _RepositoryBase {
  OutlineRepository(super.db);

  Future<ChapterOutline?> outlineOf(int chapterId) => db.outlineOf(chapterId);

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
      db.saveOutline(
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

  Future<List<ChapterOutlineCard>> outlineCardsOf(int projectId) =>
      db.outlineCardsOf(projectId);

  Future<void> deleteOutline(int chapterId) => db.deleteOutline(chapterId);

  Future<BookPlan?> bookPlanOf(int projectId) => db.bookPlanOf(projectId);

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
      db.saveBookPlan(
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

  Future<int> backfillSummaries(int projectId, {bool onlyEmpty = true}) =>
      db.backfillSummaries(projectId, onlyEmpty: onlyEmpty);

}
