import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../providers.dart';

// ───────────────────────── 纯逻辑（供 test/outline_helpers_test.dart 直接调用） ─────────────────────────

/// 事件的世界观归属：正传里发生的、正传之前的前史、以及不落在具体章的世界规则。
/// 它决定时间线怎么分组，也提示作者「这条是背景还是要真的写到正文里」。
const Map<String, String> eventKindLabels = {
  'plot': '正传',
  'backstory': '前史',
  'world': '设定',
};

const List<String> eventKinds = ['plot', 'backstory', 'world'];

String eventKindLabel(String kind) => eventKindLabels[kind] ?? '正传';

Color eventKindColor(String kind, Brightness brightness) {
  final base = switch (kind) {
    'backstory' => Mo.plum,
    'world' => Mo.jade,
    _ => Mo.indigo,
  };
  return brightness == Brightness.dark
      ? Color.lerp(base, Colors.white, 0.3)!
      : base;
}

/// 库里的 participants 是 JSON 数组字符串；编辑框里给人看的是「沈砚、老周」。
/// 两个方向都要转，因为人不会手写 JSON，但数据库需要稳定的结构。
List<String> splitParticipants(String text) => text
    .split(RegExp(r'[,，、/;；\n]'))
    .map((part) => part.trim())
    .where((part) => part.isNotEmpty)
    .toList();

String participantsToText(String raw) => parseStringList(raw).join('、');

String participantsFromText(String text) =>
    encodeStringList(splitParticipants(text));

List<String> participantsOf(String raw) => parseStringList(raw);

/// 一组事件：挂在某一章下，或全部挂在「前史 / 设定」这个虚拟组。
class EventGroup {
  const EventGroup({required this.chapter, required this.events});

  final Chapter? chapter;
  final List<StoryEvent> events;

  bool get isStandalone => chapter == null;

  String get title {
    final current = chapter;
    if (current == null) return '前史 / 设定';
    final name = current.title.trim();
    return name.isEmpty
        ? '第 ${current.index} 章'
        : '第 ${current.index} 章 · $name';
  }
}

/// 按章节分组并排序：章按 index 升序，章内按 order 再按 id。
/// 无章节（或所属章已被删）的事件归到「前史 / 设定」并放在最前面——
/// 前史在叙事时序上本来就先于正传，放最后会读起来很别扭。
List<EventGroup> groupEventsByChapter(
  List<StoryEvent> events,
  List<Chapter> chapters,
) {
  final orderedChapters = [...chapters]
    ..sort((a, b) => a.index.compareTo(b.index));
  final knownIds = {for (final chapter in orderedChapters) chapter.id};
  final byChapter = <int, List<StoryEvent>>{};
  final standalone = <StoryEvent>[];
  for (final event in events) {
    final chapterId = event.chapterId;
    if (chapterId == null || !knownIds.contains(chapterId)) {
      standalone.add(event);
    } else {
      byChapter.putIfAbsent(chapterId, () => []).add(event);
    }
  }

  int byOrder(StoryEvent a, StoryEvent b) {
    final bySort = a.order.compareTo(b.order);
    return bySort != 0 ? bySort : a.id.compareTo(b.id);
  }

  return [
    if (standalone.isNotEmpty)
      EventGroup(chapter: null, events: [...standalone]..sort(byOrder)),
    for (final chapter in orderedChapters)
      if (byChapter.containsKey(chapter.id))
        EventGroup(
            chapter: chapter,
            events: [...byChapter[chapter.id]!]..sort(byOrder)),
  ];
}

// ───────────────────────────────────── 页面 ─────────────────────────────────────

/// 事件时间线：按章分组的事件 CRUD。
/// 独立于章节正文单独维护，是因为一个事件经常跨章、需要参与多次校验，
/// 而正文里的段落会反复改稿。
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value;
    final events = ref.watch(eventsProvider(widget.projectId)).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('事件时间线'),
        actions: [
          IconButton(
            tooltip: '记录一个新事件',
            icon: const Icon(Icons.add),
            onPressed: chapters == null ? null : () => _openCreate(chapters),
          ),
        ],
      ),
      body: chapters == null || events == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : _buildBody(chapters, events),
    );
  }

  Widget _buildBody(List<Chapter> chapters, List<StoryEvent> events) {
    if (events.isEmpty) {
      return EmptyState(
        icon: Icons.timeline_outlined,
        title: '还没有事件',
        description: '事件是「必须发生过的事」：谁在第几章做了什么的硬事实。'
            '写正文前先把关键事件钉在时间线上，比事后通读找矛盾便宜得多。',
        action: FilledButton.icon(
          onPressed: () => _openCreate(chapters),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('记录第一个事件'),
        ),
      );
    }
    final groups = groupEventsByChapter(events, chapters);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      itemCount: groups.length,
      itemBuilder: (context, index) =>
          _buildGroup(context, groups[index], chapters, first: index == 0),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    EventGroup group,
    List<Chapter> chapters, {
    required bool first,
  }) {
    final theme = Theme.of(context);
    final muted = context.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(2, first ? 2 : 14, 2, 8),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: group.isStandalone
                      ? Mo.plum.withValues(alpha: 0.13)
                      : context.sunken,
                  borderRadius: BorderRadius.circular(Radii.xs),
                  border: Border.all(color: context.border),
                ),
                child: group.isStandalone
                    ? Icon(Icons.history_edu, size: 14, color: Mo.plum)
                    : Text(
                        '${group.chapter!.index}',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: context.soft),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  group.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                '${group.events.length} 条',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
        for (final event in group.events) ...[
          _EventTile(
            event: event,
            onTap: () => _openEdit(chapters, event),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Future<void> _openCreate(List<Chapter> chapters) async {
    await showEventEditor(
      context,
      projectId: widget.projectId,
      chapters: chapters,
    );
  }

  Future<void> _openEdit(List<Chapter> chapters, StoryEvent event) async {
    await showEventEditor(
      context,
      projectId: widget.projectId,
      chapters: chapters,
      event: event,
    );
  }
}

// ───────────────────────────────────── 事件卡片 ─────────────────────────────────────

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, required this.onTap});

  final StoryEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = eventKindColor(event.kind, theme.brightness);
    final participants = participantsOf(event.participants);
    final when = event.whenText.trim();

    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 6),
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              event.title.trim().isEmpty
                                  ? '未命名事件'
                                  : event.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          const SizedBox(width: 6),
                          TagPill(
                              label: eventKindLabel(event.kind), color: color),
                        ],
                      ),
                      if (when.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.schedule,
                                size: 11, color: context.muted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                when,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall
                                    ?.copyWith(color: context.muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (participants.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final name in participants)
                              TagPill(label: name, color: context.soft),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────── 编辑 Sheet ─────────────────────────────────────

Future<void> showEventEditor(
  BuildContext context, {
  required int projectId,
  required List<Chapter> chapters,
  StoryEvent? event,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EventEditorSheet(
      projectId: projectId,
      chapters: chapters,
      event: event,
    ),
  );
}

class _EventEditorSheet extends ConsumerStatefulWidget {
  const _EventEditorSheet({
    required this.projectId,
    required this.chapters,
    this.event,
  });

  final int projectId;
  final List<Chapter> chapters;
  final StoryEvent? event;

  @override
  ConsumerState<_EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends ConsumerState<_EventEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _when;
  late final TextEditingController _detail;
  late final TextEditingController _participants;
  late String _kind;

  /// -1 代表「不挂章节」；用哨兵值而不是 null，是为了让下拉的 value 非空，
  /// 也省掉 `DropdownButtonFormField<int?>` 那套可空泛型的麻烦。
  late int _chapterId;
  bool _saving = false;

  bool get _isNew => widget.event == null;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _title = TextEditingController(text: event?.title ?? '');
    _when = TextEditingController(text: event?.whenText ?? '');
    _detail = TextEditingController(text: event?.detail ?? '');
    _participants = TextEditingController(
      text: event == null ? '' : participantsToText(event.participants),
    );
    _kind = event?.kind ?? 'plot';
    _chapterId = event?.chapterId ??
        (widget.chapters.isEmpty ? -1 : widget.chapters.first.id);
  }

  @override
  void dispose() {
    _title.dispose();
    _when.dispose();
    _detail.dispose();
    _participants.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final chapters = [...widget.chapters]
      ..sort((a, b) => a.index.compareTo(b.index));
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isNew ? '记录事件' : '编辑事件',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(
              '事件要能被「第几章、谁在场」定位。时间描述写相对说法（三日前、入夜）比绝对日期更耐用。',
              style: theme.textTheme.bodySmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration:
                  const InputDecoration(labelText: '标题', hintText: '例如：沈砚发现密信'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _chapterId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: '所属章节'),
              items: [
                const DropdownMenuItem(value: -1, child: Text('前史 / 设定（不挂章节）')),
                for (final chapter in chapters)
                  DropdownMenuItem(
                    value: chapter.id,
                    child: Text(
                      chapter.title.trim().isEmpty
                          ? '第 ${chapter.index} 章'
                          : '第 ${chapter.index} 章 · ${chapter.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _chapterId = value ?? -1),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _when,
              decoration: const InputDecoration(
                  labelText: '时间描述', hintText: '例如：入夜后一个时辰'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _participants,
              decoration: const InputDecoration(
                labelText: '参与者',
                hintText: '用逗号或顿号分隔，例如：沈砚、老周',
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
                for (final kind in eventKinds)
                  _SelectChip(
                    label: eventKindLabel(kind),
                    color: eventKindColor(kind, theme.brightness),
                    selected: _kind == kind,
                    onTap: () => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detail,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: '详情',
                hintText: '发生了什么、留下了什么后果',
              ),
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
    final chapterId = _chapterId == -1 ? null : _chapterId;
    setState(() => _saving = true);
    try {
      final event = widget.event;
      if (event == null) {
        await ref.read(eventsRepositoryProvider).createEvent(
              projectId: widget.projectId,
              chapterId: chapterId,
              title: _title.text.trim(),
              detail: _detail.text.trim(),
              participants: splitParticipants(_participants.text),
              whenText: _when.text.trim(),
              kind: _kind,
            );
      } else {
        await ref.read(eventsRepositoryProvider).updateEvent(event.copyWith(
              // 可空列在 drift 的 copyWith 里是 Value<int?>，传 null 必须显式包 Value，
              // 否则「清空章节」这个操作会被当成「不修改」。
              chapterId: Value<int?>(chapterId),
              title: _title.text.trim(),
              detail: _detail.text.trim(),
              // StoryEvent.participants 在库里是 JSON 字符串（createEvent 才接收 List），
              // updateEvent 直接写整行，所以这里必须自己序列化。
              participants: participantsFromText(_participants.text),
              whenText: _when.text.trim(),
              kind: _kind,
            ));
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final event = widget.event;
    if (event == null) return;
    final confirmed = await _confirm(
      context,
      title: '删除事件？',
      message:
          '「${event.title.trim().isEmpty ? '未命名事件' : event.title}」会从时间线上移除。',
    );
    if (confirmed != true || !mounted) return;
    await ref.read(eventsRepositoryProvider).deleteEvent(event.id);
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
