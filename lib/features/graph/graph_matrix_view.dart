import 'package:flutter/material.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/graph/graph_clusters.dart';
import '../../domain/taxonomy.dart';
import 'graph_style.dart';
import '../../core/theme/entity_kind_visuals.dart';

/// 矩阵视图：行=列=同一批实体（按圈屿分组、出场降序），
/// 格子 = 两者之间的最强关系，颜色随关系家族、深浅随强度。
class GraphMatrixView extends StatefulWidget {
  const GraphMatrixView({
    super.key,
    required this.entities,
    required this.relations,
    this.onFocusEntity,
    this.initialEntityId,
  });

  final List<Entity> entities;
  final List<Relation> relations;
  final ValueChanged<int>? onFocusEntity;
  final int? initialEntityId;

  @override
  State<GraphMatrixView> createState() => _GraphMatrixViewState();
}

class _GraphMatrixViewState extends State<GraphMatrixView> {
  int? _rowId;
  int? _colId;

  List<Entity> _axis = const [];
  Map<int, Map<int, Relation>> _edges = const {};

  @override
  void initState() {
    super.initState();
    _rebuild();
  }

  @override
  void didUpdateWidget(GraphMatrixView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entities != widget.entities ||
        oldWidget.relations != widget.relations) {
      _rebuild();
    }
  }

  void _rebuild() {
    final ordered = <Entity>[];
    final seen = <int>{};
    for (final cluster in clusterEntities(
      entities: widget.entities,
      relations: widget.relations,
    )) {
      final members = [
        for (final entity in widget.entities)
          if (cluster.memberIds.contains(entity.id)) entity
      ]..sort((a, b) => b.importance.compareTo(a.importance));
      for (final entity in members) {
        if (seen.add(entity.id)) ordered.add(entity);
      }
    }
    for (final entity in widget.entities) {
      if (seen.add(entity.id)) ordered.add(entity);
    }
    _axis = ordered.take(48).toList();

    final edges = <int, Map<int, Relation>>{};
    for (final relation in widget.relations) {
      final from = relation.fromId;
      final to = relation.toId;
      edges.putIfAbsent(from, () => {});
      edges[from]![to] = _stronger(edges[from]![to], relation);
      edges.putIfAbsent(to, () => {});
      edges[to]![from] = _stronger(edges[to]![from], relation);
    }
    _edges = edges;

    final initial = widget.initialEntityId;
    if (initial != null && _rowId == null) {
      _rowId = initial;
    }
  }

  Relation _stronger(Relation? current, Relation next) {
    if (current == null) return next;
    return next.strength >= current.strength ? next : current;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_axis.isEmpty) {
      return const EmptyState(
        icon: Icons.grid_on_outlined,
        title: '还没有可以入表的实体',
        description: '先在正文里标出人名、地点或门派，矩阵会自动排好。',
      );
    }
    final cell = 21.0;
    final nameWidth = 96.0;
    const headerHeight = 92.0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Text(
                '矩阵',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.texts.titleMedium?.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '按圈屿分组 · 出场多的在前 · 最多 48 个',
                  style: context.texts.labelSmall,
                ),
              ),
              Text('${_axis.length} × ${_axis.length}',
                  style: context.texts.labelSmall),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: nameWidth,
                  child: Column(
                    children: [
                      SizedBox(height: headerHeight),
                      for (final entity in _axis)
                        _NameCell(
                          entity: entity,
                          dark: dark,
                          width: nameWidth,
                          height: cell + 1,
                          selected: _rowId == entity.id,
                          onTap: () => _select(entity.id, null),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      children: [
                        SizedBox(
                          height: headerHeight,
                          child: Row(
                            children: [
                              for (final entity in _axis)
                                _ColumnHeader(entity: entity, width: cell),
                            ],
                          ),
                        ),
                        for (final row in _axis)
                          Row(
                            children: [
                              for (final column in _axis)
                                _MatrixCell(
                                  row: row,
                                  column: column,
                                  relation: _edges[row.id]?[column.id],
                                  size: cell,
                                  dark: dark,
                                  colorblind: false,
                                  active: _rowId == row.id ||
                                      _colId == row.id ||
                                      _rowId == column.id ||
                                      _colId == column.id,
                                  selected: (_rowId == row.id &&
                                          _colId == column.id) ||
                                      (_rowId == column.id && _colId == row.id),
                                  onTap: () => _select(row.id, column.id),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _MatrixInfoBar(
          row: _find(_rowId),
          column: _find(_colId),
          relation: _relationOf(_rowId, _colId),
          onFocusEntity: widget.onFocusEntity,
        ),
      ],
    );
  }

  Relation? _relationOf(int? row, int? col) {
    if (row == null || col == null) return null;
    return _edges[row]?[col];
  }

  Entity? _find(int? id) {
    if (id == null) return null;
    for (final entity in _axis) {
      if (entity.id == id) return entity;
    }
    return null;
  }

  void _select(int rowId, int? columnId) {
    setState(() {
      if (columnId == null || _rowId == columnId) {
        _rowId = rowId;
        _colId = null;
      } else if (_colId == columnId && _rowId == rowId) {
        _rowId = null;
        _colId = null;
      } else {
        _rowId = rowId;
        _colId = columnId;
      }
    });
    widget.onFocusEntity?.call(rowId);
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({
    required this.entity,
    required this.dark,
    required this.width,
    required this.height,
    required this.selected,
    required this.onTap,
  });

  final Entity entity;
  final bool dark;
  final double width;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = EntityKind.parse(entity.kind)
        .color(dark ? Brightness.dark : Brightness.light);
    return InkWell(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.only(right: 6),
        alignment: Alignment.centerRight,
        decoration: selected
            ? BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(5),
              )
            : null,
        child: Text(
          entity.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 10,
            height: 1.2,
            color: selected ? color : context.soft,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.entity, required this.width});

  final Entity entity;
  final double width;

  @override
  Widget build(BuildContext context) {
    final chars = entity.name.replaceAll('·', '').split('');
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            chars.join('\n'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8.5,
              height: 1.35,
              color: context.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _MatrixCell extends StatelessWidget {
  const _MatrixCell({
    required this.row,
    required this.column,
    required this.relation,
    required this.size,
    required this.dark,
    required this.colorblind,
    required this.active,
    required this.selected,
    required this.onTap,
  });

  final Entity row;
  final Entity column;
  final Relation? relation;
  final double size;
  final bool dark;
  final bool colorblind;
  final bool active;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (row.id == column.id) {
      final color = EntityKind.parse(row.kind)
          .color(dark ? Brightness.dark : Brightness.light);
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
      );
    }

    Color background = Colors.transparent;
    if (relation != null) {
      final family = graphFamilyOf(relation!.kind);
      final base = graphFamilyColor(
        family,
        dark: dark,
        colorblind: colorblind,
      );
      background = base.withValues(
        alpha: 0.3 + relation!.strength.clamp(1, 5) * 0.11,
      );
    } else if (active) {
      background = context.sunken;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(0.5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(2.5),
          border: selected ? Border.all(color: Mo.gold, width: 1.6) : null,
        ),
      ),
    );
  }
}

class _MatrixInfoBar extends StatelessWidget {
  const _MatrixInfoBar({
    required this.row,
    required this.column,
    required this.relation,
    required this.onFocusEntity,
  });

  final Entity? row;
  final Entity? column;
  final Relation? relation;
  final ValueChanged<int>? onFocusEntity;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (row == null) {
      child = Text('点格子看两者的关系；再点一次取消', style: context.texts.labelSmall);
    } else if (column == null) {
      child = Row(
        children: [
          Expanded(
            child: Text(
              '已选「${row!.name}」——再点一个实体，看你们之间的关系',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall,
            ),
          ),
          if (onFocusEntity != null)
            TextButton(
              onPressed: () => onFocusEntity!(row!.id),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('聚焦'),
            ),
        ],
      );
    } else {
      final relation = this.relation;
      child = Row(
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(right: 7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: relation == null
                  ? context.muted
                  : graphFamilyColor(
                      graphFamilyOf(relation.kind),
                      dark: Theme.of(context).brightness == Brightness.dark,
                    ),
            ),
          ),
          Expanded(
            child: Text(
              relation == null
                  ? '${row!.name} × ${column!.name} · 暂无直接关系'
                  : '${row!.name} × ${column!.name} · ${relation.kind} · 强度 ${relation.strength} · 第 ${relation.validFrom}${relation.validTo == null ? ' 章起' : '–${relation.validTo} 章'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.border)),
      ),
      child: child,
    );
  }
}
