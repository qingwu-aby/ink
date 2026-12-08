import '../../data/db/app_database.dart';
import '../../domain/lore/lore_import.dart';
import '../../domain/lore/lore_parser.dart';
import '../../domain/outline/book_outline_import.dart' as book_outline_import;
import '../../domain/outline/book_outline_parser.dart';
import '../../domain/outline/outline_import.dart' as chapter_outline_import;
import '../../domain/outline/outline_parser.dart';

/// 各聚合仓储的公共基类：持有 AppDatabase，并暴露事务入口。
abstract class _RepositoryBase {
  _RepositoryBase(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);
}

/// 导入编排：章纲/书级总纲导入与涉及多聚合的事务写。
class ImportRepository extends _RepositoryBase {
  ImportRepository(super.db);

  Future<bool> readPlaceholderChapters() =>
      book_outline_import.readPlaceholderChaptersSetting(db);

  Future<void> writePlaceholderChapters(bool enabled) =>
      book_outline_import.writePlaceholderChaptersSetting(db, enabled);

  Future<chapter_outline_import.OutlineImportPlan> planChapterImport({
    required int projectId,
    required OutlineParseResult parsed,
  }) async {
    final chapters = await db.chaptersOf(projectId);
    return chapter_outline_import.planOutlineImport(
      chapters: chapters,
      parsed: parsed,
    );
  }

  Future<chapter_outline_import.OutlineImportOutcome> applyChapterImport({
    required int projectId,
    required chapter_outline_import.OutlineImportPlan plan,
    chapter_outline_import.OutlineFillMode mode =
        chapter_outline_import.OutlineFillMode.skipExisting,
    bool createMissingChapters = true,
  }) =>
      chapter_outline_import.applyOutlineImport(
        db,
        projectId: projectId,
        plan: plan,
        mode: mode,
        createMissingChapters: createMissingChapters,
      );

  Future<book_outline_import.BookOutlineImportPlan> planBookImport({
    required int projectId,
    required BookOutlineParseResult result,
    bool importEntities = true,
  }) =>
      book_outline_import.planBookOutlineImport(
        db,
        projectId: projectId,
        result: result,
        importEntities: importEntities,
      );

  Future<book_outline_import.BookOutlineImportOutcome> applyBookImport({
    required int projectId,
    required book_outline_import.BookOutlineImportPlan plan,
    chapter_outline_import.OutlineFillMode mode =
        chapter_outline_import.OutlineFillMode.skipExisting,
    bool importEntities = true,
    bool createPlaceholderChapters = false,
  }) =>
      book_outline_import.applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: plan,
        mode: mode,
        importEntities: importEntities,
        createPlaceholderChapters: createPlaceholderChapters,
      );

  // ---- 设置 / 维护 / 同步编排（设置页只依赖仓储）----

  Future<LoreImportOutcome> importLoreDocument({
    required int projectId,
    required List<LoreEntry> entries,
    required List<LoreEntryRelation> relations,
    required String worldview,
  }) =>
      importLore(
        db: db,
        projectId: projectId,
        entries: entries,
        relations: relations,
        worldview: worldview,
      );
  }
