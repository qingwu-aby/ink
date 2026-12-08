import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/graph/force_layout.dart';
import '../../domain/graph/graph_algorithms.dart';
import '../../domain/graph/graph_builder.dart';
import '../../domain/graph/graph_clusters.dart';
import '../../domain/graph/graph_insights.dart';
import '../../domain/taxonomy.dart';
import '../../providers.dart';
import '../entities/entity_sheet.dart';
import '../export/export_sheet.dart';
import '../relations/bulk_relation_sheet.dart';
import '../relations/relation_editor_sheet.dart';
import 'graph_info_panel.dart';
import 'graph_matrix_view.dart';
import 'graph_painter.dart';
import 'graph_style.dart';
import 'graph_timeline_view.dart';
import '../../core/theme/entity_kind_visuals.dart';

enum _GraphView { network, matrix, timeline }

class GraphScreen extends ConsumerStatefulWidget {
  const GraphScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends ConsumerState<GraphScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _frame;
  final _labels = LabelCache();

  ForceLayout? _layout;
  Map<int, Entity> _entities = const {};
  List<Relation> _relations = const [];
  List<Relation> _edgeRelations = const [];
  List<Mention> _mentions = const [];
  List<Chapter> _chapters = const [];
  Map<int, int> _mentionCounts = const {};
  List<GraphCluster> _clusters = const [];
  final _positions = <int, ({double x, double y, bool pinned})>{};

  _GraphView _view = _GraphView.network;
  final Set<String> _kindFilter = {};
  Set<int> _selection = {};
  List<int> _path = const [];
  bool _showClusters = true;
  bool _colorblind = false;

  double _scale = 1;
  Offset _offset = Offset.zero;
  double _startScale = 1;
  Offset _worldAnchor = Offset.zero;
  Size _canvasSize = Size.zero;

  int? _selected;
  int? _focus;
  int? _dragIndex;
  Offset? _downLocal;
  bool _fitted = false;
  String _signature = '';

  @override
  void initState() {
    super.initState();
    _frame = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_onTick);
  }

  @override
  void dispose() {
    _frame.dispose();
    super.dispose();
  }

  void _onTick() {
    final layout = _layout;
    if (layout == null) return;
    if (layout.isSettled) {
      if (_frame.isAnimating) _frame.stop();
      return;
    }
    // 每帧推两步：收敛快一倍，肉眼仍是渐进展开
    layout.step();
    layout.step();
  }

  void _restart() {
    if (!_frame.isAnimating) _frame.repeat();
  }

  /// 数据变化时同步布局；已有节点保留位置，避免每次编辑都整图乱跳。
  void _sync(
    List<Entity> entities,
    List<Relation> relations,
    List<Mention> mentions,
    List<Chapter> chapters,
    Map<int, int> mentionCounts,
  ) {
    final signature =
        '${entities.map((e) => '${e.id}:${e.name}:${e.kind}:${e.importance}:${e.status}').join(',')}|'
        '${relations.map((r) => '${r.id}:${r.fromId}:${r.toId}:${r.kind}:${r.strength}:${r.validFrom}:${r.validTo}').join(',')}|'
        '${mentions.length}:${chapters.length}';
    if (signature == _signature) return;
    _signature = signature;

    _entities = {for (final e in entities) e.id: e};
    _relations = relations;
    _mentions = mentions;
    _chapters = [...chapters]..sort((a, b) => a.index.compareTo(b.index));
    _mentionCounts = mentionCounts;

    final scene = buildGraphScene(entities, relations);
    _edgeRelations = scene.edgeRelations;
    final layout = scene.layout;
    layout.seed(spacing: 42);
    for (final node in layout.nodes) {
      final existing = _positions[node.id];
      if (existing != null) {
        node
          ..x = existing.x
          ..y = existing.y
          ..pinned = existing.pinned;
      } else {
        node.x += (layout.nodes.indexOf(node) % 7 - 3) * 26;
        node.y += (layout.nodes.indexOf(node) % 5 - 2) * 22;
      }
    }

    _layout = layout;
    _clusters = clusterEntities(entities: entities, relations: relations);
    if (_focus != null && !_entities.containsKey(_focus)) _focus = null;
    if (_selected != null && !_entities.containsKey(_selected))
      _selected = null;
    _selection = _selection.where(_entities.containsKey).toSet();
    _resolvePath();
    _labels.clear();
    _fitted = false;
    layout.kick(1);
    _restart();
  }

  void _rememberPositions() {
    final layout = _layout;
    if (layout == null) return;
    for (final node in layout.nodes) {
      _positions[node.id] = (x: node.x, y: node.y, pinned: node.pinned);
    }
  }

  void _fit(Size size) {
    final layout = _layout;
    if (layout == null || layout.nodes.isEmpty) return;
    final bounds = layout.bounds();
    const padding = 56.0;
    final scaleX =
        (size.width - padding) / (bounds.width == 0 ? 1 : bounds.width);
    final scaleY =
        (size.height - padding) / (bounds.height == 0 ? 1 : bounds.height);
    _scale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.25, 1.15);
    _offset = Offset(size.width / 2, size.height / 2) - bounds.center * _scale;
    _fitted = true;
  }

  int? _hitTest(Offset local) {
    final layout = _layout;
    if (layout == null) return null;
    final world = (local - _offset) / _scale;
    for (var i = layout.nodes.length - 1; i >= 0; i--) {
      final node = layout.nodes[i];
      final reach = node.radius + 8 / _scale;
      if ((Offset(node.x, node.y) - world).distance <= reach) return i;
    }
    return null;
  }

  List<Entity> get _entityList =>
      _entities.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  /// 聚焦时按跳数压暗无关实体。
  Map<int, int>? _hopMap() {
    final focus = _focus;
    if (focus == null) return null;
    final nodes = _entityList;
    final index = <int, int>{
      for (var i = 0; i < nodes.length; i++) nodes[i].id: i,
    };
    final start = index[focus];
    if (start == null) return null;
    final adjacency = _adjacency(nodes, index);
    final hops = hopDistances(adjacency, start);
    final result = <int, int>{};
    for (var i = 0; i < nodes.length; i++) {
      if (hops[i] >= 0) result[nodes[i].id] = hops[i];
    }
    return result;
  }

  List<List<int>> _adjacency(List<Entity> nodes, Map<int, int> index) {
    final edges = <List<int>>[];
    for (final relation in _relations) {
      final a = index[relation.fromId];
      final b = index[relation.toId];
      if (a == null || b == null || a == b) continue;
      edges.add([a, b]);
    }
    return adjacency(nodes.length, edges);
  }

  /// 多选正好两个点时，顺手算出它们之间的最短路。
  void _resolvePath() {
    if (_selection.length != 2) {
      _path = const [];
      return;
    }
    final nodes = _entityList;
    final index = <int, int>{
      for (var i = 0; i < nodes.length; i++) nodes[i].id: i,
    };
    final ids = _selection.toList();
    final a = index[ids[0]];
    final b = index[ids[1]];
    if (a == null || b == null) {
      _path = const [];
      return;
    }
    final route = shortestPath(_adjacency(nodes, index), a, b);
    _path = route == null
        ? const []
        : [for (final nodeIndex in route) nodes[nodeIndex].id];
  }

  void _showPathOrSnack() {
    if (_path.isNotEmpty) {
      final names = [
        for (final id in _path) _entities[id]?.name ?? '?',
      ];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('最短路径：${names.join(' → ')}')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('两人之间没有可以走通的关系路径')),
    );
  }

  GraphFocusInfo? _focusInfo() {
    final focus = _focus;
    if (focus == null) return null;
    final entity = _entities[focus];
    if (entity == null) return null;

    final perChapter = <int, int>{};
    int? firstChapterId;
    var mentionCount = 0;
    for (final mention in _mentions) {
      if (mention.entityId != focus) continue;
      mentionCount++;
      perChapter[mention.chapterId] = (perChapter[mention.chapterId] ?? 0) + 1;
    }
    for (final chapter in _chapters) {
      if (perChapter.containsKey(chapter.id)) {
        firstChapterId = chapter.id;
        break;
      }
    }

    final relations = <GraphFocusRelation>[];
    for (final relation in _relations) {
      final isFrom = relation.fromId == focus;
      final isTo = relation.toId == focus;
      if (!isFrom && !isTo) continue;
      final neighborId = isFrom ? relation.toId : relation.fromId;
      final neighbor = _entities[neighborId];
      if (neighbor == null) continue;
      relations.add(GraphFocusRelation(
        label: relation.kind,
        neighborId: neighborId,
        neighborName: neighbor.name,
        family: graphFamilyOf(relation.kind),
      ));
    }
    relations.sort((a, b) => a.label.compareTo(b.label));

    return GraphFocusInfo(
      entity: entity,
      mentionCount: mentionCount,
      activeChapters: perChapter.length,
      chapterCounts: [
        for (final chapter in _chapters) perChapter[chapter.id] ?? 0
      ],
      relations: relations,
      chapterIdOfMentions: firstChapterId,
    );
  }

  Future<void> _openBulkLink() async {
    final ids = _selection.toList();
    if (ids.length < 2) return;
    if (ids.length == 2) {
      await showRelationEditor(
        context,
        projectId: widget.projectId,
        fromId: ids[0],
        toId: ids[1],
      );
      if (mounted) setState(() => _selection.clear());
      return;
    }
    final created = await showBulkRelationSheet(
      context,
      projectId: widget.projectId,
      entityIds: ids,
      entities: _entities.values.toList(),
    );
    if (created == true && mounted) {
      setState(() => _selection.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已建立 ${ids.length - 1} 条关系')),
      );
    }
  }

  List<Chapter> get _sortedChapters => _chapters;

  void _openChapter(int chapterId) {
    context.push('/p/${widget.projectId}/chapter/$chapterId');
  }

  void _openEntity(int entityId) {
    showEntityPeek(context, projectId: widget.projectId, entityId: entityId);
  }

  void _focusEntity(int entityId) {
    setState(() {
      _focus = entityId;
      _selected = entityId;
      _selection = {};
      _path = const [];
    });
  }

  void _onInsight(GraphInsight insight) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final entities = [
          for (final id in insight.entityIds)
            if (_entities[id] != null) _entities[id]!,
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title,
                    style: Theme.of(sheetContext).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(insight.detail,
                    style: Theme.of(sheetContext).textTheme.bodyMedium),
                if (entities.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entity in entities)
                        ActionChip(
                          label: Text(entity.name),
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            _focusEntity(entity.id);
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLegend() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              GraphLegendBody(
                dark: dark,
                colorblind: _colorblind,
                onToggleColorblind: (value) {
                  Navigator.of(sheetContext).pop();
                  setState(() => _colorblind = value);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInsights(GraphInsightReport report) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              GraphInsightCard(
                insights: report,
                onTap: (insight) {
                  Navigator.of(sheetContext).pop();
                  _onInsight(insight);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEntityList() {
    final entities = _entities.values.toList()
      ..sort((a, b) => b.importance.compareTo(a.importance));
    final dark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '实体清单',
                        style: Theme.of(sheetContext).textTheme.titleMedium,
                      ),
                    ),
                    Text('${entities.length} 个',
                        style: context.texts.labelSmall),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: entities.length,
                  itemBuilder: (itemContext, index) {
                    final entity = entities[index];
                    return ListTile(
                      dense: true,
                      leading: KindPill(
                        kind: EntityKind.parse(entity.kind),
                        dense: true,
                      ),
                      title: Text(entity.name),
                      subtitle: Text(
                        '重要度 ${entity.importance} · 出场 ${_mentionCounts[entity.id] ?? 0} 次',
                        style: Theme.of(itemContext).textTheme.labelSmall,
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: context.muted,
                      ),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _focusEntity(entity.id);
                        showEntityPeek(
                          context,
                          projectId: widget.projectId,
                          entityId: entity.id,
                        );
                      },
                    );
                  },
                ),
              ),
              if (dark) const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final entities = ref.watch(entitiesProvider(widget.projectId)).value;
    final relations = ref.watch(relationsProvider(widget.projectId)).value;
    final mentions = ref.watch(mentionsProvider(widget.projectId)).value;
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value;
    final counts = ref.watch(mentionCountsProvider(widget.projectId)).value;

    if (entities != null && relations != null && counts != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _sync(
            entities,
            relations,
            mentions ?? const [],
            chapters ?? const [],
            counts,
          );
        }
      });
    }

    if (entities != null && entities.isEmpty) {
      return EmptyState(
        icon: Icons.hub_outlined,
        title: '图谱还是一片空白',
        description: '先去「实体」建几个人物，他们之间的关系会自动长成一张图。',
      );
    }

    final dark = Theme.of(context).brightness == Brightness.dark;
    final insights = buildGraphInsights(
      entities: _entities.values.toList(),
      relations: _relations,
      chapters: _sortedChapters,
      mentions: _mentions,
      mentionCounts: _mentionCounts,
    );
    final focusInfo = _focusInfo();
    final hopMap = _hopMap();

    return LayoutBuilder(
      builder: (context, constraints) {
        _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        if (!_fitted && _layout != null && _layout!.nodes.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_fitted) {
              setState(() {
                _fit(Size(constraints.maxWidth, constraints.maxHeight));
              });
            }
          });
        }

        final wide = constraints.maxWidth >= 980;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildCanvas(context, dark, wide: true, hopMap: hopMap),
              ),
              Container(width: 1, color: context.border),
              SizedBox(
                width: (constraints.maxWidth * 0.3).clamp(330.0, 400.0),
                child: ColoredBox(
                  color: context.surface,
                  child: GraphSidePanel(
                    title: project?.title ?? '未命名',
                    entityCount: _entities.length,
                    relationCount: _relations.length,
                    clusterCount: _clusters.length,
                    insights: insights,
                    focus: focusInfo,
                    onOpenEntity: _openEntity,
                    onFocusEntity: _focusEntity,
                    onOpenChapter: _openChapter,
                    onCloseFocus: () => setState(() {
                      _focus = null;
                      _selected = null;
                      _selection = {};
                      _path = const [];
                    }),
                    onInsight: _onInsight,
                    colorblind: _colorblind,
                    onToggleColorblind: (value) =>
                        setState(() => _colorblind = value),
                  ),
                ),
              ),
            ],
          );
        }

        return _buildCanvas(context, dark, wide: false, hopMap: hopMap);
      },
    );
  }

  Widget _buildCanvas(
    BuildContext context,
    bool dark, {
    required bool wide,
    required Map<int, int>? hopMap,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _canvasSize = size;

        if (_view == _GraphView.matrix) {
          return Stack(
            children: [
              Positioned.fill(
                child: GraphMatrixView(
                  entities: _entities.values.toList(),
                  relations: _relations,
                  onFocusEntity: _focusEntity,
                ),
              ),
              Positioned(
                  left: 12, right: 12, top: 10, child: _modeBar(context, wide)),
            ],
          );
        }
        if (_view == _GraphView.timeline) {
          return Stack(
            children: [
              Positioned.fill(
                child: GraphTimelineView(
                  chapters: _sortedChapters,
                  entities: _entities.values.toList(),
                  mentions: _mentions,
                  relations: _relations,
                  onBackToGraph: () =>
                      setState(() => _view = _GraphView.network),
                ),
              ),
              Positioned(
                  left: 12, right: 12, top: 10, child: _modeBar(context, wide)),
            ],
          );
        }

        final layout = _layout;
        final focusInfo = _focusInfo();
        final insights = buildGraphInsights(
          entities: _entities.values.toList(),
          relations: _relations,
          chapters: _sortedChapters,
          mentions: _mentions,
          mentionCounts: _mentionCounts,
        );

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: (details) {
                  _startScale = _scale;
                  _worldAnchor = (details.localFocalPoint - _offset) / _scale;
                  _dragIndex = _hitTest(details.localFocalPoint);
                  _downLocal = details.localFocalPoint;
                  if (_dragIndex != null) {
                    _layout!.nodes[_dragIndex!].pinned = true;
                    setState(() {
                      _focus = _layout!.nodes[_dragIndex!].id;
                      _selected = _layout!.nodes[_dragIndex!].id;
                    });
                  }
                },
                onScaleUpdate: (details) {
                  final layout = _layout;
                  if (layout == null) return;
                  if (_dragIndex != null && details.pointerCount == 1) {
                    final down = _downLocal;
                    // 一个极小的位移阈值：手指按着不动时不算「拖动节点」
                    if (down != null &&
                        (details.localFocalPoint - down).distance < 8) {
                      return;
                    }
                    final node = layout.nodes[_dragIndex!];
                    final world = (details.localFocalPoint - _offset) / _scale;
                    node
                      ..x = world.dx
                      ..y = world.dy
                      ..pinned = true;
                    layout.kick(0.4);
                    _restart();
                    return;
                  }
                  if (details.pointerCount == 1 && _dragIndex == null) {
                    _offset += details.focalPointDelta;
                    setState(() {});
                    return;
                  }
                  final next = (_startScale * details.scale).clamp(0.25, 3.0);
                  _scale = next;
                  _offset = details.localFocalPoint - _worldAnchor * _scale;
                  setState(() {});
                },
                onScaleEnd: (_) {
                  if (_dragIndex != null) {
                    _rememberPositions();
                    setState(() => _dragIndex = null);
                  }
                  _dragIndex = null;
                  _downLocal = null;
                },
                onLongPressStart: (details) {
                  final index = _hitTest(details.localPosition);
                  if (index == null) return;
                  final id = _layout!.nodes[index].id;
                  setState(() {
                    _selection.add(id);
                    _selected = id;
                    _focus = id;
                    _resolvePath();
                  });
                  HapticFeedback.selectionClick();
                },
                onTapUp: (details) {
                  final index = _hitTest(details.localPosition);
                  if (index == null) {
                    setState(() {
                      _selection = {};
                      _selected = null;
                      _focus = null;
                      _path = const [];
                    });
                    return;
                  }
                  final id = _layout!.nodes[index].id;
                  if (_selection.isNotEmpty) {
                    setState(() {
                      if (!_selection.remove(id)) _selection.add(id);
                      _selected = id;
                      _resolvePath();
                    });
                    return;
                  }
                  setState(() {
                    _selected = id;
                    _focus = id;
                  });
                  showEntityPeek(context,
                      projectId: widget.projectId, entityId: id);
                },
                child: CustomPaint(
                  size: size,
                  painter: GraphPainter(
                    layout:
                        layout ?? ForceLayout(nodes: const [], edges: const []),
                    entityById: _entities,
                    relationLabel: (i) => i < _edgeRelations.length
                        ? _edgeRelations[i].kind
                        : 'other',
                    scale: _scale,
                    offset: _offset,
                    dark: dark,
                    selectedId: _selected,
                    focusId: _focus,
                    mentionCounts: _mentionCounts,
                    highlightKinds: _kindFilter,
                    labelCache: _labels,
                    selection: _selection,
                    pathIds: _path,
                    clusters: _clusters,
                    hopMap: hopMap,
                    colorblind: _colorblind,
                    showClusters: _showClusters,
                    repaint: _frame,
                  ),
                ),
              ),
            ),
            if (layout == null)
              const Positioned.fill(
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            Positioned(
              left: 12,
              right: 12,
              top: 10,
              child: _selection.isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _toolbar(context, wide: wide),
                        if (wide && _view == _GraphView.network) ...[
                          const SizedBox(height: 6),
                          _kindBar(context),
                        ],
                      ],
                    )
                  : _SelectionBar(
                      count: _selection.length,
                      names: [
                        for (final id in _selection) _entities[id]?.name ?? '?',
                      ],
                      onCancel: () => setState(() {
                        _selection = {};
                        _path = const [];
                      }),
                      onClear: () => setState(() {
                        _selection = {};
                        _path = const [];
                      }),
                      onPath: _selection.length == 2 ? _showPathOrSnack : null,
                      onLink: _selection.length < 2 ? null : _openBulkLink,
                    ),
            ),
            if (_path.isNotEmpty)
              Positioned(
                left: 12,
                right: 12,
                bottom: wide ? 14 : 240,
                child: Center(
                  child: _PathChip(
                    names: [for (final id in _path) _entities[id]?.name ?? '?'],
                    onClear: () => setState(() {
                      _path = const [];
                      _selection = {};
                    }),
                  ),
                ),
              ),
            if (!wide && focusInfo != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 310),
                  child: SingleChildScrollView(
                    child: GraphFocusCard(
                      info: focusInfo,
                      dark: dark,
                      compact: true,
                      onClose: () => setState(() {
                        _focus = null;
                        _selected = null;
                        _selection = {};
                        _path = const [];
                      }),
                      onOpenEntity: _openEntity,
                      onFocusEntity: _focusEntity,
                      onOpenChapter: _openChapter,
                    ),
                  ),
                ),
              )
            else if (!wide && _selection.isEmpty)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _HintBar(
                  entityCount: _entities.length,
                  relationCount: _relations.length,
                  alertCount: insights.alertCount,
                  onInsight: insights.items.isEmpty
                      ? null
                      : () => _showInsights(insights),
                ),
              ),
            Positioned(
              right: 12,
              bottom: wide ? 14 : (_focus == null ? 64 : 330),
              child: _Controls(
                onFit: () => setState(() => _fit(_canvasSize)),
                onRelayout: () {
                  _positions.clear();
                  _signature = '';
                  setState(() {
                    _selected = null;
                    _focus = null;
                    _selection = {};
                    _path = const [];
                    _fitted = false;
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _modeBar(BuildContext context, bool wide) {
    return Row(
      children: [
        _ViewSwitch(
          view: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _CompactViewTag(view: _view),
          ),
        ),
        _toggleIcon(
          context,
          icon: Icons.blur_circular_outlined,
          tooltip: '圈屿',
          active: _showClusters,
          onTap: () => setState(() => _showClusters = !_showClusters),
          hide: !wide,
        ),
        _toggleIcon(
          context,
          icon: Icons.visibility_off_outlined,
          tooltip: '色弱友好配色',
          active: _colorblind,
          onTap: () => setState(() => _colorblind = !_colorblind),
          hide: !wide,
        ),
        IconButton(
          tooltip: '图例',
          visualDensity: VisualDensity.compact,
          onPressed: _showLegend,
          icon: const Icon(Icons.help_outline, size: 18),
        ),
        IconButton(
          tooltip: '导出',
          visualDensity: VisualDensity.compact,
          onPressed: () =>
              showExportSheet(context, projectId: widget.projectId),
          icon: const Icon(Icons.ios_share_outlined, size: 18),
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context, {required bool wide}) {
    final insights = buildGraphInsights(
      entities: _entities.values.toList(),
      relations: _relations,
      chapters: _sortedChapters,
      mentions: _mentions,
      mentionCounts: _mentionCounts,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          _ViewSwitch(
            view: _view,
            onChanged: (view) => setState(() => _view = view),
            compact: !wide,
          ),
          const Spacer(),
          if (wide) ...[
            _toggleIcon(
              context,
              icon: Icons.blur_circular_outlined,
              tooltip: _showClusters ? '圈屿：开' : '圈屿：关',
              active: _showClusters,
              onTap: () => setState(() => _showClusters = !_showClusters),
            ),
            _toggleIcon(
              context,
              icon: Icons.visibility_off_outlined,
              tooltip: _colorblind ? '色弱配色：开' : '色弱配色：关',
              active: _colorblind,
              onTap: () => setState(() => _colorblind = !_colorblind),
            ),
          ],
          IconButton(
            tooltip: '图例',
            visualDensity: VisualDensity.compact,
            onPressed: _showLegend,
            icon: const Icon(Icons.help_outline, size: 19),
          ),
          IconButton(
            tooltip: '实体清单',
            visualDensity: VisualDensity.compact,
            onPressed: _showEntityList,
            icon: const Icon(Icons.format_list_bulleted, size: 19),
          ),
          IconButton(
            tooltip: '图谱体检',
            visualDensity: VisualDensity.compact,
            onPressed: () => _showInsights(insights),
            icon: Badge(
              isLabelVisible: insights.alertCount > 0,
              label: Text('${insights.alertCount}'),
              child: const Icon(Icons.monitor_heart_outlined, size: 19),
            ),
          ),
          IconButton(
            tooltip: '导出',
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                showExportSheet(context, projectId: widget.projectId),
            icon: const Icon(Icons.ios_share_outlined, size: 19),
          ),
        ],
      ),
    );
  }

  Widget _kindBar(BuildContext context) {
    final counts = <String, int>{};
    for (final entity in _entities.values) {
      counts[entity.kind] = (counts[entity.kind] ?? 0) + 1;
    }
    final kinds =
        EntityKind.values.where((kind) => (counts[kind.key] ?? 0) > 0).toList();
    final brightness = Theme.of(context).brightness;
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kinds.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final kind = kinds[index];
          final active = _kindFilter.contains(kind.key);
          final color = kind.color(brightness);
          return GestureDetector(
            onTap: () => setState(() {
              if (!_kindFilter.remove(kind.key)) _kindFilter.add(kind.key);
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: active
                    ? color.withValues(alpha: 0.16)
                    : context.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: active ? color.withValues(alpha: 0.5) : context.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(kind.icon,
                      size: 12.5, color: active ? color : context.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${kind.label} ${counts[kind.key]}',
                    style: TextStyle(
                      fontSize: 11,
                      color: active ? color : context.soft,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _toggleIcon(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required bool active,
    required VoidCallback onTap,
    bool hide = false,
  }) {
    if (hide) return const SizedBox.shrink();
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 19,
        color: active ? Theme.of(context).colorScheme.primary : context.muted,
      ),
    );
  }
}

class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({
    required this.view,
    required this.onChanged,
    this.compact = false,
  });

  final _GraphView view;
  final ValueChanged<_GraphView> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const labels = {
      _GraphView.network: '关系网',
      _GraphView.matrix: '矩阵',
      _GraphView.timeline: '时间轴',
    };
    const icons = {
      _GraphView.network: Icons.hub_outlined,
      _GraphView.matrix: Icons.grid_on_outlined,
      _GraphView.timeline: Icons.timeline_outlined,
    };
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final value in _GraphView.values)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onChanged(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 7 : 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: view == value ? context.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      view == value ? Border.all(color: context.border) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      icons[value],
                      size: 13,
                      color: view == value
                          ? context.texts.bodyMedium?.color
                          : context.muted,
                    ),
                    if (!compact || view == value) ...[
                      const SizedBox(width: 4),
                      Text(
                        labels[value]!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              view == value ? FontWeight.w600 : FontWeight.w400,
                          color: view == value
                              ? context.texts.bodyMedium?.color
                              : context.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompactViewTag extends StatelessWidget {
  const _CompactViewTag({required this.view});

  final _GraphView view;

  @override
  Widget build(BuildContext context) {
    final text = switch (view) {
      _GraphView.network => '拖拽移动 · 单击聚焦 · 长按多选',
      _GraphView.matrix => '按圈屿分组 · 点格子看关系',
      _GraphView.timeline => '拖动游标看每一章在场的人',
    };
    return Text(text, style: context.texts.labelSmall, maxLines: 1);
  }
}

class _PathChip extends StatelessWidget {
  const _PathChip({required this.names, required this.onClear});

  final List<String> names;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: Mo.gold.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: Mo.gold.withValues(alpha: 0.12),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.route_outlined, size: 15, color: Mo.gold),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '最短路径（${names.length - 1} 跳）：${names.join(' → ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: Mo.gold),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onClear,
            icon: Icon(Icons.close, size: 15, color: context.muted),
          ),
        ],
      ),
    );
  }
}

class _HintBar extends StatelessWidget {
  const _HintBar({
    required this.entityCount,
    required this.relationCount,
    required this.alertCount,
    required this.onInsight,
  });

  final int entityCount;
  final int relationCount;
  final int alertCount;
  final VoidCallback? onInsight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$entityCount 个实体 · $relationCount 条关系',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall,
            ),
          ),
          if (alertCount > 0)
            TextButton(
              onPressed: onInsight,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 28),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text('$alertCount 条体检异常'),
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.onFit, required this.onRelayout});

  final VoidCallback onFit;
  final VoidCallback onRelayout;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.border),
      ),
      padding: const EdgeInsets.all(2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '适应窗口',
            onPressed: onFit,
            icon: const Icon(Icons.fit_screen_outlined, size: 19),
          ),
          IconButton(
            tooltip: '重新排布',
            onPressed: onRelayout,
            icon: const Icon(Icons.scatter_plot_outlined, size: 19),
          ),
        ],
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.names,
    required this.onCancel,
    required this.onClear,
    required this.onPath,
    required this.onLink,
  });

  final int count;
  final List<String> names;
  final VoidCallback onCancel;
  final VoidCallback onClear;
  final VoidCallback? onPath;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('已选 $count', style: context.texts.titleMedium),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  names.isEmpty ? '点节点加入选择' : names.join('、'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall,
                ),
              ),
              IconButton(
                onPressed: onCancel,
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
                tooltip: '退出多选',
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              TextButton(onPressed: onClear, child: const Text('清空')),
              const SizedBox(width: 6),
              if (count == 2)
                TextButton(
                  onPressed: onPath,
                  child: const Text('看路径'),
                ),
              const Spacer(),
              FilledButton(
                onPressed: onLink,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 34)),
                child: Text(count == 2 ? '建立关系' : '批量建边'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
