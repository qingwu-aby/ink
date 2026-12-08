import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/llm/llm_client.dart';
import '../../providers.dart';

// ───────────────────────────── 纯函数（可单测） ─────────────────────────────

/// 把各种写法的严重度归一化成 high / warning / low。
///
/// 数据库历史数据里出现过 error / warning / hint 的写法，LLM 返回也可能
/// 给 high / low，这里统一收口，界面和落库都只认这三档。
String normalizeSeverity(String raw) {
  final value = raw.trim().toLowerCase();
  if (value == 'high' ||
      value == 'error' ||
      value == 'critical' ||
      value == 'severe') {
    return 'high';
  }
  if (value == 'low' ||
      value == 'hint' ||
      value == 'info' ||
      value == 'minor') {
    return 'low';
  }
  return 'warning';
}

String severityLabel(String severity) => switch (normalizeSeverity(severity)) {
      'high' => '硬伤',
      'low' => '轻提示',
      _ => '存疑',
    };

IconData severityIcon(String severity) => switch (normalizeSeverity(severity)) {
      'high' => Icons.error_outline,
      'low' => Icons.lightbulb_outline,
      _ => Icons.warning_amber_rounded,
    };

/// 严重度颜色：浅色用宣纸色板，深色用提亮过的对应色。
Color severityColor(String severity, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (normalizeSeverity(severity)) {
    'high' => dark ? const Color(0xFFDD7A69) : Mo.vermilion,
    'low' => dark ? const Color(0xFF6FB3A4) : Mo.jade,
    _ => dark ? const Color(0xFFD9A84E) : Mo.gold,
  };
}

/// 去重指纹：同一章里标题相同的问题视为同一条。
///
/// 用 FNV-1a 做稳定短哈希，避免把整段标题塞进数据库索引。
String issueFingerprint(String title, String chapterKey) {
  final normalized = title.replaceAll(RegExp(r'\s+'), '').toLowerCase();
  final key = chapterKey.trim();
  var hash = 0x811c9dc5;
  for (final unit in '$normalized#$key'.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return '$key-${hash.toRadixString(16).padLeft(8, '0')}';
}

/// 明显是「设定对不上」的词，AI 审校里这类多半是真硬伤。
const _hardConflictSignals = <String>[
  '已死',
  '身故',
  '死亡',
  '去世',
  '矛盾',
  '冲突',
  '不符',
  '错乱',
  '颠倒',
  '打架',
  '穿帮',
  '前后不一',
];

/// AiIssue 没有 severity 字段，按关键词推断一档。
///
/// 宁可少报：命中硬伤关键词才算 high，其余一律 warning。
/// low 留给以后由作者手动降级。
String inferIssueSeverity(AiIssue issue) {
  final text = '${issue.title}${issue.detail}';
  for (final signal in _hardConflictSignals) {
    if (text.contains(signal)) return 'high';
  }
  return 'warning';
}

/// LLM 审校结果 → 落库形状。同一条问题重复审校时按指纹覆盖而不是堆积。
List<AiFinding> aiFindingsFromIssues(
  List<AiIssue> issues, {
  required String chapterKey,
}) {
  return [
    for (final issue in issues)
      AiFinding(
        title: issue.title.trim().isEmpty ? '未命名问题' : issue.title.trim(),
        detail: issue.detail.trim(),
        severity: inferIssueSeverity(issue),
        fingerprint: issueFingerprint(issue.title, chapterKey),
      ),
  ];
}

// ───────────────────────────── 界面 ─────────────────────────────

/// AI 审校结果面板：按章分组、逐条勾掉。
///
/// 数据来自 [reviewIssuesProvider]，刷新由 drift 的 watch 流自动完成。
class ReviewPanel extends ConsumerStatefulWidget {
  const ReviewPanel({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ReviewPanel> createState() => _ReviewPanelState();
}

class _ReviewPanelState extends ConsumerState<ReviewPanel> {
  /// 已处理（已修 / 已忽略）的条目默认折叠，避免把待办淹没。
  bool _showHandled = false;

  @override
  Widget build(BuildContext context) {
    final asyncIssues = ref.watch(reviewIssuesProvider(widget.projectId));
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value ??
        const <Chapter>[];

    return asyncIssues.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (error, _) => Center(child: Text('$error')),
      data: (issues) {
        if (issues.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: const [
              EmptyState(
                icon: Icons.fact_check_outlined,
                title: '还没有 AI 审校记录',
                description: '在写作页点「AI 审校本章」，结论会按章存在这里。'
                    '关掉 App 也不会丢，处理完一条勾一条。',
              ),
            ],
          );
        }

        final grouped = _groupByChapter(issues, chapters);
        final handledCount =
            issues.where((issue) => issue.status != 'open').length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            _StatsCard(issues: issues),
            const SizedBox(height: 10),
            Text(
              'AI 只比对设定档的字面，判断不一定对。觉得没道理就直接忽略，'
              '它不会因此再出现（除非下次审校又抽到同一条）。',
              style: context.texts.labelSmall?.copyWith(height: 1.6),
            ),
            if (handledCount > 0) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showHandled = !_showHandled),
                  icon: Icon(
                    _showHandled
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 16,
                  ),
                  label: Text(_showHandled
                      ? '收起已处理 $handledCount 条'
                      : '查看已处理 $handledCount 条'),
                ),
              ),
            ],
            const SizedBox(height: 6),
            for (final group in grouped) ...[
              _ChapterHeader(
                index: group.chapter?.index,
                title: group.chapter?.title,
                chapterId: group.chapterId,
                openCount: group.issues
                    .where((issue) => issue.status == 'open')
                    .length,
              ),
              for (final issue in group.issues)
                if (issue.status == 'open' || _showHandled)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _IssueTile(
                      issue: issue,
                      onFixed: () => _setStatus(issue, 'fixed'),
                      onIgnored: () => _setStatus(issue, 'ignored'),
                      onReopen: issue.status == 'open'
                          ? null
                          : () => _setStatus(issue, 'open'),
                      onJump: () => context.push(
                          '/p/${widget.projectId}/chapter/${issue.chapterId}'),
                    ),
                  ),
              if (group.issues.every((issue) => issue.status != 'open') &&
                  !_showHandled)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '这一章都处理完了。',
                    style: context.texts.labelSmall
                        ?.copyWith(color: context.muted),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }

  Future<void> _setStatus(ReviewIssue issue, String status) async {
    try {
      await ref
          .read(reviewRepositoryProvider)
          .setReviewIssueStatus(issue.id, status);
      if (!mounted) return;
      final message = switch (status) {
        'fixed' => '已标记为已修',
        'ignored' => '已忽略，不再提醒',
        _ => '已重新打开',
      };
      _toast(message);
    } catch (error) {
      if (!mounted) return;
      _toast('操作失败：$error');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 按章分组：open 在前，硬伤在前，同档按新到旧。
List<_ChapterGroup> _groupByChapter(
    List<ReviewIssue> issues, List<Chapter> chapters) {
  final byChapter = <int, List<ReviewIssue>>{};
  for (final issue in issues) {
    byChapter.putIfAbsent(issue.chapterId, () => []).add(issue);
  }
  final chapterById = {for (final chapter in chapters) chapter.id: chapter};

  final groups = byChapter.entries.map((entry) {
    final list = [...entry.value]..sort((a, b) {
        final byOpen =
            (a.status == 'open' ? 0 : 1).compareTo(b.status == 'open' ? 0 : 1);
        if (byOpen != 0) return byOpen;
        final bySeverity =
            _severityRank(a.severity).compareTo(_severityRank(b.severity));
        if (bySeverity != 0) return bySeverity;
        return b.createdAt.compareTo(a.createdAt);
      });
    return _ChapterGroup(
      chapter: chapterById[entry.key],
      chapterId: entry.key,
      issues: list,
    );
  }).toList()
    ..sort((a, b) {
      final ai = a.chapter?.index ?? 1 << 30;
      final bi = b.chapter?.index ?? 1 << 30;
      return ai.compareTo(bi);
    });
  return groups;
}

int _severityRank(String severity) => switch (normalizeSeverity(severity)) {
      'high' => 0,
      'warning' => 1,
      _ => 2,
    };

class _ChapterGroup {
  const _ChapterGroup(
      {required this.chapter, required this.chapterId, required this.issues});

  final Chapter? chapter;
  final int chapterId;
  final List<ReviewIssue> issues;
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.issues});

  final List<ReviewIssue> issues;

  @override
  Widget build(BuildContext context) {
    final open = issues.where((issue) => issue.status == 'open').toList();
    final high = open
        .where((issue) => normalizeSeverity(issue.severity) == 'high')
        .length;
    final warning = open
        .where((issue) => normalizeSeverity(issue.severity) == 'warning')
        .length;
    final low = open.length - high - warning;
    final handled = issues.length - open.length;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${open.length}',
                style: TextStyle(
                  fontSize: 34,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: open.isEmpty ? Mo.jade : Mo.vermilion,
                  fontFamily: Serif.family,
                  fontFamilyFallback: Serif.fallback,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  open.isEmpty ? '条待处理 · 都清完了' : '条待处理',
                  style: context.texts.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TagPill(
                  label: '硬伤 $high',
                  color: severityColor('high', Theme.of(context).brightness)),
              TagPill(
                label: '存疑 $warning',
                color: severityColor('warning', Theme.of(context).brightness),
              ),
              TagPill(
                  label: '轻提示 $low',
                  color: severityColor('low', Theme.of(context).brightness)),
              if (handled > 0)
                TagPill(label: '已处理 $handled', color: context.muted),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChapterHeader extends StatelessWidget {
  const _ChapterHeader({
    required this.index,
    required this.title,
    required this.chapterId,
    required this.openCount,
  });

  final int? index;
  final String? title;
  final int chapterId;
  final int openCount;

  @override
  Widget build(BuildContext context) {
    final label = index == null ? '第 ? 章' : '第 $index 章';
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title == null || title!.trim().isEmpty
                  ? label
                  : '$label · ${title!.trim()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.titleMedium,
            ),
          ),
          if (openCount > 0)
            Text('$openCount 条待处理', style: context.texts.labelSmall)
          else
            Text('已处理完',
                style: context.texts.labelSmall?.copyWith(color: Mo.jade)),
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({
    required this.issue,
    required this.onFixed,
    required this.onIgnored,
    required this.onJump,
    this.onReopen,
  });

  final ReviewIssue issue;
  final VoidCallback onFixed;
  final VoidCallback onIgnored;
  final VoidCallback onJump;
  final VoidCallback? onReopen;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = severityColor(issue.severity, brightness);
    final handled = issue.status != 'open';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 34,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: handled ? context.border : color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(severityIcon(issue.severity),
                            size: 16, color: color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            issue.title,
                            style: context.texts.titleMedium?.copyWith(
                              color: handled ? context.muted : null,
                            ),
                          ),
                        ),
                        if (handled) ...[
                          const SizedBox(width: 6),
                          TagPill(
                            label: issue.status == 'fixed' ? '已修' : '已忽略',
                            color: issue.status == 'fixed'
                                ? Mo.jade
                                : context.muted,
                          ),
                        ],
                      ],
                    ),
                    if (issue.detail.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        issue.detail,
                        style: context.texts.bodySmall?.copyWith(
                          height: 1.6,
                          color: handled ? context.muted : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (!handled)
            Row(
              children: [
                TextButton(
                  onPressed: onFixed,
                  child: const Text('已修'),
                ),
                TextButton(
                  onPressed: onIgnored,
                  child: const Text('忽略'),
                ),
                TextButton(
                  onPressed: onJump,
                  child: const Text('跳到本章'),
                ),
              ],
            )
          else
            Row(
              children: [
                TextButton(
                  onPressed: onReopen,
                  child: const Text('重新打开'),
                ),
                TextButton(
                  onPressed: onJump,
                  child: const Text('跳到本章'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
