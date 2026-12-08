import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/graph/graph_clusters.dart';

void main() {
  group('graph_clusters', () {
    test('空实体列表返回空', () {
      expect(clusterEntities(entities: const [], relations: const []), isEmpty);
    });

    test('链式关系聚成一圈，孤立实体单独成圈', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');

      final a = await db.createEntity(projectId: projectId, name: '甲');
      final b = await db.createEntity(projectId: projectId, name: '乙');
      final c = await db.createEntity(projectId: projectId, name: '丙');
      final d = await db.createEntity(projectId: projectId, name: '丁');
      await db.upsertRelation(projectId: projectId, fromId: a, toId: b);
      await db.upsertRelation(projectId: projectId, fromId: b, toId: c);

      final clusters = clusterEntities(
        entities: await db.entitiesOf(projectId),
        relations: await db.relationsOf(projectId),
      );
      expect(clusters.length, 2);

      final big = clusters.firstWhere((cluster) => cluster.size == 3);
      expect(big.memberIds.toSet(), {a, b, c});
      // 度数最高的节点做圈名来源：乙连接甲、丙。
      expect(big.hubId, b);
      expect(big.name, '乙');

      final single = clusters.firstWhere((cluster) => cluster.size == 1);
      expect(single.memberIds, [d]);
    });

    test('忽略指向不存在实体的悬空关系', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final projectId = await db.createProject(title: '书');

      final a = await db.createEntity(projectId: projectId, name: '甲');
      final b = await db.createEntity(projectId: projectId, name: '乙');
      await db.upsertRelation(projectId: projectId, fromId: a, toId: b);
      await db.upsertRelation(projectId: projectId, fromId: a, toId: 9999);

      final clusters = clusterEntities(
        entities: await db.entitiesOf(projectId),
        relations: await db.relationsOf(projectId),
      );
      expect(clusters.length, 1);
      expect(clusters.single.size, 2);
    });
  });
}
