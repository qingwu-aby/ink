import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';

/// 单章章纲编辑面板：目标 / 冲突 / 钩子 / 爽点 / 视角 / 字数预算 / 概要。
///
/// 对应阅文作家助手里「章纲」那张卡片：写作前先把这一章要干的事定下来，
/// 写完再回看有没有跑偏。
Future<bool?> showOutlineEditorSheet(
  BuildContext context, {
  required int projectId,
  required ChapterOutlineCard card,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.surface,
    builder: (context) => OutlineEditorSheet(projectId: projectId, card: card),
  );
}

class OutlineEditorSheet extends ConsumerStatefulWidget {
  const OutlineEditorSheet({
    super.key,
    required this.projectId,
    required this.card,
  });

  final int projectId;
  final ChapterOutlineCard card;

  @override
  ConsumerState<OutlineEditorSheet> createState() => _OutlineEditorSheetState();
}

class _OutlineEditorSheetState extends ConsumerState<OutlineEditorSheet> {
  late final TextEditingController _goal;
  late final TextEditingController _conflict;
  late final TextEditingController _hook;
  late final TextEditingController _payoff;
  late final TextEditingController _pov;
  late final TextEditingController _budget;
  late final TextEditingController _summary;
  late final TextEditingController _note;
  bool _busy = false;

  ChapterOutlineCard get _card => widget.card;

  @override
  void initState() {
    super.initState();
    _goal = TextEditingController(text: _card.goal);
    _conflict = TextEditingController(text: _card.conflict);
    _hook = TextEditingController(text: _card.hook);
    _payoff = TextEditingController(text: _card.payoff);
    _pov = TextEditingController(text: _card.pov);
    _budget = TextEditingController(
      text: _card.wordBudget > 0 ? '${_card.wordBudget}' : '',
    );
    _summary = TextEditingController(text: _card.summary);
    _note = TextEditingController(text: _card.note);
  }

  @override
  void dispose() {
    for (final controller in [
      _goal,
      _conflict,
      _hook,
      _payoff,
      _pov,
      _budget,
      _summary,
      _note,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    await ref.read(outlineRepositoryProvider).saveOutline(
          projectId: widget.projectId,
          chapterId: _card.chapterId,
          goal: _goal.text.trim(),
          conflict: _conflict.text.trim(),
          hook: _hook.text.trim(),
          payoff: _payoff.text.trim(),
          pov: _pov.text.trim(),
          wordBudget: int.tryParse(_budget.text.trim()) ?? 0,
          summary: _summary.text.trim(),
          note: _note.text.trim(),
        );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空本章章纲？'),
        content: const Text('目标、冲突、钩子、概要和字数预算都会被清掉，正文不受影响。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    await ref.read(outlineRepositoryProvider).deleteOutline(_card.chapterId);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _card.title.isEmpty
                            ? '第 ${_card.index} 章'
                            : _card.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '第 ${_card.index} 章 · 正文 ${formatCount(_card.wordCount)} 字'
                        '${_card.wordBudget > 0 ? ' / 预算 ${formatCount(_card.wordBudget)} 字' : ''}',
                        style: context.texts.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '清空章纲',
                  onPressed: _busy ? null : _clear,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _OutlineField(
              controller: _goal,
              label: '本章目标',
              hint: '这一章要推进什么？主线走到哪一步',
              maxLines: 3,
            ),
            _OutlineField(
              controller: _conflict,
              label: '核心冲突',
              hint: '谁和谁拧着来，压力来自哪里',
              maxLines: 2,
            ),
            _OutlineField(
              controller: _hook,
              label: '章末钩子',
              hint: '结尾留什么问题/反转，让人想点下一章',
              maxLines: 2,
            ),
            _OutlineField(
              controller: _payoff,
              label: '爽点 / 兑现',
              hint: '这一章兑现或埋下什么（伏笔回收、能力升级）',
              maxLines: 2,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _OutlineField(
                    controller: _pov,
                    label: '视角 / 场景',
                    hint: '谁的视角，发生地',
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 140,
                  child: TextField(
                    controller: _budget,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: '字数预算',
                      hintText: '2000',
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_card.wordCount > 0 && (int.tryParse(_budget.text) ?? 0) > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: ProgressLine(
                        value: _card.wordCount /
                            (int.tryParse(_budget.text) ?? 1).toDouble(),
                        color: _card.wordCount >
                                (int.tryParse(_budget.text) ?? 1) * 1.4
                            ? Mo.vermilion
                            : Mo.jade,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _card.overBudget
                          ? '已超预算'
                          : '${(_card.wordCount / (int.tryParse(_budget.text) ?? 1) * 100).round()}%',
                      style: context.texts.labelSmall,
                    ),
                  ],
                ),
              ),
            _OutlineField(
              controller: _summary,
              label: '本章概要',
              hint: '一句话说清这一章发生了什么（可留空，之后自动回填）',
              maxLines: 3,
            ),
            _OutlineField(
              controller: _note,
              label: '备注',
              hint: '素材、要查的资料、写的时候的提醒',
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _busy ? null : () => Navigator.of(context).pop(false),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: _busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: const Text('保存章纲'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineField extends StatelessWidget {
  const _OutlineField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        minLines: 1,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          isDense: true,
        ),
      ),
    );
  }
}
