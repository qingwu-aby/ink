import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../domain/style/style_checker.dart';
import '../../providers.dart';

// ───────────────────────────── 纯函数（可单测） ─────────────────────────────

/// 0~1 的比例 → 百分比文案，最多一位小数。
String percentText(double ratio) {
  final safe = ratio.isNaN ? 0.0 : ratio.clamp(0.0, 1.0);
  final value = (safe * 1000).round() / 10;
  final text = value.toStringAsFixed(1);
  return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}%';
}

/// 复制到剪贴板的文本：命中信息 + 上下文样本。
String styleSampleCopyText(StyleHit hit) {
  final head = '${hit.label}「${hit.phrase}」×${hit.count}';
  return hit.sample.isEmpty ? head : '$head\n${hit.sample}';
}

// ───────────────────────────── 界面 ─────────────────────────────

/// 文风体检面板：只数「可数的坏习惯」，不给文笔打分。
class StylePanel extends ConsumerWidget {
  const StylePanel({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(styleProvider(projectId));
    return async.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (error, _) => Center(child: Text('$error')),
      data: (report) => _buildReport(context, report),
    );
  }

  Widget _buildReport(BuildContext context, StyleReport report) {
    final padding = const EdgeInsets.fromLTRB(16, 12, 16, 40);

    if (report.totalWords == 0) {
      return ListView(
        padding: padding,
        children: const [
          EmptyState(
            icon: Icons.auto_stories_outlined,
            title: '还没有正文可以体检',
            description: '先把章节写出来，再回来看。这里数的是过滤词、副词、'
                '陈词滥调、被动句和长句，不是文笔评分。',
          ),
        ],
      );
    }

    final hits = report.ranked;
    return ListView(
      padding: padding,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: context.sunken,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: context.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.straighten_outlined, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '这些是能一眼数清的坏习惯，不是「文笔评分」。'
                  '数字大只是提醒你回头看一眼，改不改由你。',
                  style: context.texts.bodySmall?.copyWith(height: 1.65),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  StatBlock(
                      value: formatCount(report.totalWords), label: '总字数'),
                  StatBlock(
                      value: percentText(report.dialogueRatio), label: '对话占比'),
                  StatBlock(value: '${report.longSentences}', label: '超长句'),
                  StatBlock(
                      value: '${report.commaHeavySentences}', label: '逗号长串'),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: Text('对话占比', style: context.texts.labelMedium)),
                  Text(percentText(report.dialogueRatio),
                      style: context.texts.labelMedium),
                ],
              ),
              const SizedBox(height: 6),
              ProgressLine(
                  value: report.dialogueRatio, height: 5, color: Mo.jade),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                hits.isEmpty ? '没有数出来的坏习惯' : '命中的坏习惯 · 按出现次数排序',
                style: context.texts.titleMedium,
              ),
            ),
            if (hits.isNotEmpty)
              TagPill(label: '${hits.length} 类', color: context.muted),
          ],
        ),
        const SizedBox(height: 8),
        if (hits.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: EmptyState(
              icon: Icons.check_circle_outline,
              title: '这一遍很干净',
              description: '过滤词、高频副词、陈词滥调、被动句、长句都没踩到。',
            ),
          )
        else
          for (final hit in hits) _HitTile(hit: hit),
      ],
    );
  }
}

class _HitTile extends StatelessWidget {
  const _HitTile({required this.hit});

  final StyleHit hit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TagPill(label: hit.label),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        hit.phrase,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '×${hit.count}',
                      style: context.texts.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                if (hit.sample.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '…${hit.sample}…',
                    style: context.texts.bodySmall?.copyWith(
                      height: 1.6,
                      fontStyle: FontStyle.italic,
                      color: context.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: '复制样本',
            visualDensity: VisualDensity.compact,
            onPressed: () => _copySample(context),
            icon: Icon(Icons.copy_all_outlined, size: 16, color: context.muted),
          ),
        ],
      ),
    );
  }

  Future<void> _copySample(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: styleSampleCopyText(hit)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制样本，去正文里搜这个词')),
    );
  }
}
