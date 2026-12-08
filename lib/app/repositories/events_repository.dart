import '../../data/db/app_database.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 故事事件聚合。
class EventsRepository extends _RepositoryBase {
  EventsRepository(super.db);

  Future<int> createEvent({
    required int projectId,
    int? chapterId,
    required String title,
    String detail = '',
    List<String> participants = const [],
    String whenText = '',
    String kind = 'plot',
  }) =>
      db.createEvent(
          projectId: projectId,
          chapterId: chapterId,
          title: title,
          detail: detail,
          participants: participants,
          whenText: whenText,
          kind: kind);

  Future<void> updateEvent(StoryEvent row) => db.updateEvent(row);

  Future<void> deleteEvent(int id) => db.deleteEvent(id);

  // ---- 导入编排（领域服务需要 AppDatabase 全量能力，UI 只认识仓储）----

}
