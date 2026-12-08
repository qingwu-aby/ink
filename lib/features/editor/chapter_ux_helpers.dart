import 'dart:convert';

import '../../data/db/app_database.dart';

/// 章节体验 / 伏笔面板共用的纯逻辑。
///
/// 这里只放不依赖 BuildContext 的函数，方便 `test/chapter_ux_helpers_test.dart`
/// 直接测：标签文本 ↔ JSON 数组、拖拽重排的目标位置、伏笔逾期判断、版本排序。

// ───────────────────────────── 标签 ─────────────────────────────

/// 把「标签输入框里的文本」解析成去重后的标签列表。
///
/// 两种写法都认：直接粘贴 JSON 数组（`["主角","反派"]`，也就是库里的存储格式），
/// 或者逗号 / 顿号 / 分号 / 换行分隔的普通文本（`主角，反派`）。
List<String> parseTagText(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const [];
  if (text.startsWith('[')) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        return _dedupe(decoded.map((item) => '$item'));
      }
    } on FormatException {
      // 不是合法 JSON，落回分隔符解析
    }
  }
  return _dedupe(text.split(RegExp(r'[,，、;；\n\r]+')));
}

/// 标签列表 → 库里的 JSON 数组字符串（`Entity.tags` / `Entity.aliases` 的格式）。
String encodeTagText(Iterable<String> tags) => jsonEncode(_dedupe(tags));

/// 库里的 JSON 数组字符串 → 输入框里显示的一行文本。
String tagsToEditorText(String json) => parseTagText(json).join('，');

/// 标签的规范化：去空白、丢空串、保序去重（中文标签大小写不敏感没有意义，原样比较）。
List<String> _dedupe(Iterable<String> values) {
  final seen = <String>{};
  final result = <String>[];
  for (final value in values) {
    final tag = value.trim();
    if (tag.isEmpty) continue;
    if (seen.add(tag)) result.add(tag);
  }
  return result;
}

// ───────────────────────────── 章节重排 ─────────────────────────────

/// ReorderableListView 的回调语义：往后拖时 [newIndex] 是按「插入前」算的，
/// 先减一才是最终落点；往前拖不用减。
int reorderTargetIndex(int oldIndex, int newIndex) =>
    newIndex > oldIndex ? newIndex - 1 : newIndex;

/// 按拖拽回调给出的 (oldIndex, newIndex) 生成新顺序，越界时原样返回。
List<T> applyReorder<T>(List<T> items, int oldIndex, int newIndex) {
  if (oldIndex < 0 || oldIndex >= items.length) return List<T>.of(items);
  final target =
      reorderTargetIndex(oldIndex, newIndex).clamp(0, items.length - 1);
  final next = List<T>.of(items);
  final moved = next.removeAt(oldIndex);
  next.insert(target, moved);
  return next;
}

/// 章节 id 列表重排（拖拽结束时交给 `reorderChapters` 的就是它）。
List<int> reorderChapterIds(List<int> ids, int oldIndex, int newIndex) =>
    applyReorder(ids, oldIndex, newIndex);

/// 按章节号升序排（章节列表 / 下拉框统一用这个顺序）。
List<Chapter> sortChaptersByIndex(Iterable<Chapter> chapters) {
  final sorted = List<Chapter>.of(chapters);
  sorted.sort((a, b) =>
      a.index != b.index ? a.index.compareTo(b.index) : a.id.compareTo(b.id));
  return sorted;
}

/// 库里的章节号 → 现存章节号；那一章被删了就返回 0（展示成「第 ? 章」）。
int chapterIndexFor(int stored, Iterable<int> existingIndexes) =>
    existingIndexes.contains(stored) ? stored : 0;

// ───────────────────────────── 伏笔逾期 ─────────────────────────────

/// 未回收的伏笔离最新章差了几章；没逾期返回 null。
///
/// 「逾期」= 还没回收，而且埋下之后已经走过 [threshold] 章（默认 3 章）。
/// 全书还没有章节（[latestChapter] ≤ 0）时不算逾期。
int? foreshadowOverdueChapters({
  required int plantedChapter,
  required int? resolvedChapter,
  required int latestChapter,
  int threshold = 3,
}) {
  if (resolvedChapter != null) return null;
  if (latestChapter <= 0) return null;
  final gap = latestChapter - plantedChapter;
  return gap >= threshold ? gap : null;
}

bool isForeshadowOverdue({
  required int plantedChapter,
  required int? resolvedChapter,
  required int latestChapter,
  int threshold = 3,
}) =>
    foreshadowOverdueChapters(
      plantedChapter: plantedChapter,
      resolvedChapter: resolvedChapter,
      latestChapter: latestChapter,
      threshold: threshold,
    ) !=
    null;

/// 章节号 → 列表里展示的「第 N 章」；0/负数说明那一章已经不在了。
String chapterLabel(int chapter) => chapter > 0 ? '第 $chapter 章' : '第 ? 章';

/// 伏笔列表的顶部筛选项。
enum ForeshadowFilter {
  all('全部'),
  open('未回收'),
  resolved('已回收'),
  abandoned('废弃');

  const ForeshadowFilter(this.label);

  final String label;
}

/// 一条伏笔是否算「已回收」：写了回收章，或者状态被标成 resolved。
bool isForeshadowResolved(Foreshadow foreshadow) =>
    foreshadow.resolvedChapter != null || foreshadow.status == 'resolved';

/// 筛选：废弃优先于回收，避免同时挂两个状态的脏数据落在两个 tab 里。
bool foreshadowMatchesFilter(Foreshadow foreshadow, ForeshadowFilter filter) {
  final abandoned = foreshadow.status == 'abandoned';
  return switch (filter) {
    ForeshadowFilter.all => true,
    ForeshadowFilter.abandoned => abandoned,
    ForeshadowFilter.resolved => !abandoned && isForeshadowResolved(foreshadow),
    ForeshadowFilter.open => !abandoned && !isForeshadowResolved(foreshadow),
  };
}

/// 搜索：钩子或备注里包含关键词（空关键词视为全匹配，大小写不敏感）。
bool foreshadowMatchesQuery(Foreshadow foreshadow, String query) {
  final keyword = query.trim().toLowerCase();
  if (keyword.isEmpty) return true;
  return foreshadow.hook.toLowerCase().contains(keyword) ||
      foreshadow.note.toLowerCase().contains(keyword);
}

// ───────────────────────────── 历史版本 ─────────────────────────────

/// 版本列表统一按「新的在前」排序；同一秒内按 id 兜底，保证顺序稳定。
List<ChapterVersion> sortVersionsNewestFirst(
    Iterable<ChapterVersion> versions) {
  final sorted = List<ChapterVersion>.of(versions);
  sorted.sort((a, b) {
    final byTime = b.createdAt.compareTo(a.createdAt);
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  });
  return sorted;
}

/// 版本来源的中文标签：manual = 手动，auto = 自动。
String versionSourceLabel(String source) => switch (source) {
      'auto' => '自动',
      'manual' => '手动',
      _ => source.trim().isEmpty ? '手动' : source,
    };

/// 版本在这条时间线上漂了多久：只用于列表副标题，不做精确到秒的展示。
String versionStamp(DateTime createdAt, {DateTime? now}) {
  final local = createdAt.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final clock = '${two(local.hour)}:${two(local.minute)}';
  if (local.year == today.year &&
      local.month == today.month &&
      local.day == today.day) {
    return '今天 $clock';
  }
  if (local.year == today.year) {
    return '${two(local.month)}-${two(local.day)} $clock';
  }
  return '${local.year}-${two(local.month)}-${two(local.day)} $clock';
}
