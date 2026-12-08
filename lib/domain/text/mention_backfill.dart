import '../../data/db/app_database.dart';
import 'entity_matcher.dart';

/// 老库/同步导入后补建正文提及索引（一次性，之后随保存增量维护）。
///
/// 只补「一条提及都没有」的章：作者手动删过提及的章不硬塞回来。
/// [limit] 防止首次启动在大库上跑太久，下一次启动会接着补。
///
/// 放在 domain 而不是 AppDatabase 里：数据层不该反向依赖实体匹配器，
/// 否则 data ↔ domain 又绕成环。
Future<int> backfillMentions(AppDatabase db, {int limit = 500}) async {
  final rows = await db.chaptersWithoutMentions(limit: limit);
  if (rows.isEmpty) return 0;
  final entitiesByProject = <int, List<Entity>>{};
  var done = 0;
  for (final row in rows) {
    if (row.body.trim().isEmpty) continue;
    var entities = entitiesByProject[row.projectId];
    if (entities == null) {
      entities = await db.entitiesOf(row.projectId);
      entitiesByProject[row.projectId] = entities;
    }
    if (entities.isEmpty) continue;
    final spans = EntityMatcher(entities).scan(row.body);
    if (spans.isEmpty) continue;
    await db.transaction(() async => db.replaceMentions(row.id, spans));
    done++;
  }
  return done;
}
