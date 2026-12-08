import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../app/repository.dart';
import '../../providers.dart';

// ───────────────────────────── 纯逻辑（可直接单测） ─────────────────────────────

/// 一天的字数。用纯数据类而不是 drift 的 [DailyWord]，单测里不用造整行。
class DayWords {
  const DayWords(this.day, this.words);

  /// `yyyy-MM-dd`（本地时区），与 daily_words.day 一致。
  final String day;

  /// 当天净增字数，可能是负数（删改）。
  final int words;
}

/// 一段时间的汇总。[label] 已经是给人看的文案，[start] 供需要时排序/定位。
class PeriodTotal {
  const PeriodTotal({required this.label, required this.words, this.start});

  final String label;
  final int words;
  final DateTime? start;
}

/// 热力图的一格：7 行（周一→周日）× N 列（最旧一周在最左）。
class HeatCell {
  const HeatCell({required this.row, required this.col, this.day});

  /// 0 = 周一 … 6 = 周日。
  final int row;

  /// 0 = 最旧的一周，`weeks - 1` = 本周。
  final int col;

  /// 这一天；超出今天（本周还没到的日子）为 null，画成灰色空格。
  final DateTime? day;
}

/// `yyyy-MM-dd`，与 [WorkspaceRepository.dayKey] 保持一致。
String dayKeyOf(DateTime at) => '${at.year.toString().padLeft(4, '0')}-'
    '${at.month.toString().padLeft(2, '0')}-'
    '${at.day.toString().padLeft(2, '0')}';

/// 只保留年月日，避免时分秒影响日期比较。
DateTime dayOnly(DateTime at) => DateTime(at.year, at.month, at.day);

/// 今天净增字数。
int todayWords(Map<String, int> dayWords, {DateTime? today}) =>
    dayWords[dayKeyOf(today ?? DateTime.now())] ?? 0;

/// 连续码字天数。
///
/// 按 `words > 0` 的连续日算，缺一天就断。今天还没写不算断，从昨天往前数
/// （不然每天零点一过 streak 就归零，很打击人）。
int computeStreak(Map<String, int> dayWords, {DateTime? today}) {
  final base = dayOnly(today ?? DateTime.now());
  var cursor = base;
  if ((dayWords[dayKeyOf(cursor)] ?? 0) <= 0) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  while ((dayWords[dayKeyOf(cursor)] ?? 0) > 0) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// 最近 [days] 天（含今天）的净增，按时间升序，没有记录的日子补 0。
List<DayWords> recentDays(
  Map<String, int> dayWords, {
  required DateTime today,
  int days = 30,
}) {
  final base = dayOnly(today);
  return <DayWords>[
    for (var offset = days - 1; offset >= 0; offset--)
      _dayAt(base, -offset)
          .let((day) => DayWords(dayKeyOf(day), dayWords[dayKeyOf(day)] ?? 0)),
  ];
}

/// 周一为一周开始；最近 [weeks] 周，旧的在前。本周只统计到今天。
List<PeriodTotal> weeklyTotals(
  Map<String, int> dayWords, {
  required DateTime today,
  int weeks = 4,
}) {
  final base = dayOnly(today);
  final thisMonday =
      DateTime(base.year, base.month, base.day - (base.weekday - 1));
  final result = <PeriodTotal>[];
  for (var back = weeks - 1; back >= 0; back--) {
    final start =
        DateTime(thisMonday.year, thisMonday.month, thisMonday.day - back * 7);
    var sum = 0;
    for (var offset = 0; offset < 7; offset++) {
      final day = DateTime(start.year, start.month, start.day + offset);
      if (day.isAfter(base)) break;
      sum += dayWords[dayKeyOf(day)] ?? 0;
    }
    final end = DateTime(start.year, start.month, start.day + 6);
    result.add(PeriodTotal(
      label: '${start.month}月${start.day}日 – ${end.month}月${end.day}日',
      words: sum,
      start: start,
    ));
  }
  return result;
}

/// 最近 [months] 个月，旧的在前。本月只统计到今天。
List<PeriodTotal> monthlyTotals(
  Map<String, int> dayWords, {
  required DateTime today,
  int months = 3,
}) {
  final base = dayOnly(today);
  final result = <PeriodTotal>[];
  for (var back = months - 1; back >= 0; back--) {
    final start = DateTime(base.year, base.month - back, 1);
    final next = DateTime(start.year, start.month + 1, 1);
    var sum = 0;
    for (var day = start;
        day.isBefore(next) && !day.isAfter(base);
        day = DateTime(day.year, day.month, day.day + 1)) {
      sum += dayWords[dayKeyOf(day)] ?? 0;
    }
    result.add(PeriodTotal(
      label: '${start.year}年${start.month}月',
      words: sum,
      start: start,
    ));
  }
  return result;
}

/// 热力图的 84 个格子：7 行 × [weeks] 列，周一在行首，最后一列是本周。
///
/// 本周里今天之后的日子 [HeatCell.day] 为 null（灰色空格），不参与统计。
List<HeatCell> buildHeatmapCells({required DateTime today, int weeks = 12}) {
  final base = dayOnly(today);
  final thisMonday =
      DateTime(base.year, base.month, base.day - (base.weekday - 1));
  final firstMonday = DateTime(
      thisMonday.year, thisMonday.month, thisMonday.day - (weeks - 1) * 7);
  return <HeatCell>[
    for (var col = 0; col < weeks; col++)
      for (var row = 0; row < 7; row++) _buildCell(firstMonday, col, row, base),
  ];
}

HeatCell _buildCell(DateTime firstMonday, int col, int row, DateTime today) {
  final day = DateTime(
      firstMonday.year, firstMonday.month, firstMonday.day + col * 7 + row);
  return HeatCell(row: row, col: col, day: day.isAfter(today) ? null : day);
}

/// 热力图色阶：0 = 没写，1–4 = 按相对最大值分四档。
int heatLevel(int words, int maxWords) {
  if (words <= 0) return 0;
  if (maxWords <= 0) return 1;
  final ratio = words / maxWords;
  if (ratio <= 0.25) return 1;
  if (ratio <= 0.5) return 2;
  if (ratio <= 0.75) return 3;
  return 4;
}

extension _Let<T> on T {
  R let<R>(R Function(T value) block) => block(this);
}

DateTime _dayAt(DateTime base, int offset) =>
    DateTime(base.year, base.month, base.day + offset);

// ───────────────────────────── 页面 ─────────────────────────────

/// 写作统计：今日净增、连续天数、总字数、目标进度、30 天柱状图、12 周热力图。
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final dailyAsync = ref.watch(dailyWordsProvider(widget.projectId));
    final chaptersAsync = ref.watch(chaptersProvider(widget.projectId));

    final error = dailyAsync.error ?? chaptersAsync.error;
    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('写作统计')),
        body: EmptyState(
          icon: Icons.error_outline,
          title: '统计读不出来',
          description: '$error',
          action: FilledButton(
            onPressed: () {
              ref.invalidate(dailyWordsProvider(widget.projectId));
              ref.invalidate(chaptersProvider(widget.projectId));
            },
            child: const Text('重试'),
          ),
        ),
      );
    }

    final loading = (dailyAsync.isLoading && !dailyAsync.hasValue) ||
        (chaptersAsync.isLoading && !chaptersAsync.hasValue);
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('写作统计')),
        body: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final today = DateTime.now();
    final dailyRows = dailyAsync.value ?? const <DailyWord>[];
    final chapters = chaptersAsync.value ?? const <Chapter>[];
    final dayWords = <String, int>{
      for (final row in dailyRows) row.day: row.words,
    };
    final totalWords =
        chapters.fold<int>(0, (sum, chapter) => sum + chapter.wordCount);

    return Scaffold(
      appBar: AppBar(
        title: Text(project == null ? '写作统计' : '《${project.title}》统计'),
        actions: [
          IconButton(
            tooltip: '刷新',
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () {
              ref.invalidate(dailyWordsProvider(widget.projectId));
              ref.invalidate(chaptersProvider(widget.projectId));
            },
          ),
        ],
      ),
      body: dayWords.isEmpty && totalWords == 0
          ? const EmptyState(
              icon: Icons.insights_outlined,
              title: '还没有码字记录',
              description: '写下的每一个字都会记在这里：\n今日净增、连续天数、三十天曲线和十二周热力图。',
            )
          : _buildBody(
              context,
              project: project,
              dayWords: dayWords,
              totalWords: totalWords,
              today: today,
            ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required Project? project,
    required Map<String, int> dayWords,
    required int totalWords,
    required DateTime today,
  }) {
    final todayWordsValue = todayWords(dayWords, today: today);
    final streak = computeStreak(dayWords, today: today);
    final wordGoal = project?.wordGoal ?? 0;
    final dailyGoal = project?.dailyGoal ?? 0;
    final last30 = recentDays(dayWords, today: today, days: 30);
    final weeks = weeklyTotals(dayWords, today: today, weeks: 4);
    final months = monthlyTotals(dayWords, today: today, months: 3);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                value: formatCount(todayWordsValue),
                label: '今日净增',
                unit: '字',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(value: '$streak', label: '连续码字', unit: '天'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child:
                  _MetricCard(value: formatCount(totalWords), label: '本书总字数'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _goalCard(context,
            totalWords: totalWords,
            todayWordsValue: todayWordsValue,
            wordGoal: wordGoal,
            dailyGoal: dailyGoal),
        const SizedBox(height: 14),
        SectionCard(
          title: '近 30 天',
          subtitle:
              '最高 ${formatCount(last30.fold<int>(0, (max, day) => math.max(max, day.words)))} 字 / 天'
              ' · 共 ${formatCount(last30.fold<int>(0, (sum, day) => sum + day.words))} 字',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 96,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BarChartPainter(
                    values: [for (final day in last30) day.words],
                    color: Theme.of(context).colorScheme.primary,
                    track: context.border,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      last30.isEmpty
                          ? ''
                          : '${last30.first.day.substring(5)} 起',
                      style: context.texts.labelSmall),
                  Text('今天', style: context.texts.labelSmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _heatmapCard(context, dayWords: dayWords, today: today),
        const SizedBox(height: 14),
        _totalsCard(context, title: '最近 4 周', totals: weeks),
        const SizedBox(height: 14),
        _totalsCard(context, title: '最近 3 个月', totals: months),
      ],
    );
  }

  Widget _goalCard(
    BuildContext context, {
    required int totalWords,
    required int todayWordsValue,
    required int wordGoal,
    required int dailyGoal,
  }) {
    final progress =
        wordGoal > 0 ? (totalWords / wordGoal).clamp(0.0, 1.0) : 0.0;
    final todayProgress =
        dailyGoal > 0 ? (todayWordsValue / dailyGoal).clamp(0.0, 1.0) : 0.0;
    final percent = wordGoal > 0 ? (totalWords * 100 / wordGoal).round() : 0;

    return SectionCard(
      title: '目标',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('全书进度', style: context.texts.bodySmall),
              const SizedBox(width: 8),
              Expanded(child: ProgressLine(value: progress)),
              const SizedBox(width: 8),
              Text(
                wordGoal > 0 ? '$percent%' : '未设目标',
                style: context.texts.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            wordGoal > 0
                ? '${formatCount(totalWords)} / ${formatCount(wordGoal)} 字'
                : '没设总字数目标，先在作品设置里定一个吧',
            style: context.texts.labelSmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('日目标', style: context.texts.bodySmall),
              const SizedBox(width: 8),
              Text(
                dailyGoal > 0 ? '${formatCount(dailyGoal)} 字' : '未设置',
                style: context.texts.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _editDailyGoal(dailyGoal),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('设置', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ProgressLine(value: todayProgress, height: 6),
          const SizedBox(height: 6),
          Text(
            dailyGoal > 0
                ? '今天 ${formatCount(todayWordsValue)} / ${formatCount(dailyGoal)} 字 · '
                    '${(todayWordsValue * 100 / dailyGoal).round()}%'
                : '设一个每天够得着的目标，比定一个大数字更有用',
            style: context.texts.labelSmall,
          ),
        ],
      ),
    );
  }

  Widget _heatmapCard(
    BuildContext context, {
    required Map<String, int> dayWords,
    required DateTime today,
  }) {
    const weeks = 12;
    const gap = 3.0;
    final cells = buildHeatmapCells(today: today, weeks: weeks);
    final filled = cells.where((cell) => cell.day != null).length;

    return SectionCard(
      title: '近 12 周',
      subtitle: '$filled 天 · 格子越深写得多',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cell = ((constraints.maxWidth - gap * (weeks - 1)) / weeks)
                  .clamp(9.0, 22.0);
              final width = cell * weeks + gap * (weeks - 1);
              final height = cell * 7 + gap * 6 + 16;
              return Center(
                child: CustomPaint(
                  size: Size(width, height),
                  painter: _HeatmapPainter(
                    cells: cells,
                    dayWords: dayWords,
                    weeks: weeks,
                    base: Theme.of(context).colorScheme.primary,
                    empty: context.sunken,
                    labelColor: context.muted,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('少', style: context.texts.labelSmall),
              const SizedBox(width: 6),
              for (final level in const [0, 1, 2, 3, 4])
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: level == 0
                        ? context.sunken
                        : Theme.of(context).colorScheme.primary.withValues(
                              alpha: const [0.0, 0.18, 0.38, 0.62, 1.0][level],
                            ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const SizedBox(width: 3),
              Text('多', style: context.texts.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalsCard(
    BuildContext context, {
    required String title,
    required List<PeriodTotal> totals,
  }) {
    final max =
        totals.fold<int>(0, (value, item) => math.max(value, item.words));
    return SectionCard(
      title: title,
      child: Column(
        children: [
          for (var index = 0; index < totals.length; index++)
            Padding(
              padding:
                  EdgeInsets.only(bottom: index == totals.length - 1 ? 0 : 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 132,
                    child: Text(totals[index].label,
                        style: context.texts.bodySmall),
                  ),
                  Expanded(
                    child: ProgressLine(
                      value: max > 0 ? totals[index].words / max : 0,
                      height: 5,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 62,
                    child: Text(
                      '${formatCount(totals[index].words)} 字',
                      textAlign: TextAlign.right,
                      style: context.texts.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _editDailyGoal(int current) async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => _DailyGoalDialog(initial: current),
    );
    if (value == null || !mounted) return;
    await ref.read(repositoryProvider).setDailyGoal(widget.projectId, value);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('日目标已更新')));
  }
}

class _DailyGoalDialog extends StatefulWidget {
  const _DailyGoalDialog({required this.initial});

  final int initial;

  @override
  State<_DailyGoalDialog> createState() => _DailyGoalDialogState();
}

class _DailyGoalDialogState extends State<_DailyGoalDialog> {
  late final TextEditingController _controller = TextEditingController(
      text: widget.initial > 0 ? '${widget.initial}' : '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('每日目标'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: '每天写多少字',
          suffixText: '字',
          helperText: '填 0 表示不设目标',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('取消')),
        FilledButton(onPressed: _submit, child: const Text('保存')),
      ],
    );
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim()) ?? 0;
    Navigator.pop(context, parsed < 0 ? 0 : parsed);
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.value, required this.label, this.unit});

  final String value;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: StatBlock(value: value, label: label, unit: unit),
    );
  }
}

// ───────────────────────────── 画图 ─────────────────────────────

/// 近 30 天柱状图。不引图表依赖，几十根柱子用 Canvas 足够。
class _BarChartPainter extends CustomPainter {
  _BarChartPainter(
      {required this.values, required this.color, required this.track});

  final List<int> values;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) return;
    const gap = 2.0;
    final barWidth =
        math.max(1.0, (size.width - gap * (values.length - 1)) / values.length);
    final maxValue = math.max(1, values.fold<int>(0, math.max));

    for (var index = 0; index < values.length; index++) {
      final words = values[index];
      final height =
          words <= 0 ? 2.0 : math.max(3.0, size.height * words / maxValue);
      final left = index * (barWidth + gap);
      final rect = Rect.fromLTWH(left, size.height - height, barWidth, height);
      final paint = Paint()
        ..color = words <= 0 ? track : color.withValues(alpha: 0.85);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.values != values || old.color != color || old.track != track;
}

/// 日历格子热力图：7 行 × [weeks] 列，下面标月份。
class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.cells,
    required this.dayWords,
    required this.weeks,
    required this.base,
    required this.empty,
    required this.labelColor,
  });

  final List<HeatCell> cells;
  final Map<String, int> dayWords;
  final int weeks;
  final Color base;
  final Color empty;
  final Color labelColor;

  static const double _gap = 3;
  static const _alphas = [0.0, 0.18, 0.38, 0.62, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    if (cells.isEmpty || size.width <= 0) return;
    final cell = (size.width - _gap * (weeks - 1)) / weeks;
    if (cell <= 0) return;
    final maxWords = dayWords.values.fold<int>(0, math.max);

    for (final entry in cells) {
      final left = entry.col * (cell + _gap);
      final top = entry.row * (cell + _gap);
      final day = entry.day;
      final words = day == null ? 0 : (dayWords[dayKeyOf(day)] ?? 0);
      final paint = Paint()..color = _colorFor(words, maxWords);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, cell, cell),
          const Radius.circular(2),
        ),
        paint,
      );
    }

    // 月份标签：某一列周一的月份跟上一列不同就标一次
    var lastMonth = -1;
    final labelTop = 7 * cell + 6 * _gap + 3;
    for (var col = 0; col < weeks; col++) {
      final monday = _mondayOfColumn(col);
      if (monday == null || monday.month == lastMonth) continue;
      lastMonth = monday.month;
      final painter = TextPainter(
        text: TextSpan(
          text: '${monday.month}月',
          style: TextStyle(fontSize: 9, color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(col * (cell + _gap), labelTop));
    }
  }

  DateTime? _mondayOfColumn(int col) {
    for (final entry in cells) {
      if (entry.col == col && entry.row == 0) return entry.day;
    }
    return null;
  }

  Color _colorFor(int words, int maxWords) {
    if (words <= 0) return empty;
    return base.withValues(alpha: _alphas[heatLevel(words, maxWords)]);
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.cells != cells ||
      old.dayWords != dayWords ||
      old.base != base ||
      old.empty != empty;
}
