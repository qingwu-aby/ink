import '../../data/db/app_database.dart';
import 'outline_parser.dart';

/// 导入时对已有章纲的写法。
enum OutlineFillMode {
  /// 只填空着的项，已有内容保留（默认，最安全）。
  skipExisting,

  /// 用文档里的内容覆盖同名项。
  overwrite,
}

/// 一条待导入的章纲：要么挂到已有章节，要么新建一章。
class OutlineImportRow {
  const OutlineImportRow({required this.draft, this.chapter});

  final OutlineChapterDraft draft;
  final Chapter? chapter;

  bool get matchesExisting => chapter != null;

  /// 已经有章节就沿用原章名（不改用户的标题）。
  String get title =>
      chapter != null && chapter!.title.trim().isNotEmpty
          ? chapter!.title.trim()
          : draft.displayTitle;

  String get summary => draft.summary.isNotEmpty ? draft.summary : draft.note;

  bool get hasDetails => draft.hasContent;
}

/// 解析结果和项目现有章节对齐后的「导入预览」。
class OutlineImportPlan {
  const OutlineImportPlan({
    required this.rows,
    this.warnings = const [],
    this.preamble = '',
  });

  final List<OutlineImportRow> rows;
  final List<String> warnings;

  /// 文档开头、第一个章标题之前的自由文字（多半是全书梗概）。
  final String preamble;

  int get matched => rows.where((r) => r.matchesExisting).length;

  int get newChapters => rows.where((r) => !r.matchesExisting).length;

  int get withDetails => rows.where((r) => r.hasDetails).length;

  bool get isEmpty => rows.isEmpty;
}

/// 真正写库之后的结果。
class OutlineImportOutcome {
  const OutlineImportOutcome({
    required this.createdChapters,
    required this.updatedChapters,
    required this.writtenOutlines,
    required this.skipped,
    required this.chapterIds,
    this.warnings = const [],
  });

  final int createdChapters;
  final int updatedChapters;
  final int writtenOutlines;
  final int skipped;
  final List<int> chapterIds;
  final List<String> warnings;

  bool get isEmpty => createdChapters == 0 && writtenOutlines == 0;
}

/// 把解析结果对到现有章节上：先按章号、再按章名。
OutlineImportPlan planOutlineImport({
  required List<Chapter> chapters,
  required OutlineParseResult parsed,
}) {
  final byIndex = <int, Chapter>{};
  final byTitle = <String, Chapter>{};
  for (final chapter in chapters) {
    // 章节序号是 1 起的（见 AppDatabase.nextChapterIndex），大纲里的「第 N 章」直接对
    byIndex[chapter.index] = chapter;
    final title = chapter.title.trim();
    if (title.isNotEmpty) byTitle.putIfAbsent(title, () => chapter);
  }

  final rows = <OutlineImportRow>[];
  for (final draft in parsed.chapters) {
    Chapter? match;
    final number = draft.number;
    if (number != null) match = byIndex[number];
    if (match == null) {
      final title = draft.title.trim();
      if (title.isNotEmpty) match = byTitle[title];
    }
    rows.add(OutlineImportRow(draft: draft, chapter: match));
  }

  return OutlineImportPlan(
    rows: rows,
    warnings: parsed.warnings,
    preamble: parsed.preamble,
  );
}

/// 按预览写库。`createMissingChapters` 关掉时，没有对应章节的条目会被跳过。
Future<OutlineImportOutcome> applyOutlineImport(
  AppDatabase db, {
  required int projectId,
  required OutlineImportPlan plan,
  OutlineFillMode mode = OutlineFillMode.skipExisting,
  bool createMissingChapters = true,
}) async {
  var created = 0;
  var updated = 0;
  var written = 0;
  var skipped = 0;
  final chapterIds = <int>[];
  final warnings = <String>[...plan.warnings];

  for (final row in plan.rows) {
    var chapterId = row.chapter?.id;
    if (chapterId == null) {
      if (!createMissingChapters) {
        skipped++;
        continue;
      }
      chapterId = await db.createChapter(
        projectId: projectId,
        title: row.draft.displayTitle,
      );
      created++;
    }

    final existing = await db.outlineOf(chapterId);
    String pick(String incoming, String current) {
      if (incoming.trim().isEmpty) return current;
      if (mode == OutlineFillMode.skipExisting && current.trim().isNotEmpty) {
        return current;
      }
      return incoming.trim();
    }

    final goal = pick(row.draft.goal, existing?.goal ?? '');
    final conflict = pick(row.draft.conflict, existing?.conflict ?? '');
    final hook = pick(row.draft.hook, existing?.hook ?? '');
    final payoff = pick(row.draft.payoff, existing?.payoff ?? '');
    final pov = pick(row.draft.pov, existing?.pov ?? '');
    final summary = pick(row.summary, existing?.summary ?? '');
    final note = pick(row.draft.note, existing?.note ?? '');
    final budget = row.draft.wordBudget > 0
        ? row.draft.wordBudget
        : (existing?.wordBudget ?? 0);

    final empty = goal.isEmpty &&
        conflict.isEmpty &&
        hook.isEmpty &&
        payoff.isEmpty &&
        pov.isEmpty &&
        summary.isEmpty &&
        note.isEmpty &&
        budget == 0;
    if (empty) {
      skipped++;
      chapterIds.add(chapterId);
      continue;
    }

    await db.saveOutline(
      projectId: projectId,
      chapterId: chapterId,
      goal: goal,
      conflict: conflict,
      hook: hook,
      payoff: payoff,
      pov: pov,
      summary: summary,
      note: note,
      wordBudget: budget,
      source: 'import',
    );
    written++;
    if (existing != null) updated++;
    chapterIds.add(chapterId);
  }

  if (created > 0) {
    warnings.add('新建了 $created 章（正文为空，可以直接去写）');
  }
  return OutlineImportOutcome(
    createdChapters: created,
    updatedChapters: updated,
    writtenOutlines: written,
    skipped: skipped,
    chapterIds: chapterIds,
    warnings: warnings,
  );
}
