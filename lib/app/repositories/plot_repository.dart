import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 情节聚合：剧情线、节拍与场景编排。
class PlotRepository extends _RepositoryBase {
  PlotRepository(super.db);

  Future<int> createPlotline({
    required int projectId,
    required String title,
    String color = '',
  }) =>
      db.createPlotline(projectId: projectId, title: title, color: color);

  Future<void> updatePlotline(Plotline row) => db.updatePlotline(row);

  Future<void> deletePlotline(int id) => db.deletePlotline(id);

  Future<int> upsertBeat({
    int? id,
    required int plotlineId,
    required int projectId,
    required int chapterId,
    String label = '',
    String kind = 'beat',
  }) =>
      db.upsertBeat(
          id: id,
          plotlineId: plotlineId,
          projectId: projectId,
          chapterId: chapterId,
          label: label,
          kind: kind);

  Future<void> deleteBeat(int id) => db.deleteBeat(id);

  Future<List<Scene>> scenesOfChapter(int chapterId) =>
      db.scenesOfChapter(chapterId);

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
      db.createScene(
          projectId: projectId,
          chapterId: chapterId,
          title: title,
          goal: goal,
          conflict: conflict,
          outcome: outcome,
          pov: pov,
          note: note,
          status: status);

  Future<void> updateScene(Scene row) => db.updateScene(row);

  Future<void> deleteScene(int id) => db.deleteScene(id);

  Future<void> reorderScenes(int chapterId, List<int> orderedIds) =>
      db.reorderScenes(chapterId, orderedIds);

}
