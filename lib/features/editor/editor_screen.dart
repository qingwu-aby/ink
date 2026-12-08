import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/llm/llm_client.dart';
import '../../domain/taxonomy.dart';
import '../../domain/text/draft_journal.dart';
import '../../core/theme/entity_kind_visuals.dart';
import '../../domain/text/entity_matcher.dart';
import '../../providers.dart';
import '../ai/review_panel.dart';
import '../entities/entity_sheet.dart';
import '../outline/outline_editor_sheet.dart';
import 'editor_structure_panel.dart';
import 'highlight_controller.dart';
import 'smart_typing.dart';

/// 自动历史版本的节流：同一章 10 分钟内只留一份自动快照。
///
/// 手动「存快照」走 source='manual'，不受这个限制。时间戳来自
/// `chapterVersionsProvider` 里最新一条的 createdAt，所以换设备/重开 App 也成立。
bool shouldRecordAutoVersion({
  required DateTime? lastAt,
  required DateTime now,
  Duration minInterval = const Duration(minutes: 10),
}) {
  if (lastAt == null) return true;
  final elapsed = now.difference(lastAt);
  // 时钟回拨或脏数据：宁可少存一份，也不要刷出一堆重复历史
  if (elapsed.isNegative) return false;
  return elapsed >= minInterval;
}

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({
    super.key,
    required this.projectId,
    required this.chapterId,
    this.initialOffset,
  });

  final int projectId;
  final int chapterId;

  /// 从检索结果点进来时，直接落到命中的段落
  final int? initialOffset;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen>
    with WidgetsBindingObserver {
  EntityHighlightController? _body;
  final _title = TextEditingController();
  final _focusNode = FocusNode();
  final _bodyScroll = ScrollController();
  Timer? _debounce;
  Chapter? _chapter;
  bool _focusMode = false;

  /// 打字机模式：光标始终停在视口偏上方（约 42% 处），不用低头追字。
  bool _typewriter = true;

  /// 智能标点：输入「“」自动补「”」，输入法组字期间不插手。
  bool _autoPair = true;

  bool _saving = false;
  bool _snapshotSaving = false;
  String? _peekEntityId;

  /// 自动保存串行化：前一轮没写完时下一轮排队，避免 mentions/段落索引与正文错位。
  Future<void> _saveChain = Future<void>.value();

  /// 最近一次落库失败的原因。非空时顶栏亮红点，作者能点重试。
  String? _saveError;

  /// 底部字数（250ms 防抖更新，不在每击键的 build 里全量数）。
  int _wordCount = 0;
  Timer? _wordTimer;

  /// 本次打开这一章时的字数，用来在底部显示「本次 +N 字」。
  int? _sessionStartWords;
  DateTime? _sessionStartAt;

  /// TextField 实际排版宽度，打字机滚动要按它算光标位置。
  double? _bodyWidth;

  /// 上次写自动历史版本的时间；数据库里读不到时兜底用。
  DateTime? _lastAutoVersionAt;

  /// 崩溃恢复：编辑器每打字一小会儿就把全文写到磁盘，落库成功后删掉。
  DraftJournal? _journal;
  Timer? _journalTimer;
  DateTime? _lastJournalWrite;

  /// 上次打开这一章时在磁盘上捡到的、没进数据库的草稿。
  DraftJournalEntry? _recoveredDraft;

  /// 右侧结构面板（章纲 / 人物 / 伏笔）是否展开。
  bool _showStructure = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _boot();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 切后台/锁屏：没时间等 debounce，立刻把最后一笔写进日志并尝试落库。
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _flushNow();
    }
  }

  Future<void> _boot() async {
    final chapter =
        await ref.read(chaptersRepositoryProvider).getChapter(widget.chapterId);
    if (!mounted || chapter == null) return;
    final entities =
        await ref.read(entitiesRepositoryProvider).entitiesOf(widget.projectId);
    if (!mounted) return;

    _chapter = chapter;
    _title.text = chapter.title;
    _sessionStartWords = countWords(chapter.body);
    _wordCount = _sessionStartWords ?? 0;
    _sessionStartAt = DateTime.now();
    _body = EntityHighlightController(
      matcher: EntityMatcher(entities),
      entityById: {for (final e in entities) e.id: e},
      dark: Theme.of(context).brightness == Brightness.dark,
    )
      ..text = chapter.body
      ..addListener(_onBodyChanged);
    setState(() {});

    await _loadJournal(chapter);

    final offset = widget.initialOffset;
    if (offset != null && offset > 0 && offset <= chapter.body.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _focusNode.requestFocus();
        _body?.selection = TextSelection.collapsed(offset: offset);
      });
    }
  }

  /// 打开这一章时看看磁盘上有没有没落库的正文。
  Future<void> _loadJournal(Chapter chapter) async {
    try {
      final journal = await ref.read(draftJournalProvider.future);
      if (!mounted) return;
      _journal = journal;
      final entry = await journal.read(chapter.id);
      if (!mounted || entry == null) return;
      if (entry.body == chapter.body) {
        // 内容一致说明上次已经保存过了，日志是多余的
        await journal.clear(chapter.id);
        return;
      }
      setState(() => _recoveredDraft = entry);
    } catch (_) {
      // 目录不可写/日志损坏都不该影响写作
    }
  }

  /// 打字时把最新正文写进本地日志：最多 2 秒一笔，避免每个字符都碰磁盘。
  void _journalize() {
    final journal = _journal;
    if (journal == null) return;
    final now = DateTime.now();
    final last = _lastJournalWrite;
    if (last == null || now.difference(last) >= const Duration(seconds: 2)) {
      _writeJournal(journal);
      return;
    }
    _journalTimer ??= Timer(
      const Duration(seconds: 2) - now.difference(last),
      () {
        _journalTimer = null;
        _writeJournal(journal);
      },
    );
  }

  void _writeJournal(DraftJournal journal) {
    final chapter = _chapter;
    final controller = _body;
    if (chapter == null || controller == null) {
      return;
    }
    _lastJournalWrite = DateTime.now();
    unawaited(journal.write(
      chapterId: chapter.id,
      projectId: widget.projectId,
      body: controller.text,
    ));
  }

  /// 切后台/关窗前：立刻把当前正文写进磁盘日志（同步性最好的兜底），并试一次落库。
  void _flushNow() {
    final chapter = _chapter;
    final controller = _body;
    final journal = _journal;
    if (chapter == null || controller == null || journal == null) return;
    if (controller.text == chapter.body) return;
    _lastJournalWrite = DateTime.now();
    unawaited(journal.write(
      chapterId: chapter.id,
      projectId: widget.projectId,
      body: controller.text,
    ));
    unawaited(_persist());
  }

  /// 用磁盘上的草稿覆盖当前正文，随后立刻落库。
  Future<void> _restoreDraft() async {
    final draft = _recoveredDraft;
    final chapter = _chapter;
    final controller = _body;
    if (draft == null || controller == null || chapter == null) return;
    // 草稿比数据库里的正文还旧时，恢复等于用旧字盖掉新字：先问一句。
    if (draft.savedAt.isBefore(chapter.updatedAt) &&
        draft.body != controller.text) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('草稿比正文旧'),
          content: const Text(
            '这份草稿生成于上次落库之前。恢复会用草稿覆盖当前正文，'
            '当前界面上还没保存的文字会丢。仍要恢复吗？',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('不恢复'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('仍然恢复'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    final offset = controller.selection.isValid
        ? controller.selection.baseOffset
        : draft.body.length;
    controller.value = TextEditingValue(
      text: draft.body,
      selection: TextSelection.collapsed(
        offset: offset.clamp(0, draft.body.length),
      ),
    );
    setState(() => _recoveredDraft = null);
    _journalTimer?.cancel();
    _journalTimer = null;
    _lastJournalWrite = null;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _persist);
  }

  /// 丢掉草稿：删掉日志，之后按数据库里的正文走。
  Future<void> _discardDraft() async {
    final draft = _recoveredDraft;
    if (draft == null) return;
    setState(() => _recoveredDraft = null);
    _lastJournalWrite = null;
    await _journal?.clear(draft.chapterId);
  }

  String _formatDraftTime(DateTime time) {
    final local = time.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.month}月${local.day}日 ${two(local.hour)}:${two(local.minute)}';
  }

  Widget _recoveredBanner(DraftJournalEntry draft) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: Mo.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: Mo.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_toggle_off, size: 18, color: Mo.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '捡到一份没落库的草稿 · ${_formatDraftTime(draft.savedAt)} · '
              '${countWords(draft.body)} 字',
              style: context.texts.labelMedium,
            ),
          ),
          TextButton(
            onPressed: () => unawaited(_restoreDraft()),
            child: const Text('恢复'),
          ),
          TextButton(
            onPressed: () => unawaited(_discardDraft()),
            child: const Text('丢弃'),
          ),
        ],
      ),
    );
  }

  void _onBodyChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), _persist);
    _journalize();
    // 字数统计别每击键都全量数一遍（长文会掉帧），250ms 防抖。
    _wordTimer?.cancel();
    _wordTimer = Timer(const Duration(milliseconds: 250), () {
      final controller = _body;
      if (!mounted || controller == null) return;
      setState(() => _wordCount = countWords(controller.text));
    });
    _scheduleTypewriterScroll();
    setState(() {});
  }

  TextStyle _bodyStyle() => TextStyle(
        fontSize: _focusMode ? 18.5 : 17.5,
        height: 1.95,
        letterSpacing: 0.25,
        color: Theme.of(context).colorScheme.onSurface,
        fontFamily: Serif.family,
        fontFamilyFallback: Serif.fallback,
      );

  void _toggleFocus() {
    final next = !_focusMode;
    _body?.setParagraphHighlight(next);
    setState(() => _focusMode = next);
    if (next) _scheduleTypewriterScroll();
  }

  /// 打字机滚动：算出光标所在行，把它稳稳放在视口 42% 高度处。
  void _scheduleTypewriterScroll() {
    if (!_typewriter || !_focusMode) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applyTypewriterScroll();
    });
  }

  void _applyTypewriterScroll() {
    final controller = _body;
    final width = _bodyWidth;
    if (controller == null || width == null || width <= 8) return;
    final selection = controller.selection;
    if (!selection.isValid || !selection.isCollapsed) return;
    if (!_bodyScroll.hasClients) return;

    final offset = selection.baseOffset.clamp(0, controller.text.length);
    final painter = TextPainter(
      text: TextSpan(text: controller.text, style: _bodyStyle()),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    final caret = painter.getOffsetForCaret(
      TextPosition(offset: offset),
      Rect.zero,
    );
    final lineHeight = painter.preferredLineHeight;
    painter.dispose();

    final position = _bodyScroll.position;
    final target =
        caret.dy - position.viewportDimension * 0.42 + lineHeight / 2;
    final max = position.maxScrollExtent;
    final clamped = target < 0 ? 0.0 : (target > max ? max : target);
    if ((clamped - position.pixels).abs() < 8) return;
    _bodyScroll.jumpTo(clamped);
  }

  /// Alt+↑/↓ 在段落之间跳，不逐行挪。
  void _jumpParagraph(int direction) {
    final controller = _body;
    if (controller == null) return;
    final base =
        controller.selection.isValid ? controller.selection.baseOffset : 0;
    final target = direction > 0
        ? nextParagraphOffset(controller.text, base)
        : previousParagraphOffset(controller.text, base);
    controller.selection = TextSelection.collapsed(offset: target);
    _focusNode.requestFocus();
  }

  List<Chapter> get _orderedChapters =>
      ref.read(chaptersProvider(widget.projectId)).value ?? const <Chapter>[];

  Chapter? get _prevChapter => _siblingChapter(-1);

  Chapter? get _nextChapter => _siblingChapter(1);

  Chapter? _siblingChapter(int delta) {
    final chapters = _orderedChapters;
    final currentIndex = chapters.indexWhere((c) => c.id == widget.chapterId);
    if (currentIndex < 0) return null;
    final target = currentIndex + delta;
    if (target < 0 || target >= chapters.length) return null;
    return chapters[target];
  }

  void _goToChapter(Chapter? chapter) {
    if (chapter == null) return;
    context.pushReplacement('/p/${widget.projectId}/chapter/${chapter.id}');
  }

  /// 排版清理：空行、行尾空白、中文旁半角标点、省略号破折号。
  Future<void> _cleanLayout() async {
    final controller = _body;
    if (controller == null) return;
    final result = cleanLayout(controller.text);
    final messenger = ScaffoldMessenger.of(context);
    if (!result.changed) {
      messenger.showSnackBar(
        const SnackBar(content: Text('这章已经挺干净，没找到要清理的地方')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('排版清理'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('会改动 ${result.changes} 处：',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final detail in result.details)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('· $detail',
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              const SizedBox(height: 12),
              Text('改完还能 Ctrl+Z 撤回来。',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('算了')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('清理')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final offset = controller.selection.baseOffset;
    controller.value = TextEditingValue(
      text: result.text,
      selection: TextSelection.collapsed(
        offset: offset < 0 ? 0 : offset.clamp(0, result.text.length),
      ),
    );
  }

  /// 自动保存入口：串行排队，前一轮失败不会卡住后一轮。
  Future<void> _persist() {
    final next = _saveChain.then((_) => _persistOnce());
    _saveChain = next.catchError((_) {});
    return next;
  }

  Future<void> _persistOnce() async {
    final chapter = _chapter;
    final controller = _body;
    if (chapter == null || controller == null) return;
    final body = controller.text;
    if (body == chapter.body) return;

    // 存这一瞬间的正文；保存过程中作者又打了字的话，等下一轮 debounce 存新的。
    if (mounted) setState(() => _saving = true);
    try {
      final entities = await ref
          .read(entitiesRepositoryProvider)
          .entitiesOf(widget.projectId);
      final spans = EntityMatcher(entities).scan(body);
      // 正文、提及、段落索引一个事务写完：失败时三者一起回滚，不会只存正文。
      await ref.read(chaptersRepositoryProvider).saveChapterContent(
            chapterId: chapter.id,
            projectId: widget.projectId,
            body: body,
            mentions: spans,
          );
      await _recordAutoVersion(chapter, body);
      _chapter = chapter.copyWith(
        body: body,
        wordCount: countWords(body),
        updatedAt: DateTime.now(),
      );

      // 正文已经落库，磁盘上的临时草稿没用了。
      // 注意：保存期间又改了字的话，草稿里可能比库里新，先别删。
      final journal = _journal;
      if (journal != null && controller.text == body) {
        _journalTimer?.cancel();
        _journalTimer = null;
        _lastJournalWrite = null;
        unawaited(journal.clear(chapter.id));
      }
      if (mounted) setState(() => _saveError = null);
    } catch (error) {
      // 磁盘满/库锁/迁移异常：正文只在内存里，必须先写日志兜底，再让作者看见。
      final journal = _journal;
      if (journal != null) {
        unawaited(journal.write(
          chapterId: chapter.id,
          projectId: widget.projectId,
          body: body,
        ));
      }
      if (mounted) {
        setState(() => _saveError = '$error');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败，正文已留在本地草稿：$error'),
            action: SnackBarAction(
              label: '重试',
              onPressed: () => unawaited(_persist()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 自动历史版本：同一章 10 分钟内只留一份，避免每次自动保存都堆一条。
  Future<void> _recordAutoVersion(Chapter chapter, String body) async {
    if (body.trim().isEmpty) return;
    // 留历史版本是锦上添花：失败也不能让正文保存报错。
    try {
      final versions =
          await ref.read(chaptersRepositoryProvider).versionsOf(chapter.id);
      final latest = versions.isEmpty ? null : versions.first.createdAt;
      final now = DateTime.now();
      if (!shouldRecordAutoVersion(
          lastAt: latest ?? _lastAutoVersionAt, now: now)) {
        return;
      }
      await ref.read(chaptersRepositoryProvider).recordChapterVersion(
            chapterId: chapter.id,
            projectId: widget.projectId,
            body: body,
            source: 'auto',
          );
      _lastAutoVersionAt = now;
    } catch (_) {
      // 忽略
    }
  }

  /// 手动存快照：作者自己点的，不受节流限制。
  Future<void> _saveSnapshot() async {
    final chapter = _chapter;
    final controller = _body;
    if (chapter == null || controller == null) return;
    setState(() => _snapshotSaving = true);
    try {
      await ref.read(chaptersRepositoryProvider).recordChapterVersion(
            chapterId: chapter.id,
            projectId: widget.projectId,
            body: controller.text,
            source: 'manual',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已给这一章存了一份快照')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('存快照失败：$error')),
      );
    } finally {
      if (mounted) setState(() => _snapshotSaving = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _wordTimer?.cancel();
    _journalTimer?.cancel();
    // 退出前把没落盘的最后一次改动写掉：正文+提及+段落一个事务。
    // 异步来不及等，所以同时写磁盘日志兜底（下次打开会提示恢复）。
    final chapter = _chapter;
    final controller = _body;
    if (chapter != null &&
        controller != null &&
        controller.text != chapter.body) {
      unawaited(
        ref
            .read(chaptersRepositoryProvider)
            .saveChapterContent(
              chapterId: chapter.id,
              projectId: widget.projectId,
              body: controller.text,
              mentions: controller.spans,
            )
            .catchError((Object _) {}),
      );
      // 数据库这次写是异步的、来不及等，磁盘日志留一份兜底
      final journal = _journal;
      if (journal != null) {
        unawaited(journal.write(
          chapterId: chapter.id,
          projectId: widget.projectId,
          body: controller.text,
        ));
      }
    }
    _body?.dispose();
    _title.dispose();
    _focusNode.dispose();
    _bodyScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _body;
    if (controller == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    }

    final dark = Theme.of(context).brightness == Brightness.dark;
    // 宽屏把结构面板钉在右边；窄屏/手机走底部弹层
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final entities =
        ref.watch(entitiesProvider(widget.projectId)).value ?? const <Entity>[];
    ref.listen<AsyncValue<List<Entity>>>(entitiesProvider(widget.projectId),
        (previous, next) {
      final list = next.value;
      if (list == null) return;
      controller
          .update(entityById: {for (final e in list) e.id: e}, dark: dark);
    });

    final mentioned = controller.spans.map((s) => s.entityId).toSet().toList();
    final mentionedEntities =
        entities.where((e) => mentioned.contains(e.id)).toList();
    final peek = entities.where((e) => '${e.id}' == _peekEntityId).toList();

    return Scaffold(
      appBar: AppBar(
        title: _TitleField(
          controller: _title,
          onChanged: (value) {
            if (_chapter != null) {
              ref
                  .read(chaptersRepositoryProvider)
                  .updateChapterMeta(_chapter!.id, title: value);
            }
          },
        ),
        actions: [
          if (_saveError != null)
            IconButton(
              tooltip: '上次保存失败，点此重试',
              onPressed: () => unawaited(_persist()),
              icon: const Icon(Icons.error_outline, size: 20, color: Mo.gold),
            ),
          if (_saving)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Text('保存中', style: context.texts.labelSmall),
              ),
            ),
          IconButton(
            tooltip: '存快照',
            onPressed: _snapshotSaving ? null : _saveSnapshot,
            icon: _snapshotSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.bookmark_add_outlined, size: 20),
          ),
          IconButton(
            tooltip: _focusMode ? '退出专注' : '专注模式',
            onPressed: _toggleFocus,
            icon: Icon(_focusMode ? Icons.fullscreen_exit : Icons.fullscreen,
                size: 20),
          ),
          IconButton(
            tooltip: '结构侧栏',
            onPressed: _toggleStructure,
            icon: Icon(
              _showStructure ? Icons.view_sidebar : Icons.view_sidebar_outlined,
              size: 20,
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: _onMenu,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'outline', child: Text('本章章纲')),
              const PopupMenuItem(value: 'snapshot', child: Text('看本章的图谱')),
              const PopupMenuItem(value: 'reader', child: Text('读者视角预览')),
              const PopupMenuItem(value: 'status', child: Text('设置状态')),
              const PopupMenuItem(value: 'rename', child: Text('重命名章节')),
              const PopupMenuItem(value: 'ai', child: Text('AI 审校本章')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'clean', child: Text('排版清理')),
              PopupMenuItem(
                value: 'typewriter',
                child: Text(_typewriter ? '打字机模式：开' : '打字机模式：关'),
              ),
              PopupMenuItem(
                value: 'autopair',
                child: Text(_autoPair ? '智能标点：开' : '智能标点：关'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'prev',
                enabled: _prevChapter != null,
                child: const Text('上一章'),
              ),
              PopupMenuItem(
                value: 'next',
                enabled: _nextChapter != null,
                child: const Text('下一章'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'delete', child: Text('删除章节')),
            ],
          ),
        ],
      ),
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): () =>
              _jumpParagraph(-1),
          const SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): () =>
              _jumpParagraph(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () =>
              _goToChapter(_prevChapter),
          const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): () =>
              _goToChapter(_nextChapter),
        },
        child: Focus(
          autofocus: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    if (_recoveredDraft != null)
                      _recoveredBanner(_recoveredDraft!),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          _focusMode ? 24 : 18,
                          _focusMode ? 18 : 6,
                          _focusMode ? 24 : 18,
                          0,
                        ),
                        child: LayoutBuilder(builder: (context, constraints) {
                          _bodyWidth = constraints.maxWidth;
                          return TextField(
                            controller: controller,
                            focusNode: _focusNode,
                            scrollController: _bodyScroll,
                            inputFormatters: [
                              AutoPairFormatter(enabled: _autoPair),
                            ],
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            style: _bodyStyle(),
                            decoration: InputDecoration(
                              hintText: '从这里开始写……',
                              hintStyle:
                                  TextStyle(color: context.muted, fontSize: 17),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onTap: () {
                              final offset = controller.selection.baseOffset;
                              if (offset < 0) return;
                              final entity = controller.entityAt(offset);
                              setState(
                                  () => _peekEntityId = entity?.id.toString());
                            },
                          );
                        }),
                      ),
                    ),
                    if (peek.isNotEmpty && !_focusMode)
                      _PeekBar(
                        entity: peek.first,
                        onOpen: () => showEntityPeek(
                          context,
                          projectId: widget.projectId,
                          entityId: peek.first.id,
                        ),
                        onClose: () => setState(() => _peekEntityId = null),
                      ),
                    if (!_focusMode)
                      _MentionBar(
                        entities: mentionedEntities,
                        counts: _countsByEntity(controller.spans),
                        wordCount: _wordCount,
                        sessionDelta: _sessionStartWords == null
                            ? 0
                            : _wordCount - _sessionStartWords!,
                        sessionStartedAt: _sessionStartAt,
                        onTap: (entity) => showEntityPeek(
                          context,
                          projectId: widget.projectId,
                          entityId: entity.id,
                        ),
                      ),
                  ],
                ),
              ),
              if (_showStructure && wide) ...[
                const VerticalDivider(width: 1),
                SizedBox(width: 320, child: _structurePanel()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Map<int, int> _countsByEntity(List<MentionSpan> spans) {
    final counts = <int, int>{};
    for (final span in spans) {
      counts[span.entityId] = (counts[span.entityId] ?? 0) + 1;
    }
    return counts;
  }

  /// 宽屏钉在右边；窄屏弹底部抽屉，别把正文挤成一条。
  void _toggleStructure() {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    if (!wide) {
      _openStructureSheet();
      return;
    }
    setState(() => _showStructure = !_showStructure);
  }

  void _openStructureSheet() {
    if (_chapter == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.72,
        child: _structurePanel(),
      ),
    );
  }

  Widget _structurePanel() {
    final chapter = _chapter;
    final controller = _body;
    if (chapter == null || controller == null) return const SizedBox.shrink();
    final counts = _countsByEntity(controller.spans);
    final entities =
        ref.read(entitiesProvider(widget.projectId)).value ?? const <Entity>[];
    return EditorStructurePanel(
      projectId: widget.projectId,
      chapter: chapter,
      entities: entities.where((e) => counts.containsKey(e.id)).toList(),
      counts: counts,
      onOpenEntity: (entity) => showEntityPeek(
        context,
        projectId: widget.projectId,
        entityId: entity.id,
      ),
    );
  }

  Future<void> _onMenu(String value) async {
    final chapter = _chapter;
    if (chapter == null) return;

    switch (value) {
      case 'outline':
        final outline =
            await ref.read(outlineRepositoryProvider).outlineOf(chapter.id);
        final card = ChapterOutlineCard(
          chapterId: chapter.id,
          index: chapter.index,
          title: chapter.title,
          status: chapter.status,
          wordCount: chapter.wordCount,
          goal: outline?.goal ?? '',
          conflict: outline?.conflict ?? '',
          hook: outline?.hook ?? '',
          payoff: outline?.payoff ?? '',
          pov: outline?.pov ?? '',
          wordBudget: outline?.wordBudget ?? 0,
          summary: outline?.summary ?? '',
          note: outline?.note ?? '',
          source: outline?.source ?? 'manual',
          hasOutline: outline != null,
        );
        if (!mounted) return;
        final changed = await showOutlineEditorSheet(
          context,
          projectId: widget.projectId,
          card: card,
        );
        if (changed == true) {
          setState(() {});
        }
        break;
      case 'snapshot':
        context.push('/p/${widget.projectId}/snapshot?c=${chapter.index}');
        break;
      case 'reader':
        context.push('/p/${widget.projectId}/chapter/${chapter.id}/read');
        break;
      case 'status':
        final picked = await showModalBottomSheet<ChapterStatus>(
          context: context,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final status in ChapterStatus.values)
                  ListTile(
                    title: Text(status.label),
                    trailing: ChapterStatus.parse(chapter.status) == status
                        ? const Icon(Icons.check, size: 18)
                        : null,
                    onTap: () => Navigator.of(context).pop(status),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) {
          await ref
              .read(chaptersRepositoryProvider)
              .updateChapterMeta(chapter.id, status: picked.key);
          if (mounted)
            setState(() => _chapter = _chapter?.copyWith(status: picked.key));
        }
        break;
      case 'rename':
        final controller = TextEditingController(text: chapter.title);
        final result = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('章节标题'),
            content: TextField(controller: controller, autofocus: true),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消')),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text('保存'),
              ),
            ],
          ),
        );
        // 对话框已关闭，局部输入控制器不再使用，显式释放。
        controller.dispose();
        if (result != null && result.isNotEmpty) {
          await ref
              .read(chaptersRepositoryProvider)
              .updateChapterMeta(chapter.id, title: result);
          if (mounted) setState(() => _title.text = result);
        }
        break;
      case 'ai':
        await _runAiReview(chapter);
        break;
      case 'clean':
        await _cleanLayout();
        break;
      case 'typewriter':
        setState(() => _typewriter = !_typewriter);
        if (_typewriter) _scheduleTypewriterScroll();
        break;
      case 'autopair':
        setState(() => _autoPair = !_autoPair);
        break;
      case 'prev':
        _goToChapter(_prevChapter);
        break;
      case 'next':
        _goToChapter(_nextChapter);
        break;
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('删除这一章？'),
            content: const Text('正文和这一章的实体提及都会一起删掉。'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('取消')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error),
                child: const Text('删除'),
              ),
            ],
          ),
        );
        if (ok == true) {
          await ref.read(chaptersRepositoryProvider).deleteChapter(chapter.id);
          if (mounted) context.pop();
        }
        break;
    }
  }

  Future<void> _runAiReview(Chapter chapter) async {
    final aiState = ref.read(aiConfigProvider).value;
    if (aiState == null || !aiState.enabled || !aiState.config.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 助手还没开启，去设置里填 API Key 和模型')),
      );
      return;
    }
    final text = _body?.text ?? chapter.body;
    if (text.trim().length < 40) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('这一章还太短，先写点东西')),
      );
      return;
    }

    final entities =
        ref.read(entitiesProvider(widget.projectId)).value ?? const <Entity>[];
    final bible = entities
        .map((e) => '${e.name}（${EntityKind.parse(e.kind).label}）：${e.summary}')
        .where((line) => line.trim().isNotEmpty)
        .join('\n');

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _BusyDialog(text: '正在比对设定档…'),
    );

    try {
      final client = LlmClient(aiState.config);
      final issues = await client.review(bible: bible, chapterText: text);
      if (!mounted) return;

      // 审校结论落库：按章覆盖上一轮的 open 条目，指纹相同的不重复堆积
      final findings =
          aiFindingsFromIssues(issues, chapterKey: '${chapter.id}');
      await ref.read(reviewRepositoryProvider).replaceChapterReviewIssues(
            projectId: widget.projectId,
            chapterId: chapter.id,
            findings: findings,
          );
      if (!mounted) return;

      Navigator.of(context).pop();
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) =>
            _IssueSheet(issues: issues, savedCount: findings.length),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('已保存 ${findings.length} 条审校结论，到「校对 → AI 审校」里逐条处理')),
      );
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('审校失败：$error')),
      );
    }
  }
}

class _TitleField extends StatelessWidget {
  const _TitleField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(
        fontFamily: Serif.family,
        fontFamilyFallback: Serif.fallback,
        fontSize: 16.5,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        hintText: '章节标题',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.zero,
        hintStyle: TextStyle(fontSize: 16, color: context.muted),
      ),
    );
  }
}

class _PeekBar extends StatelessWidget {
  const _PeekBar(
      {required this.entity, required this.onOpen, required this.onClose});

  final Entity entity;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final kind = EntityKind.parse(entity.kind);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: kind.tint(Theme.of(context).brightness),
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(
            color: kind
                .color(Theme.of(context).brightness)
                .withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          KindAvatar(kind: kind, name: entity.name, size: 26),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              entity.summary.isEmpty
                  ? entity.name
                  : '${entity.name} · ${entity.summary}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall?.copyWith(color: context.soft),
            ),
          ),
          TextButton(onPressed: onOpen, child: const Text('档案')),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 16),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _MentionBar extends StatelessWidget {
  const _MentionBar({
    required this.entities,
    required this.counts,
    required this.wordCount,
    required this.onTap,
    this.sessionDelta = 0,
    this.sessionStartedAt,
  });

  final List<Entity> entities;
  final Map<int, int> counts;
  final int wordCount;
  final ValueChanged<Entity> onTap;

  /// 本次打开这一章后新增的字数（可以为负：删改也算）。
  final int sessionDelta;
  final DateTime? sessionStartedAt;

  String? get _sessionLabel {
    if (sessionDelta == 0) return null;
    final sign = sessionDelta > 0 ? '+' : '';
    final started = sessionStartedAt;
    if (started == null) return '本次 $sign$sessionDelta 字';
    final minutes = DateTime.now().difference(started).inMinutes;
    if (minutes < 1) return '本次 $sign$sessionDelta 字';
    final speed = (sessionDelta / minutes).round();
    return '本次 $sign$sessionDelta 字 · 约 $speed 字/分';
  }

  @override
  Widget build(BuildContext context) {
    final session = _sessionLabel;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(top: BorderSide(color: context.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: entities.isEmpty
                  ? Text('本章还没有出现任何已建档的实体', style: context.texts.labelSmall)
                  : SizedBox(
                      height: 30,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: entities.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final entity = entities[index];
                          final kind = EntityKind.parse(entity.kind);
                          final color =
                              kind.color(Theme.of(context).brightness);
                          return GestureDetector(
                            onTap: () => onTap(entity),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 9),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                    color: color.withValues(alpha: 0.28)),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    entity.name,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: color,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${counts[entity.id] ?? 0}',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: color.withValues(alpha: 0.7)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            if (session != null) ...[
              Text(
                session,
                style: context.texts.labelSmall?.copyWith(
                  color: Mo.jade,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text('$wordCount 字', style: context.texts.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _BusyDialog extends StatelessWidget {
  const _BusyDialog({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Row(
        children: [
          const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 16),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _IssueSheet extends StatelessWidget {
  const _IssueSheet({required this.issues, this.savedCount = 0});

  final List<AiIssue> issues;

  /// 已经写进校对页的条数。
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Text('AI 审校', style: context.texts.headlineSmall),
              const SizedBox(width: 10),
              TagPill(
                  label: '${issues.length} 条',
                  color: Theme.of(context).colorScheme.primary),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            savedCount > 0
                ? '已保存到校对页，可以逐条勾掉。AI 会犯错，改不改由你。'
                : 'AI 会犯错，这只是一份提示，改不改由你。',
            style: context.texts.bodySmall,
          ),
          const SizedBox(height: 16),
          if (issues.isEmpty)
            Text('这一章和设定档没有明显冲突。', style: context.texts.bodyLarge)
          else
            for (final issue in issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.sunken,
                    borderRadius: BorderRadius.circular(Radii.sm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(issue.title, style: context.texts.titleMedium),
                      if (issue.detail.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(issue.detail,
                            style:
                                context.texts.bodySmall?.copyWith(height: 1.6)),
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
