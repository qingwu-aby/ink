import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';

// ───────────────────────── 纯逻辑（供 test/outline_helpers_test.dart 直接调用） ─────────────────────────

/// 从人写的值里抠出参与比较的数字：「练气三层 / 12」→ 12、「23 岁」→ 23。
/// 之所以允许自由文本里带数字，是因为「12 级」「第三阶·12」这类写法太常见，
/// 强制纯数字会让作者把语境丢掉。
double? parseFactNumber(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(text);
  if (match == null) return null;
  return double.tryParse(match.group(0)!);
}

/// 展示用：有数值就把「原文（数值）」并排给出，
/// 这样作者能立刻确认校验器到底拿哪个数在比。
String formatFactNumber(String valueText, double? numeric) {
  final text = valueText.trim();
  if (numeric == null) return text.isEmpty ? '—' : text;
  final number = numeric == numeric.roundToDouble()
      ? numeric.toStringAsFixed(0)
      : numeric.toStringAsFixed(1);
  return text.isEmpty ? number : '$text（$number）';
}

// ───────────────────────────────────── 面板 ─────────────────────────────────────

/// 实体数值事实面板：嵌在实体详情/编辑页里，不单独成页。
/// 它只维护「随时间变化、且可以被机器比较的数字」，是 lint 检查
/// 「等级/年龄倒退」唯一的数据来源，所以顶部要讲清楚后果。
class FactsPanel extends ConsumerStatefulWidget {
  const FactsPanel(
      {super.key, required this.entityId, required this.projectId});

  final int entityId;
  final int projectId;

  @override
  ConsumerState<FactsPanel> createState() => _FactsPanelState();
}

class _FactsPanelState extends ConsumerState<FactsPanel> {
  @override
  Widget build(BuildContext context) {
    final facts = ref.watch(factsProvider(widget.entityId)).value;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return SectionCard(
      title: '数值事实',
      subtitle: '等级、年龄、寿数、功力这类会随剧情变化的数字。'
          '填了「数值」之后，一致性校验会检查同一事实不许倒退：更靠后的章节不能比前面小。',
      action: TextButton.icon(
        onPressed: facts == null ? null : () => _openEditor(),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('添加'),
      ),
      child: facts == null
          ? const SizedBox(
              height: 44,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : facts.isEmpty
              ? _buildEmptyHint(context)
              : _buildList(context, facts, wide),
    );
  }

  Widget _buildEmptyHint(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.tag_outlined, size: 18, color: context.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '还没有数值事实。比如「等级 / 练气九层 / 12 / 第 3 章起」'
            '「年龄 / 23 / 第 2 章起」。',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: context.muted, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, List<EntityFact> facts, bool wide) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final fact in facts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FactTile(
                fact: fact,
                onTap: () => _openEditor(fact: fact),
                onDelete: () => _delete(fact),
              ),
            ),
        ],
      );
    }
    // 宽屏两列：数值事实是「名—值」短行，单列会把屏幕中间拉出一条长白。
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final fact in facts)
              SizedBox(
                width: columnWidth,
                child: _FactTile(
                  fact: fact,
                  onTap: () => _openEditor(fact: fact),
                  onDelete: () => _delete(fact),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _openEditor({EntityFact? fact}) async {
    await showFactEditor(
      context,
      projectId: widget.projectId,
      entityId: widget.entityId,
      fact: fact,
    );
  }

  Future<void> _delete(EntityFact fact) async {
    final confirmed = await _confirm(
      context,
      title: '删除这条事实？',
      message: '「${fact.factKey}」不再参与一致性校验，历史章节里的数值也就没人管了。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(entitiesRepositoryProvider).deleteFact(fact.id);
  }
}

// ───────────────────────────────────── 单项 ─────────────────────────────────────

class _FactTile extends StatelessWidget {
  const _FactTile(
      {required this.fact, required this.onTap, required this.onDelete});

  final EntityFact fact;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasNumber = fact.numericValue != null;
    final note = fact.note.trim();
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fact.factKey,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(width: 6),
                        TagPill(
                          label: '第 ${fact.sinceChapter} 章起',
                          color: Mo.indigo,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatFactNumber(fact.valueText, fact.numericValue),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (!hasNumber) ...[
                      const SizedBox(height: 2),
                      Text(
                        '未填数值，不参与倒退校验',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: context.muted,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: context.muted),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: '删除这条事实',
                icon: const Icon(Icons.delete_outline, size: 18),
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────── 编辑 Sheet ─────────────────────────────────────

Future<void> showFactEditor(
  BuildContext context, {
  required int projectId,
  required int entityId,
  EntityFact? fact,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _FactEditorSheet(
      projectId: projectId,
      entityId: entityId,
      fact: fact,
    ),
  );
}

class _FactEditorSheet extends ConsumerStatefulWidget {
  const _FactEditorSheet({
    required this.projectId,
    required this.entityId,
    this.fact,
  });

  final int projectId;
  final int entityId;
  final EntityFact? fact;

  @override
  ConsumerState<_FactEditorSheet> createState() => _FactEditorSheetState();
}

class _FactEditorSheetState extends ConsumerState<_FactEditorSheet> {
  late final TextEditingController _key;
  late final TextEditingController _value;
  late final TextEditingController _numeric;
  late final TextEditingController _since;
  late final TextEditingController _note;
  bool _saving = false;

  bool get _isNew => widget.fact == null;

  @override
  void initState() {
    super.initState();
    final fact = widget.fact;
    _key = TextEditingController(text: fact?.factKey ?? '');
    _value = TextEditingController(text: fact?.valueText ?? '');
    _numeric = TextEditingController(
      text: fact?.numericValue == null ? '' : _numberText(fact!.numericValue!),
    );
    _since = TextEditingController(text: '${fact?.sinceChapter ?? 1}');
    _note = TextEditingController(text: fact?.note ?? '');
  }

  String _numberText(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  @override
  void dispose() {
    _key.dispose();
    _value.dispose();
    _numeric.dispose();
    _since.dispose();
    _note.dispose();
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
            Text(_isNew ? '添加数值事实' : '编辑数值事实',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(
              '同一个「事实名称」会在不同章节出现多次，校验器按章节顺序比较数值。'
              '数值留空只会展示，不参与比较。',
              style: theme.textTheme.bodySmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _key,
              decoration: const InputDecoration(
                labelText: '事实名称',
                hintText: '例如：等级 / 年龄 / 寿数',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _value,
              decoration: const InputDecoration(
                labelText: '原值（给人看）',
                hintText: '例如：练气九层',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _numeric,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(
                labelText: '数值（给校验器比）',
                hintText: '例如：12；留空即不参与倒退校验',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _since,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '从第几章起',
                hintText: '这条数值从哪一章开始成立',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              minLines: 1,
              decoration:
                  const InputDecoration(labelText: '备注', hintText: '为什么变、谁给的…'),
            ),
            const SizedBox(height: 18),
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
    final factKey = _key.text.trim();
    if (factKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('事实名称不能为空')),
      );
      return;
    }
    final since = int.tryParse(_since.text.trim()) ?? 1;
    setState(() => _saving = true);
    try {
      await ref.read(entitiesRepositoryProvider).upsertFact(
            id: widget.fact?.id,
            projectId: widget.projectId,
            entityId: widget.entityId,
            factKey: factKey,
            valueText: _value.text.trim(),
            numericValue: parseFactNumber(_numeric.text),
            sinceChapter: since < 1 ? 1 : since,
            note: _note.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final fact = widget.fact;
    if (fact == null) return;
    final confirmed = await _confirm(
      context,
      title: '删除这条事实？',
      message: '「${fact.factKey}」不再参与一致性校验。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(entitiesRepositoryProvider).deleteFact(fact.id);
    if (mounted) Navigator.of(context).pop();
  }
}

// ───────────────────────────────────── 共用 ─────────────────────────────────────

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
