import '../../data/db/app_database.dart';
import 'entity_matcher.dart';

/// 老库/同步导入后补建正文提及索引（一次性，之后随保存增量维护）。
///
/// 只补「一条提及都没有」的章：作者手动删过提及的章不硬塞回来。
/// [limit] 防止首次启动在大库上跑太久，下一次启动会从上次游标继续。
///
/// 放在 domain 而不是 AppDatabase 里：数据层不该反向依赖实体匹配器，
/// 否则 data ↔ domain 又绕成环。
Future<int> backfillMentions(AppDatabase db, {int limit = 500}) async {
  if (limit <= 0) return 0;
  final cursor = await db.mentionsBackfillCursor();
  final rows = await db.chaptersWithoutMentions(limit: limit, afterId: cursor);
  if (rows.isEmpty) return 0;

  final entitiesByProject = <int, List<Entity>>{};
  var done = 0;
  var lastId = cursor;
  for (final row in rows) {
    // 无论这一章是否能命中，都推进游标；否则无实体/无命中的章会在每次
    // 启动重复扫描，并在 limit 较小时把后面的章节挡住。
    if (row.id > lastId) lastId = row.id;
    if (row.body.trim().isEmpty) continue;

    var entities = entitiesByProject[row.projectId];
    if (entities == null) {
      entities = await db.entitiesOf(row.projectId);
      entitiesByProject[row.projectId] = entities;
    }
    if (entities.isEmpty) continue;

    final spans = EntityMatcher(entities).scan(row.body);
    if (spans.isEmpty) continue;
    await db.replaceMentions(row.id, spans);
    done++;
  }
  await db.setMentionsBackfillCursor(lastId);
  return done;
}
