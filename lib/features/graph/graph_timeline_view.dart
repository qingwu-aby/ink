import 'package:flutter/material.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../data/db/app_database.dart';
import '../../domain/taxonomy.dart';
import '../../core/theme/entity_kind_visuals.dart';

/// 时间轴：上方是逐章提及密度，中间是实体 × 章节热力行，
/// 金色游标停在哪一章，就报那一章的在场人数与有效关系数。
class GraphTimelineView extends StatefulWidget {
  const GraphTimelineView({
    super.key,
    required this.chapters,
    required this.entities,
    required this.mentions,
    required this.relations,
    this.initialChapterIndex,
    this.onBackToGraph,
  });

  final List<Chapter> chapters;
  final List<Entity> entities;
  final List<Mention> mentions;
  final List<Relation> relations;
  final int? initialChapterIndex;
  final VoidCallback? onBackToGraph;

  @override
  State<GraphTimelineView> createState() => _GraphTimelineViewState();
}

class _GraphTimelineViewState extends State<GraphTimelineView> {
  int _cursor = 0;
  late List<List<int>> _matrix;
  List<Entity> _ordered = const [];
  List<int> _density = const [];
  int _maxDensity = 1;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialChapterIndex;
    if (widget.chapters.isNotEmpty && initial != null) {
      _cursor = initial.clamp(0, widget.chapters.length - 1);
    }
    _rebuild();
  }

  @override
  void didUpdateWidget(GraphTimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapters != widget.chapters ||
        oldWidget.entities != widget.entities ||
        oldWidget.mentions != widget.mentions) {
      _rebuild();
    }
  }

  void _rebuild() {
    final entities = [...widget.entities];
    final useCount = <int, int>{};
    for (final mention in widget.mentions) {
      useCount[mention.entityId] = (useCount[mention.entityId] ?? 0) + 1;
    }
    entities.sort((a, b) {
      final byCount = (useCount[b.id] ?? 0).compareTo(useCount[a.id] ?? 0);
      if (byCount != 0) return byCount;
      return b.importance.compareTo(a.importance);
    });
    _ordered = entities.take(40).toList();
    final indexOf = <int, List<int>>{
      for (var i = 0; i < _ordered.length; i++) _ordered[i].id: [i, 0],
    };

    _matrix = [
      for (var r = 0; r < _ordered.length; r++)
        List<int>.filled(widget.chapters.length, 0),
    ];
    _density = List<int>.filled(widget.chapters.length, 0);
    final chapterPos = <int, int>{
      for (var i = 0; i < widget.chapters.length; i++) widget.chapters[i].id: i,
    };
    for (final mention in widget.mentions) {
      final row = indexOf[mention.entityId];
      final column = chapterPos[mention.chapterId];
      if (row == null || column == null) continue;
      _matrix[row[0]][column] += 1;
      _density[column] += 1;
    }
    _maxDensity =
        _density.fold<int>(1, (max, value) => value > max ? value : max);
    _cursor = _cursor.clamp(
        0, widget.chapters.isEmpty ? 0 : widget.chapters.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final chapters = widget.chapters;
    if (chapters.isEmpty) {
      return const EmptyState(
        icon: Icons.timeline_outlined,
        title: '还没有章节',
        description: '时间轴要等正文有了章节才排得出来。',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const nameWidth = 92.0;
        final trackWidth =
            (constraints.maxWidth - nameWidth - 32).clamp(60.0, 2000.0);
        final cell = (trackWidth / chapters.length).clamp(2.0, 22.0);
        final rowHeight = 16.0;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: Row(
                children: [
                  Text(
                    '时间轴',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.texts.titleMedium?.color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '行 = 出场最多的 ${_ordered.length} 人 · 列 = 章节',
                      style: context.texts.labelSmall,
                    ),
                  ),
                  Text('${chapters.length} 章', style: context.texts.labelSmall),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(width: nameWidth),
                    for (var i = 0; i < chapters.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _cursor = i),
                        child: SizedBox(
                          width: cell,
                          height: 36,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: (cell - 1).clamp(1.5, 18.0),
                              height: 4 + 28 * (_density[i] / _maxDensity),
                              decoration: BoxDecoration(
                                color: i == _cursor
                                    ? Mo.gold
                                    : Mo.gold.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 26,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 5),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 12),
                  ),
                  child: Slider(
                    value: _cursor.toDouble(),
                    min: 0,
                    max: (chapters.length - 1).toDouble(),
                    divisions: chapters.length > 1 ? chapters.length - 1 : null,
                    onChanged: (value) =>
                        setState(() => _cursor = value.round()),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        for (var r = 0; r < _ordered.length; r++)
                          SizedBox(
                            height: rowHeight,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: nameWidth,
                                  child: Text(
                                    _ordered[r].name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: context.soft,
                                    ),
                                  ),
                                ),
                                for (var c = 0; c < chapters.length; c++)
                                  _cell(
                                    r,
                                    c,
                                    cell,
                                    dark,
                                    _ordered[r],
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    Positioned(
                      left: nameWidth + _cursor * cell,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: 1.5,
                          color: Mo.gold.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _TimelineInfoBar(
              chapter: chapters[_cursor],
              present: _presentAt(_cursor),
              relations: _relationsAt(_cursor),
              onBack: widget.onBackToGraph,
            ),
          ],
        );
      },
    );
  }

  Widget _cell(int row, int column, double width, bool dark, Entity entity) {
    final count = _matrix[row][column];
    final color = EntityKind.parse(entity.kind)
        .color(dark ? Brightness.dark : Brightness.light);
    final opacity =
        count == 0 ? 0.0 : (0.24 + count.clamp(1, 4) * 0.16).clamp(0.0, 0.9);
    return Container(
      width: width,
      height: 16,
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color:
            count == 0 ? Colors.transparent : color.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(1.5),
        border: column == _cursor
            ? Border.all(color: Mo.gold.withValues(alpha: 0.35), width: 0.6)
            : null,
      ),
    );
  }

  int _presentAt(int cursor) {
    var present = 0;
    for (final row in _matrix) {
      if (row[cursor] > 0) present++;
    }
    return present;
  }

  int _relationsAt(int cursor) {
    final chapterIndex = widget.chapters[cursor].index;
    var count = 0;
    for (final relation in widget.relations) {
      if (relation.validFrom > chapterIndex) continue;
      if (relation.validTo != null && relation.validTo! < chapterIndex) {
        continue;
      }
      count++;
    }
    return count;
  }
}

class _TimelineInfoBar extends StatelessWidget {
  const _TimelineInfoBar({
    required this.chapter,
    required this.present,
    required this.relations,
    required this.onBack,
  });

  final Chapter chapter;
  final int present;
  final int relations;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: Mo.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '第 ${chapter.index} 章',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Mo.gold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '在场 $present 人 · 有效关系 $relations 条',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall,
            ),
          ),
          if (onBack != null)
            TextButton(
              onPressed: onBack,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('回到关系网'),
            ),
        ],
      ),
    );
  }
}
