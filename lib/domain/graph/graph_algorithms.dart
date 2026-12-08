/// 图上的轻量算法：连通分量、度数、邻接表、最短路、跳数。都不依赖 Flutter。
class GraphAlgorithms {
  /// 返回每个节点所属连通分量的编号（从 0 开始，按大小降序）。
  /// [neighbours] 是邻接表：节点下标 → 相邻节点下标列表。
  static List<int> components(List<List<int>> neighbours) {
    final n = neighbours.length;
    final label = List<int>.filled(n, -1);
    final groups = <List<int>>[];

    for (var start = 0; start < n; start++) {
      if (label[start] != -1) continue;
      final group = <int>[];
      final stack = <int>[start];
      label[start] = groups.length;
      while (stack.isNotEmpty) {
        final current = stack.removeLast();
        group.add(current);
        for (final next in neighbours[current]) {
          if (label[next] == -1) {
            label[next] = groups.length;
            stack.add(next);
          }
        }
      }
      groups.add(group);
    }

    // 把大分量排在前面，配色优先级更高
    final order = List<int>.generate(groups.length, (i) => i)
      ..sort((a, b) => groups[b].length.compareTo(groups[a].length));
    final remap = List<int>.filled(groups.length, 0);
    for (var i = 0; i < order.length; i++) {
      remap[order[i]] = i;
    }
    return [for (var i = 0; i < n; i++) remap[label[i]]];
  }

  /// 无向度数：每条边的两端各 +1；自环只算一次（它不产生新的邻居）；
  /// 越界或负数下标直接忽略，不抛异常。
  static List<int> degrees(int nodeCount, List<List<int>> edges) {
    final degree = List<int>.filled(nodeCount, 0);
    for (final e in edges) {
      final a = e[0];
      final b = e[1];
      final aInside = a >= 0 && a < nodeCount;
      final bInside = b >= 0 && b < nodeCount;
      if (aInside) degree[a]++;
      if (bInside && b != a) degree[b]++;
    }
    return degree;
  }

  /// 无向邻接表。重复边、自环都容错跳过。
  static List<List<int>> adjacency(int nodeCount, List<List<int>> edges) {
    final result = List<List<int>>.generate(nodeCount, (_) => <int>[]);
    for (final edge in edges) {
      final a = edge[0];
      final b = edge[1];
      if (a < 0 || b < 0 || a >= nodeCount || b >= nodeCount || a == b) {
        continue;
      }
      result[a].add(b);
      result[b].add(a);
    }
    return result;
  }

  /// 从 [start] 出发的 BFS 跳数：不可达为 -1，自身为 0。
  static List<int> hopDistances(List<List<int>> neighbours, int start) {
    final n = neighbours.length;
    final hops = List<int>.filled(n, -1);
    if (start < 0 || start >= n) return hops;
    hops[start] = 0;
    final queue = <int>[start];
    var head = 0;
    while (head < queue.length) {
      final current = queue[head++];
      for (final next in neighbours[current]) {
        if (hops[next] != -1) continue;
        hops[next] = hops[current] + 1;
        queue.add(next);
      }
    }
    return hops;
  }

  /// 无权图最短路径（BFS）；不可达返回 null，同点返回 [from]。
  static List<int>? shortestPath(
    List<List<int>> neighbours,
    int from,
    int to,
  ) {
    final n = neighbours.length;
    if (from < 0 || from >= n || to < 0 || to >= n) return null;
    if (from == to) return [from];
    final previous = List<int>.filled(n, -1);
    previous[from] = from;
    final queue = <int>[from];
    var head = 0;
    while (head < queue.length) {
      final current = queue[head++];
      for (final next in neighbours[current]) {
        if (previous[next] != -1) continue;
        previous[next] = current;
        if (next == to) {
          final path = <int>[to];
          var cursor = to;
          while (cursor != from) {
            cursor = previous[cursor];
            path.add(cursor);
          }
          return path.reversed.toList();
        }
        queue.add(next);
      }
    }
    return null;
  }
}

// ── 顶层速记：界面层不必再前缀类名 ──

List<int> components(List<List<int>> neighbours) =>
    GraphAlgorithms.components(neighbours);

List<int> degrees(int nodeCount, List<List<int>> edges) =>
    GraphAlgorithms.degrees(nodeCount, edges);

List<List<int>> adjacency(int nodeCount, List<List<int>> edges) =>
    GraphAlgorithms.adjacency(nodeCount, edges);

List<int> hopDistances(List<List<int>> neighbours, int start) =>
    GraphAlgorithms.hopDistances(neighbours, start);

List<int>? shortestPath(
  List<List<int>> neighbours,
  int from,
  int to,
) =>
    GraphAlgorithms.shortestPath(neighbours, from, to);
