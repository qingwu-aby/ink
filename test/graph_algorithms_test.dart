import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/domain/graph/graph_algorithms.dart';

// 这些算法直接决定「圈屿怎么分、聚焦时谁被压暗、两个实体之间有没有路」。
// 边界条件（自环、越界、不可达）比正常路径更容易错，所以逐条测。

List<List<int>> adjacency(List<List<int>> edges, int nodeCount) =>
    GraphAlgorithms.adjacency(nodeCount, edges);

void main() {
  group('components 连通分量', () {
    test('两团各成一体，同团同号、异团异号', () {
      final labels = GraphAlgorithms.components(
        adjacency([
          [0, 1],
          [2, 3],
        ], 4),
      );
      expect(labels[0], labels[1]);
      expect(labels[2], labels[3]);
      expect(labels[0], isNot(labels[2]));
    });

    test('大分量编号在前', () {
      final labels = GraphAlgorithms.components(
        adjacency([
          [0, 1],
          [1, 2],
          [3, 4],
        ], 5),
      );
      // {0,1,2} 大小 3 应拿到 0；{3,4} 拿到 1
      expect(labels[0], 0);
      expect(labels[3], 1);
    });

    test('孤点单独成岛，编号最大', () {
      final labels = GraphAlgorithms.components(
        adjacency([
          [0, 1],
        ], 3),
      );
      expect(labels[2], 1);
      expect(labels[2], isNot(labels[0]));
    });

    test('空图不崩', () {
      expect(GraphAlgorithms.components(const []), isEmpty);
    });
  });

  group('degrees 度数', () {
    test('无向边两端各 +1，自环也算一次', () {
      final degrees = GraphAlgorithms.degrees(3, [
        [0, 1],
        [1, 2],
        [2, 2],
      ]);
      expect(degrees, [1, 2, 2]);
    });

    test('越界下标忽略而不是抛异常', () {
      final degrees = GraphAlgorithms.degrees(2, [
        [0, 9],
        [5, 1],
      ]);
      expect(degrees, [1, 1]);
    });
  });

  group('adjacency 邻接表', () {
    test('无向、对称；自环与越界边被跳过', () {
      final adjacency = GraphAlgorithms.adjacency(3, [
        [0, 1],
        [2, 2],
        [0, 7],
        [-1, 2],
      ]);
      expect(adjacency[0], contains(1));
      expect(adjacency[1], contains(0));
      expect(adjacency[2], isEmpty);
    });

    test('重复边会重复出现（调用方只在意可达性）', () {
      final adjacency = GraphAlgorithms.adjacency(2, [
        [0, 1],
        [1, 0],
      ]);
      expect(adjacency[0].where((node) => node == 1).length, 2);
      expect(adjacency[1].where((node) => node == 0).length, 2);
    });
  });

  group('hopDistances 跳数', () {
    test('链式距离逐跳 +1，自身为 0', () {
      final hops = GraphAlgorithms.hopDistances(
        adjacency([
          [0, 1],
          [1, 2],
          [2, 3],
        ], 4),
        0,
      );
      expect(hops, [0, 1, 2, 3]);
    });

    test('不可达为 -1；起点越界全 -1', () {
      final graph = adjacency([
        [0, 1],
        [2, 3],
      ], 4);
      final hops = GraphAlgorithms.hopDistances(graph, 2);
      expect(hops[0], -1);
      expect(hops[2], 0);
      expect(hops[3], 1);

      final none = GraphAlgorithms.hopDistances(graph, 99);
      expect(none.every((hop) => hop == -1), isTrue);
      expect(none.length, 4);
    });
  });

  group('shortestPath 最短路', () {
    test('链式路径按经过顺序返回', () {
      final path = GraphAlgorithms.shortestPath(
        adjacency([
          [0, 1],
          [1, 2],
          [2, 3],
        ], 4),
        0,
        3,
      );
      expect(path, [0, 1, 2, 3]);
    });

    test('绕路时取更短的一边，而不是先搜到的那条', () {
      // 0-1-3（2 跳）比 0-2-2x 更短
      final path = GraphAlgorithms.shortestPath(
        adjacency([
          [0, 1],
          [1, 3],
          [0, 2],
          [2, 3],
        ], 4),
        0,
        3,
      );
      expect(path!.length, 3);
      expect(path.first, 0);
      expect(path.last, 3);
    });

    test('断开返回 null；同点返回 [from]；越界返回 null', () {
      final graph = adjacency([
        [0, 1],
        [2, 3],
      ], 4);
      expect(GraphAlgorithms.shortestPath(graph, 0, 3), isNull);
      expect(GraphAlgorithms.shortestPath(graph, 1, 1), [1]);
      expect(GraphAlgorithms.shortestPath(graph, 0, 9), isNull);
    });
  });
}
