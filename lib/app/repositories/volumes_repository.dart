import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 卷聚合：卷的增删改、排序、章归属、卷摘要回填。
class VolumesRepository extends _RepositoryBase {
  VolumesRepository(super.db);

  Future<List<Volume>> volumesOf(int projectId) => db.volumesOf(projectId);

  Future<Volume?> volumeOf(int id) => db.volumeOf(id);

  Future<List<VolumeCard>> volumeCardsOf(int projectId) =>
      db.volumeCardsOf(projectId);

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
      db.createVolume(
          projectId: projectId,
          title: title,
          goal: goal,
          summary: summary,
          wordBudget: wordBudget,
          expectedChaptersMin: expectedChaptersMin,
          expectedChaptersMax: expectedChaptersMax,
          realmSpan: realmSpan,
          index: index);

  Future<void> updateVolume(Volume row) => db.updateVolume(row);

  Future<void> deleteVolume(int id) => db.deleteVolume(id);

  Future<void> reorderVolumes(int projectId, List<int> orderedIds) =>
      db.reorderVolumes(projectId, orderedIds);

  Future<void> assignChaptersToVolume({
    required int projectId,
    required List<int> chapterIds,
    int? volumeId,
  }) =>
      db.assignChaptersToVolume(
          projectId: projectId, chapterIds: chapterIds, volumeId: volumeId);

  Future<int> backfillVolumeSummaries(int projectId, {bool onlyEmpty = true}) =>
      db.backfillVolumeSummaries(projectId, onlyEmpty: onlyEmpty);

  Future<int> distributeWordBudget(int projectId) =>
      db.distributeWordBudget(projectId);

}
