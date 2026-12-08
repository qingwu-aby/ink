import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';

// ───────────────────────── 纯逻辑（供 test/outline_helpers_test.dart 直接调用） ─────────────────────────

/// 节拍类型只有四档：推进主线、反转、揭露、收束。
/// 用固定字典而不是自由文本，是为了让矩阵上的色点有稳定含义——
/// 一列扫下来就能看出这段剧情「推进多、反转少」还是「揭露扎堆」。
const Map<String, String> beatKindLabels = {
  'beat': '推进',
  'twist': '反转',
  'reveal': '揭露',
  'resolved': '收束',
};

const List<String> beatKinds = ['beat', 'twist', 'reveal', 'resolved'];

String beatKindLabel(String kind) => beatKindLabels[kind] ?? '推进';

/// 情节线颜色是库里的自由文本，坏值不能把界面搞崩：
/// 解析失败就按行序号落到内置色板，至少保证矩阵还能读。
const List<String> plotlineColorHexes = [
  '#37596B',
  '#B03A2E',
  '#3F7A6E',
  '#A8792B',
  '#7A4E6E',
  '#6B665C',
];

Color? parsePlotlineColor(String raw) {
  var text = raw.trim();
  if (text.startsWith('#')) text = text.substring(1);
  if (text.length == 6) text = 'FF$text';
  if (text.length != 8) return null;
  final value = int.tryParse(text, radix: 16);
  return value == null ? null : Color(value);
}

Color plotlineColor(String raw, int index, Brightness brightness) {
  final parsed = parsePlotlineColor(raw) ??
      parsePlotlineColor(
          plotlineColorHexes[index % plotlineColorHexes.length])!;
  return brightness == Brightness.dark
      ? Color.lerp(parsed, Colors.white, 0.3)!
      : parsed;
}

Color beatKindColor(String kind, Brightness brightness) {
  final base = switch (kind) {
    'twist' => Mo.vermilion,
    'reveal' => Mo.plum,
    'resolved' => Mo.jade,
    _ => Mo.indigo,
  };
  return brightness == Brightness.dark
      ? Color.lerp(base, Colors.white, 0.3)!
      : base;
}

/// 矩阵的一行：一条情节线 + 它对每一章的那个格子（可能没节拍）。
class BeatMatrixRow {
  const BeatMatrixRow({required this.plotline, required this.cells});

  final Plotline plotline;

  /// 与传入 chapters 的排序一一对齐；null 表示这一格还没排节拍。
  final List<PlotlineBeat?> cells;
}

/// 把「节拍列表」投影成「情节线 × 章节」的对齐矩阵。
/// 列序必须跟着章节 index 走（而不是 chapters 的到达顺序），
/// 否则章节一排序，矩阵列就会错位——这是这个函数存在的唯一理由。
List<BeatMatrixRow> buildBeatMatrix({
  required List<Plotline> plotlines,
  required List<Chapter> chapters,
  required List<PlotlineBeat> beats,
}) {
  final byCell = <String, PlotlineBeat>{};
  for (final beat in beats) {
    byCell.putIfAbsent('${beat.plotlineId}/${beat.chapterId}', () => beat);
  }
  final orderedChapters = [...chapters]
    ..sort((a, b) => a.index.compareTo(b.index));
  final orderedPlotlines = [...plotlines]..sort((a, b) {
      final bySort = a.sort.compareTo(b.sort);
      return bySort != 0 ? bySort : a.id.compareTo(b.id);
    });
  return [
    for (final plotline in orderedPlotlines)
      BeatMatrixRow(
        plotline: plotline,
        cells: [
          for (final chapter in orderedChapters)
            byCell['${plotline.id}/${chapter.id}'],
        ],
      ),
  ];
}

/// 一个节拍都没有的章。矩阵用高亮列标出来，
/// 因为「某几章只写景物、不推线」是长篇最常见的中段塌陷。
Set<int> chaptersWithoutBeats(
    List<Chapter> chapters, List<PlotlineBeat> beats) {
  final touched = {for (final beat in beats) beat.chapterId};
  return {
    for (final chapter in chapters)
      if (!touched.contains(chapter.id)) chapter.id,
  };
}

/// 有节拍的章占比（0~1）。顶部用它给一个「主线密度」的总览数字。
double beatDensity(List<Chapter> chapters, List<PlotlineBeat> beats) {
  if (chapters.isEmpty) return 0;
  final touched = {for (final beat in beats) beat.chapterId};
  final covered =
      chapters.where((chapter) => touched.contains(chapter.id)).length;
  return covered / chapters.length;
}

// ───────────────────────────────────── 页面 ─────────────────────────────────────

/// 情节线 × 章节矩阵：行是线、列是章，一格一个节拍。
/// 之所以做成矩阵而不是每条线一个列表，是为了同时看见「横向密度」
/// （某一章是不是全程没推线）和「纵向节奏」（一条线是不是断了几章没戏）。
class BeatMatrixScreen extends ConsumerStatefulWidget {
  const BeatMatrixScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<BeatMatrixScreen> createState() => _BeatMatrixScreenState();
}

class _BeatMatrixScreenState extends ConsumerState<BeatMatrixScreen> {
  static const double _cellWidth = 72;
  static const double _rowHeight = 52;
  static const double _headerHeight = 40;

  /// 标签列和表体是两个 ListView（一个固定、一个在横向滚动区里），
  /// 行高相同，所以只要镜像滚动偏移就能对齐；不做镜像的话
  /// 表体滚动时左侧情节线名会跟内容错行。
  late final ScrollController _labelScroll;
  late final ScrollController _tableScroll;
  late final ScrollController _horizontalScroll;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _labelScroll = ScrollController();
    _tableScroll = ScrollController();
    _horizontalScroll = ScrollController();
    _mirror(_labelScroll, _tableScroll);
    _mirror(_tableScroll, _labelScroll);
  }

  @override
  void dispose() {
    _labelScroll.dispose();
    _tableScroll.dispose();
    _horizontalScroll.dispose();
    super.dispose();
  }

  void _mirror(ScrollController from, ScrollController to) {
    from.addListener(() {
      // _syncing 是为了掐断「A 触发 B、B 又回头触发 A」的回环；
      // 0.5px 阈值顺手过滤掉浮点抖动。
      if (_syncing || !from.hasClients || !to.hasClients) return;
      if ((to.offset - from.offset).abs() < 0.5) return;
      _syncing = true;
      to.jumpTo(from.offset.clamp(0.0, to.position.maxScrollExtent));
      _syncing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value;
    final plotlines = ref.watch(plotlinesProvider(widget.projectId)).value;
    final beats = ref.watch(beatsProvider(widget.projectId)).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('情节矩阵'),
        actions: [
          if (chapters != null && chapters.isNotEmpty)
            IconButton(
              tooltip: '新建情节线',
              icon: const Icon(Icons.add),
              onPressed: () => _createPlotline(plotlines ?? const []),
            ),
        ],
      ),
      body: chapters == null || plotlines == null || beats == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : _buildBody(chapters, plotlines, beats),
    );
  }

  Widget _buildBody(
    List<Chapter> chapters,
    List<Plotline> plotlines,
    List<PlotlineBeat> beats,
  ) {
    if (chapters.isEmpty) {
      return const EmptyState(
        icon: Icons.grid_on_outlined,
        title: '还没有章节',
        description: '矩阵的列就是章节。先有章，才排得清每条线在哪一章推进。',
      );
    }
    if (plotlines.isEmpty) {
      return EmptyState(
        icon: Icons.route_outlined,
        title: '还没有情节线',
        description: '情节线是矩阵的行：主线、感情线、复仇线……每章只在对应的格子里放一个节拍。',
        action: FilledButton.icon(
          onPressed: () => _createPlotline(plotlines),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('新建第一条情节线'),
        ),
      );
    }
    final emptyChapters = chaptersWithoutBeats(chapters, beats);
    return Column(
      children: [
        _buildSummary(context, chapters, emptyChapters, beats),
        Divider(height: 1, thickness: 1, color: context.border),
        Expanded(
            child: _buildTable(
                context, chapters, plotlines, beats, emptyChapters)),
      ],
    );
  }

  Widget _buildSummary(
    BuildContext context,
    List<Chapter> chapters,
    Set<int> emptyChapters,
    List<PlotlineBeat> beats,
  ) {
    final theme = Theme.of(context);
    final density = beatDensity(chapters, beats);
    final emptyIndices = [
      for (final chapter in chapters)
        if (emptyChapters.contains(chapter.id)) chapter.index,
    ];
    final emptyText = emptyIndices.length > 6
        ? '第 ${emptyIndices.take(6).join('、')}… 等 ${emptyIndices.length} 章'
        : '第 ${emptyIndices.join('、')} 章';
    final gold = theme.brightness == Brightness.dark
        ? Color.lerp(Mo.gold, Colors.white, 0.35)!
        : Mo.gold;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('主线密度', style: theme.textTheme.titleSmall),
                    const SizedBox(width: 8),
                    Text(
                      '${(density * 100).round()}%',
                      style: theme.textTheme.titleMedium?.copyWith(color: gold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${chapters.length - emptyChapters.length} / ${chapters.length} 章有节拍',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: context.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  emptyChapters.isEmpty
                      ? '每一章都有节拍，矩阵是满的。'
                      : '$emptyText 一个节拍都没有，左表头已高亮——先补这些章，中段最容易塌在这里。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: emptyChapters.isEmpty ? context.muted : gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => _createPlotline(
                ref.read(plotlinesProvider(widget.projectId)).value ??
                    const []),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('情节线'),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(
    BuildContext context,
    List<Chapter> chapters,
    List<Plotline> plotlines,
    List<PlotlineBeat> beats,
    Set<int> emptyChapters,
  ) {
    final labelWidth = MediaQuery.sizeOf(context).width >= 720 ? 156.0 : 104.0;
    final matrix =
        buildBeatMatrix(plotlines: plotlines, chapters: chapters, beats: beats);
    final tableWidth = _cellWidth * chapters.length;
    final orderedChapters = [...chapters]
      ..sort((a, b) => a.index.compareTo(b.index));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 左侧固定列：情节线名。它不参与横向滚动，章节再多也始终可见。
        SizedBox(
          width: labelWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: _headerHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '情节线',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.muted,
                            letterSpacing: 0.4,
                          ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _labelScroll,
                  padding: EdgeInsets.zero,
                  itemExtent: _rowHeight,
                  itemCount: matrix.length,
                  itemBuilder: (context, index) =>
                      _buildLabelCell(context, matrix[index], index),
                ),
              ),
            ],
          ),
        ),
        VerticalDivider(width: 1, thickness: 1, color: context.border),
        Expanded(
          child: Scrollbar(
            controller: _horizontalScroll,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _horizontalScroll,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    SizedBox(
                      height: _headerHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final chapter in orderedChapters)
                            _buildChapterHeader(
                                context, chapter, emptyChapters),
                        ],
                      ),
                    ),
                    Divider(height: 1, thickness: 1, color: context.border),
                    Expanded(
                      child: ListView.builder(
                        controller: _tableScroll,
                        padding: EdgeInsets.zero,
                        itemExtent: _rowHeight,
                        itemCount: matrix.length,
                        itemBuilder: (context, index) {
                          final row = matrix[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var column = 0;
                                  column < orderedChapters.length;
                                  column++)
                                _buildCell(
                                  context,
                                  row,
                                  orderedChapters[column],
                                  row.cells[column],
                                  emptyChapters,
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabelCell(BuildContext context, BeatMatrixRow row, int index) {
    final theme = Theme.of(context);
    final color = plotlineColor(row.plotline.color, index, theme.brightness);
    final title =
        row.plotline.title.trim().isEmpty ? '未命名情节线' : row.plotline.title;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _editPlotline(
          row.plotline,
          index,
          ref
                  .read(beatsProvider(widget.projectId))
                  .value
                  ?.where((beat) => beat.plotlineId == row.plotline.id)
                  .length ??
              0,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.edit_outlined,
                  size: 12, color: context.muted.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChapterHeader(
      BuildContext context, Chapter chapter, Set<int> emptyChapters) {
    final theme = Theme.of(context);
    final empty = emptyChapters.contains(chapter.id);
    final gold = theme.brightness == Brightness.dark
        ? Color.lerp(Mo.gold, Colors.white, 0.4)!
        : Mo.gold;
    return SizedBox(
      width: _cellWidth,
      child: Container(
        decoration: BoxDecoration(
          color: empty ? gold.withValues(alpha: 0.1) : null,
          border: Border(
            right: BorderSide(color: context.border.withValues(alpha: 0.6)),
          ),
        ),
        child: Tooltip(
          message:
              empty ? '第 ${chapter.index} 章：一个节拍都没有' : '第 ${chapter.index} 章',
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${chapter.index}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: empty ? gold : context.soft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (empty)
                Text(
                  '空章',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: gold, fontSize: 8.5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    BeatMatrixRow row,
    Chapter chapter,
    PlotlineBeat? beat,
    Set<int> emptyChapters,
  ) {
    final theme = Theme.of(context);
    final emptyColumn = emptyChapters.contains(chapter.id);
    final color =
        beat == null ? null : beatKindColor(beat.kind, theme.brightness);
    final label = beat?.label.trim() ?? '';

    return SizedBox(
      width: _cellWidth,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.xs),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.xs),
            onTap: () => _editBeat(row.plotline, chapter, beat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: emptyColumn && beat == null
                    ? (theme.brightness == Brightness.dark
                        ? Mo.gold.withValues(alpha: 0.05)
                        : Mo.gold.withValues(alpha: 0.06))
                    : null,
                borderRadius: BorderRadius.circular(Radii.xs),
                border: Border.all(
                  color: color == null
                      ? context.border.withValues(alpha: 0.7)
                      : color.withValues(alpha: 0.55),
                ),
              ),
              child: beat == null
                  ? Center(
                      child: Icon(
                        Icons.add,
                        size: 12,
                        color: context.muted.withValues(alpha: 0.35),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                  color: color, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                beatKindLabel(beat.kind),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: color,
                                  fontSize: 8.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (label.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createPlotline(List<Plotline> plotlines) async {
    await showPlotlineEditor(
      context,
      projectId: widget.projectId,
      colorSeed: plotlines.length,
    );
  }

  Future<void> _editPlotline(
      Plotline plotline, int colorSeed, int beatCount) async {
    await showPlotlineEditor(
      context,
      projectId: widget.projectId,
      plotline: plotline,
      colorSeed: colorSeed,
      beatCount: beatCount,
    );
  }

  Future<void> _editBeat(
      Plotline plotline, Chapter chapter, PlotlineBeat? beat) async {
    await showBeatEditor(
      context,
      projectId: widget.projectId,
      plotlineId: plotline.id,
      chapterId: chapter.id,
      beat: beat,
    );
  }
}

// ───────────────────────────────────── 情节线 Sheet ─────────────────────────────────────

Future<void> showPlotlineEditor(
  BuildContext context, {
  required int projectId,
  Plotline? plotline,
  int colorSeed = 0,
  int beatCount = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PlotlineEditorSheet(
      projectId: projectId,
      plotline: plotline,
      colorSeed: colorSeed,
      beatCount: beatCount,
    ),
  );
}

class _PlotlineEditorSheet extends ConsumerStatefulWidget {
  const _PlotlineEditorSheet({
    required this.projectId,
    this.plotline,
    required this.colorSeed,
    required this.beatCount,
  });

  final int projectId;
  final Plotline? plotline;
  final int colorSeed;
  final int beatCount;

  @override
  ConsumerState<_PlotlineEditorSheet> createState() =>
      _PlotlineEditorSheetState();
}

class _PlotlineEditorSheetState extends ConsumerState<_PlotlineEditorSheet> {
  late final TextEditingController _title;
  late String _color;
  bool _saving = false;

  bool get _isNew => widget.plotline == null;

  @override
  void initState() {
    super.initState();
    final plotline = widget.plotline;
    _title = TextEditingController(text: plotline?.title ?? '');
    final existing = plotline?.color.trim() ?? '';
    _color = existing.isNotEmpty
        ? existing
        : plotlineColorHexes[widget.colorSeed % plotlineColorHexes.length];
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isNew ? '新建情节线' : '编辑情节线',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(
              '一条线 = 一个贯穿全书的欲望或秘密。线越少越好排，三条以内最清楚。',
              style: theme.textTheme.bodySmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration:
                  const InputDecoration(labelText: '情节线名称', hintText: '例如：复仇线'),
            ),
            const SizedBox(height: 16),
            Text('颜色',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: context.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final hex in plotlineColorHexes)
                  _ColorDot(
                    color: parsePlotlineColor(hex) ?? Mo.ink,
                    selected: _color.toLowerCase() == hex.toLowerCase(),
                    onTap: () => setState(() => _color = hex),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (!_isNew)
                  TextButton.icon(
                    onPressed: _saving ? null : _delete,
                    style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('删除'),
                  ),
                const Spacer(),
                OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? '保存中…' : '保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    setState(() => _saving = true);
    try {
      final plotline = widget.plotline;
      if (plotline == null) {
        await ref.read(plotRepositoryProvider).createPlotline(
              projectId: widget.projectId,
              title: title.isEmpty ? '未命名情节线' : title,
              color: _color,
            );
      } else {
        await ref.read(plotRepositoryProvider).updatePlotline(plotline.copyWith(
              title: title.isEmpty ? '未命名情节线' : title,
              color: _color,
            ));
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final plotline = widget.plotline;
    if (plotline == null) return;
    final confirmed = await _confirm(
      context,
      title: '删除情节线？',
      message: widget.beatCount == 0
          ? '「${plotline.title}」这条线会被移除。'
          : '「${plotline.title}」以及它名下的 ${widget.beatCount} 个节拍会一起删除，矩阵上这一行会清空。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(plotRepositoryProvider).deletePlotline(plotline.id);
    if (mounted) Navigator.of(context).pop();
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot(
      {required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? context.soft : Colors.transparent,
            width: selected ? 2.5 : 0,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : null,
      ),
    );
  }
}

// ───────────────────────────────────── 节拍 Sheet ─────────────────────────────────────

Future<void> showBeatEditor(
  BuildContext context, {
  required int projectId,
  required int plotlineId,
  required int chapterId,
  PlotlineBeat? beat,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BeatEditorSheet(
      projectId: projectId,
      plotlineId: plotlineId,
      chapterId: chapterId,
      beat: beat,
    ),
  );
}

class _BeatEditorSheet extends ConsumerStatefulWidget {
  const _BeatEditorSheet({
    required this.projectId,
    required this.plotlineId,
    required this.chapterId,
    this.beat,
  });

  final int projectId;
  final int plotlineId;
  final int chapterId;
  final PlotlineBeat? beat;

  @override
  ConsumerState<_BeatEditorSheet> createState() => _BeatEditorSheetState();
}

class _BeatEditorSheetState extends ConsumerState<_BeatEditorSheet> {
  late final TextEditingController _label;
  late String _kind;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _label = TextEditingController(text: widget.beat?.label ?? '');
    _kind = widget.beat?.kind ?? 'beat';
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.beat == null ? '补一个节拍' : '编辑节拍',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(
              '一格只放一件事：这一章在这条线上发生了什么。写不出一句话，说明这里其实没推进。',
              style: theme.textTheme.bodySmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _label,
              decoration: const InputDecoration(
                labelText: '节拍内容',
                hintText: '例如：沈砚撞见老周烧信',
              ),
            ),
            const SizedBox(height: 16),
            Text('类型',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: context.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final kind in beatKinds)
                  _SelectChip(
                    label: beatKindLabel(kind),
                    color: beatKindColor(kind, theme.brightness),
                    selected: _kind == kind,
                    onTap: () => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.beat != null)
                  TextButton.icon(
                    onPressed: _saving ? null : _delete,
                    style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('删除节拍'),
                  ),
                const Spacer(),
                OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? '保存中…' : '保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(plotRepositoryProvider).upsertBeat(
            id: widget.beat?.id,
            plotlineId: widget.plotlineId,
            projectId: widget.projectId,
            chapterId: widget.chapterId,
            label: _label.text.trim(),
            kind: _kind,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final beat = widget.beat;
    if (beat == null) return;
    final confirmed = await _confirm(
      context,
      title: '删除这个节拍？',
      message: '这一格会空出来，矩阵上这一章可能因此变成空章。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(plotRepositoryProvider).deleteBeat(beat.id);
    if (mounted) Navigator.of(context).pop();
  }
}

// ───────────────────────────────────── 共用小组件 ─────────────────────────────────────

Future<bool?> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '删除',
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.xs),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.55) : context.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? color : context.soft,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
