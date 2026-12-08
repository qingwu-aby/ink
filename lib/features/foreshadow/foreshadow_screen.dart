import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';
import '../editor/chapter_ux_helpers.dart';

/// 伏笔清单：按「埋设章 → 回收章」看一条线什么时候兑现，
/// 埋下超过 3 章还没回收的会被标黄提醒。
///
/// DAO：`createForeshadow` / `updateForeshadow` / `resolveForeshadow` /
/// `setForeshadowStatus` / `deleteForeshadow`，所以这里的编辑是全字段的。
class ForeshadowScreen extends ConsumerStatefulWidget {
  const ForeshadowScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ForeshadowScreen> createState() => _ForeshadowScreenState();
}

class _ForeshadowScreenState extends ConsumerState<ForeshadowScreen> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  ForeshadowFilter _filter = ForeshadowFilter.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value ??
        const <Chapter>[];
    final foreshadows =
        ref.watch(foreshadowsProvider(widget.projectId)).value ??
            const <Foreshadow>[];
    final sorted =
        sortChaptersByIndex(chapters).map((chapter) => chapter.index).toList();
    final latestIndex = sorted.isEmpty ? 0 : sorted.last;

    final counts = <ForeshadowFilter, int>{
      ForeshadowFilter.all: foreshadows.length,
      for (final filter in ForeshadowFilter.values)
        if (filter != ForeshadowFilter.all)
          filter: foreshadows
              .where((item) => foreshadowMatchesFilter(item, filter))
              .length,
    };

    final visible = foreshadows
        .where((item) => foreshadowMatchesFilter(item, _filter))
        .where((item) => foreshadowMatchesQuery(item, _query))
        .toList()
      ..sort((a, b) {
        final byPlant = a.plantedChapter.compareTo(b.plantedChapter);
        return byPlant != 0 ? byPlant : a.id.compareTo(b.id);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('伏笔'),
        actions: [
          IconButton(
            tooltip: '新建伏笔',
            onPressed: () => _openSheet(chapters, latestIndex),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _search,
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 200), () {
                  if (mounted) setState(() => _query = value.trim());
                });
              },
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search, size: 18),
                hintText: '搜伏笔内容',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final filter in ForeshadowFilter.values) ...[
                  ChoiceChip(
                    label: Text('${filter.label} ${counts[filter] ?? 0}'),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                    showCheckmark: false,
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: foreshadows.isEmpty
                ? EmptyState(
                    icon: Icons.link_outlined,
                    title: '还没埋过伏笔',
                    description: '把「这件事后面要回收」的钩子记下来，写到回收那一章时标一下，就不容易忘。',
                    action: FilledButton(
                      onPressed: () => _openSheet(chapters, latestIndex),
                      child: const Text('记一条伏笔'),
                    ),
                  )
                : visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.filter_alt_off_outlined,
                        title: '没有对上的伏笔',
                        description: '换个筛选条件或者清一下搜索词再看看。',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final item = visible[index];
                          final planted =
                              chapterIndexFor(item.plantedChapter, sorted);
                          final resolved = item.resolvedChapter == null
                              ? null
                              : chapterIndexFor(item.resolvedChapter!, sorted);
                          return _ForeshadowTile(
                            key: ValueKey(item.id),
                            foreshadow: item,
                            plantedIndex: planted,
                            resolvedIndex: resolved,
                            overdueChapters: foreshadowOverdueChapters(
                              plantedChapter: item.plantedChapter,
                              resolvedChapter: item.resolvedChapter,
                              latestChapter: latestIndex,
                            ),
                            onEdit: () => _openSheet(chapters, latestIndex,
                                existing: item),
                            onResolve: () => _resolve(item, latestIndex),
                            onAbandon: () => _setStatus(
                              item,
                              'abandoned',
                              '已把这条线标成废弃',
                            ),
                            onReopen: () => _setStatus(item, 'open', '已恢复为未回收'),
                            onDelete: () => _delete(item),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSheet(
    List<Chapter> chapters,
    int latestIndex, {
    Foreshadow? existing,
  }) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ForeshadowSheet(
        projectId: widget.projectId,
        chapterIndexes:
            sortChaptersByIndex(chapters).map((c) => c.index).toList(),
        latestIndex: latestIndex,
        existing: existing,
      ),
    );
    if (message != null && mounted) _toast(message);
  }

  Future<void> _resolve(Foreshadow foreshadow, int latestIndex) async {
    final chapter = await showDialog<int>(
      context: context,
      builder: (context) => _ChapterPickerDialog(
        title: '在第几章回收？',
        initial: latestIndex == 0 ? 1 : latestIndex,
      ),
    );
    if (chapter == null || !mounted) return;
    await ref
        .read(foreshadowRepositoryProvider)
        .resolveForeshadow(foreshadow.id, chapter);
    if (mounted) _toast('已标记在第 $chapter 章回收');
  }

  Future<void> _setStatus(
    Foreshadow foreshadow,
    String status,
    String message,
  ) async {
    await ref
        .read(foreshadowRepositoryProvider)
        .setForeshadowStatus(foreshadow.id, status);
    if (mounted) _toast(message);
  }

  Future<void> _delete(Foreshadow foreshadow) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删掉这条伏笔？'),
        content: Text('「${foreshadow.hook}」删掉之后就找不回来了。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref
        .read(foreshadowRepositoryProvider)
        .deleteForeshadow(foreshadow.id);
    if (mounted) _toast('已删掉那条伏笔');
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ForeshadowTile extends StatelessWidget {
  const _ForeshadowTile({
    super.key,
    required this.foreshadow,
    required this.plantedIndex,
    required this.resolvedIndex,
    required this.overdueChapters,
    required this.onEdit,
    required this.onResolve,
    required this.onAbandon,
    required this.onReopen,
    required this.onDelete,
  });

  final Foreshadow foreshadow;
  final int plantedIndex;
  final int? resolvedIndex;

  /// 未回收时距离最新章已经过了几章；没逾期就是 null。
  final int? overdueChapters;
  final VoidCallback onEdit;
  final VoidCallback onResolve;
  final VoidCallback onAbandon;
  final VoidCallback onReopen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const warning = Mo.gold;
    // 提升成局部变量，字段不参与类型提升
    final resolved = resolvedIndex;
    final overdue = overdueChapters;
    final isResolved = isForeshadowResolved(foreshadow);
    final isAbandoned = foreshadow.status == 'abandoned';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(
            color: overdue != null
                ? warning.withValues(alpha: 0.55)
                : context.border,
          ),
        ),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(Radii.sm),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatusChip(
                            status: foreshadow.status,
                            resolved: isResolved,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              foreshadow.hook,
                              style: context.texts.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TagPill(
                            label: '${chapterLabel(plantedIndex)} 埋',
                            color: Mo.indigo,
                          ),
                          Icon(
                            Icons.arrow_right_alt,
                            size: 16,
                            color: context.muted,
                          ),
                          TagPill(
                            label: resolved == null
                                ? '第 ? 章 收'
                                : '${chapterLabel(resolved)} 收',
                            color: resolved == null ? context.muted : Mo.jade,
                          ),
                          if (overdue != null)
                            TagPill(
                              label: '已过 $overdue 章',
                              icon: Icons.warning_amber_outlined,
                              color: warning,
                            ),
                        ],
                      ),
                      if (foreshadow.note.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          excerpt(foreshadow.note, max: 70),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: '更多',
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.more_vert, size: 18, color: context.muted),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                        break;
                      case 'resolve':
                        onResolve();
                        break;
                      case 'abandon':
                        onAbandon();
                        break;
                      case 'reopen':
                        onReopen();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('编辑')),
                    if (!isResolved && !isAbandoned)
                      const PopupMenuItem(
                        value: 'resolve',
                        child: Text('标记已回收'),
                      ),
                    if (!isResolved && !isAbandoned)
                      const PopupMenuItem(
                        value: 'abandon',
                        child: Text('标记废弃'),
                      ),
                    if (isResolved || isAbandoned)
                      const PopupMenuItem(
                        value: 'reopen',
                        child: Text('恢复为未回收'),
                      ),
                    const PopupMenuItem(value: 'delete', child: Text('删除')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.resolved});

  final String status;
  final bool resolved;

  @override
  Widget build(BuildContext context) {
    if (status == 'abandoned') {
      return TagPill(label: '废弃', color: context.muted);
    }
    if (resolved) {
      return TagPill(label: '已回收', color: Mo.jade);
    }
    return TagPill(label: '未回收', color: Mo.vermilion);
  }
}

/// 新建 / 编辑伏笔的底部表单。
class _ForeshadowSheet extends ConsumerStatefulWidget {
  const _ForeshadowSheet({
    required this.projectId,
    required this.chapterIndexes,
    required this.latestIndex,
    this.existing,
  });

  final int projectId;
  final List<int> chapterIndexes;
  final int latestIndex;
  final Foreshadow? existing;

  @override
  ConsumerState<_ForeshadowSheet> createState() => _ForeshadowSheetState();
}

class _ForeshadowSheetState extends ConsumerState<_ForeshadowSheet> {
  late final TextEditingController _hook;
  late final TextEditingController _note;
  late int _planted;
  late int _statusIndex;
  int? _resolved;
  bool _busy = false;

  static const _statuses = <(String, String)>[
    ('open', '未回收'),
    ('resolved', '已回收'),
    ('abandoned', '废弃（不再提醒）'),
  ];

  bool get _isEdit => widget.existing != null;

  List<int> get _options =>
      widget.chapterIndexes.isEmpty ? const [1] : widget.chapterIndexes;

  int get _defaultResolveIndex =>
      widget.latestIndex > 0 ? widget.latestIndex : _options.first;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _hook = TextEditingController(text: existing?.hook ?? '');
    _note = TextEditingController(text: existing?.note ?? '');
    _planted = existing?.plantedChapter ??
        (widget.latestIndex == 0 ? 1 : widget.latestIndex);
    _resolved = existing?.resolvedChapter;
    final status = existing?.status ?? 'open';
    final index = _statuses.indexWhere((entry) => entry.$1 == status);
    _statusIndex = index < 0 ? 0 : index;
  }

  @override
  void dispose() {
    _hook.dispose();
    _note.dispose();
    super.dispose();
  }

  /// 「回收章」和「状态」互相约束：填了回收章自然是已回收，
  /// 选了已回收就补一个默认回收章，选了未回收就清空回收章。
  void _onResolvedChanged(int? value) {
    setState(() {
      _resolved = value;
      if (value == null && _statusIndex == 1) _statusIndex = 0;
      if (value != null && _statusIndex == 2) _statusIndex = 1;
    });
  }

  void _onStatusChanged(int index) {
    setState(() {
      _statusIndex = index;
      if (index == 1 && _resolved == null) _resolved = _defaultResolveIndex;
      if (index == 0) _resolved = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_busy && _hook.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEdit ? '编辑伏笔' : '记一条伏笔',
                    style: context.texts.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: '关闭',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _hook,
              autofocus: !_isEdit,
              minLines: 1,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: '伏笔内容',
                hintText: '例：老周腰间的玉佩，和祠堂里的牌位是一对',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _planted,
                    decoration: const InputDecoration(labelText: '埋设章节'),
                    items: [
                      for (final index in _options)
                        DropdownMenuItem(
                            value: index, child: Text('第 $index 章')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _planted = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: _resolved,
                    decoration: const InputDecoration(labelText: '回收章节'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('还没回收'),
                      ),
                      for (final index in _options)
                        DropdownMenuItem<int?>(
                          value: index,
                          child: Text('第 $index 章'),
                        ),
                    ],
                    onChanged: _onResolvedChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _statusIndex,
              decoration: const InputDecoration(labelText: '状态'),
              items: [
                for (var i = 0; i < _statuses.length; i++)
                  DropdownMenuItem(value: i, child: Text(_statuses[i].$2)),
              ],
              onChanged: (value) {
                if (value != null) _onStatusChanged(value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '备注',
                hintText: '打算怎么回收、和谁有关……',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: canSave ? _save : null,
              icon: Icon(_isEdit ? Icons.check : Icons.add, size: 18),
              label: Text(_isEdit ? '保存' : '记下来'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final hook = _hook.text.trim();
    if (hook.isEmpty) return;
    final existing = widget.existing;
    final resolved = _resolved;
    // 回收章优先：填了回收章就是已回收；没填就不能停在「已回收」
    final status = _statuses[_statusIndex].$1 == 'abandoned'
        ? 'abandoned'
        : (resolved != null ? 'resolved' : 'open');
    setState(() => _busy = true);

    if (existing != null) {
      await ref.read(foreshadowRepositoryProvider).updateForeshadow(
            existing.copyWith(
              hook: hook,
              plantedChapter: _planted,
              resolvedChapter: Value(resolved),
              status: status,
              note: _note.text.trim(),
            ),
          );
      if (mounted) Navigator.pop(context, '已保存这条伏笔');
      return;
    }

    final id = await ref.read(foreshadowRepositoryProvider).createForeshadow(
          projectId: widget.projectId,
          hook: hook,
          plantedChapter: _planted,
          resolvedChapter: resolved,
          note: _note.text.trim(),
        );
    if (resolved != null)
      await ref
          .read(foreshadowRepositoryProvider)
          .resolveForeshadow(id, resolved);
    if (status == 'abandoned')
      await ref
          .read(foreshadowRepositoryProvider)
          .setForeshadowStatus(id, 'abandoned');
    if (mounted) Navigator.pop(context, '记下了一条伏笔');
  }
}

/// 快选一个章节号（回收伏笔用）。
class _ChapterPickerDialog extends StatefulWidget {
  const _ChapterPickerDialog({required this.title, required this.initial});

  final String title;
  final int initial;

  @override
  State<_ChapterPickerDialog> createState() => _ChapterPickerDialogState();
}

class _ChapterPickerDialogState extends State<_ChapterPickerDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial.toString(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: '章节序号'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final value = int.tryParse(_controller.text.trim());
            Navigator.pop(context, value != null && value > 0 ? value : null);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
