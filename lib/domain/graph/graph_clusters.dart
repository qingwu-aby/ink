import '../../data/db/app_database.dart';
import 'graph_algorithms.dart';

/// 图谱上的一「圈」：无向连通分量。
///
/// 圈屿不是用户手建的分组，而是关系自然长出来的连通体——同一圈里的人
/// 在视觉上被一层浅色凸包圈住，读图时先看圈、再看人。纯逻辑，不依赖 Flutter。
class GraphCluster {
  const GraphCluster({
    required this.index,
    required this.name,
    required this.hubId,
    required this.memberIds,
  });

  /// 从 0 开始，按圈的大小降序编号（0 最大），配色按它取。
  final int index;

  /// 圈名：取圈里度数最高的实体名（最大的枢纽），方便一眼认出是谁的一脉。
  final String name;

  /// 枢纽实体 id（度数最高的成员）。
  final int hubId;

  final List<int> memberIds;

  int get size => memberIds.length;
}

/// 按关系把实体聚成圈屿。孤立实体各自成圈（size 1），由 UI 决定画不画。
List<GraphCluster> clusterEntities({
  required List<Entity> entities,
  required List<Relation> relations,
}) {
  if (entities.isEmpty) return const [];
  final indexOf = <int, int>{
    for (var i = 0; i < entities.length; i++) entities[i].id: i,
  };
  final edges = <List<int>>[];
  for (final relation in relations) {
    final a = indexOf[relation.fromId];
    final b = indexOf[relation.toId];
    if (a == null || b == null || a == b) continue;
    edges.add([a, b]);
  }
  final adjacency = GraphAlgorithms.adjacency(entities.length, edges);
  final labels = GraphAlgorithms.components(adjacency);
  final degrees = GraphAlgorithms.degrees(entities.length, edges);

  final groups = <int, List<int>>{};
  for (var i = 0; i < entities.length; i++) {
    groups.putIfAbsent(labels[i], () => <int>[]).add(i);
  }

  final clusters = <GraphCluster>[];
  for (final entry in groups.entries) {
    final members = entry.value;
    var hubIndex = members.first;
    var hubDegree = degrees[members.first];
    for (final index in members.skip(1)) {
      if (degrees[index] > hubDegree) {
        hubDegree = degrees[index];
        hubIndex = index;
      }
    }
    final hub = entities[hubIndex];
    clusters.add(GraphCluster(
      index: entry.key,
      name: hub.name,
      hubId: hub.id,
      memberIds: List<int>.unmodifiable(
        [for (final index in members) entities[index].id],
      ),
    ));
  }
  clusters.sort((a, b) {
    final bySize = b.size.compareTo(a.size);
    if (bySize != 0) return bySize;
    return a.name.compareTo(b.name);
  });
  // components() 已经按大小排过，但 sort 之后要保证 index 与列表顺序一致，
  // 否则配色会跟「第几大」错位。
  return List<GraphCluster>.unmodifiable([
    for (var i = 0; i < clusters.length; i++)
      GraphCluster(
        index: i,
        name: clusters[i].name,
        hubId: clusters[i].hubId,
        memberIds: clusters[i].memberIds,
      ),
  ]);
}
