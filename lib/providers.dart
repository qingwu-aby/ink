import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../data/db/app_database.dart';
import '../domain/backup/backup_service.dart';
import '../domain/lint/lint_engine.dart';
import '../domain/style/style_checker.dart';
import 'app/settings/ai_settings_store.dart';
import '../domain/llm/llm_client.dart';
import '../domain/suggest/suggestion_engine.dart';
import 'app/settings/sync_settings.dart';
import '../domain/text/draft_journal.dart';
import '../domain/text/entity_matcher.dart';

import 'app/repositories.dart';

/// 由 main() 覆盖为真实实例，避免重复打开数据库。
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  return ProjectsRepository(ref.watch(databaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

final volumesRepositoryProvider = Provider<VolumesRepository>((ref) {
  return VolumesRepository(ref.watch(databaseProvider));
});

final chaptersRepositoryProvider = Provider<ChaptersRepository>((ref) {
  return ChaptersRepository(ref.watch(databaseProvider));
});

final outlineRepositoryProvider = Provider<OutlineRepository>((ref) {
  return OutlineRepository(ref.watch(databaseProvider));
});

final entitiesRepositoryProvider = Provider<EntitiesRepository>((ref) {
  return EntitiesRepository(ref.watch(databaseProvider));
});

final plotRepositoryProvider = Provider<PlotRepository>((ref) {
  return PlotRepository(ref.watch(databaseProvider));
});

final foreshadowRepositoryProvider = Provider<ForeshadowRepository>((ref) {
  return ForeshadowRepository(ref.watch(databaseProvider));
});

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.watch(databaseProvider));
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ref.watch(databaseProvider));
});

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.watch(databaseProvider));
});

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  return ImportRepository(ref.watch(databaseProvider));
});

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MaintenanceRepository(ref.watch(databaseProvider));
});

final projectsProvider = StreamProvider<List<Project>>((ref) {
  return ref.watch(databaseProvider).watchProjects();
});

final trashProvider = StreamProvider<List<Project>>((ref) {
  return ref.watch(databaseProvider).watchTrash();
});

final projectProvider = StreamProvider.family<Project?, int>((ref, id) {
  return ref.watch(databaseProvider).watchProjects().map((list) {
    for (final project in list) {
      if (project.id == id) return project;
    }
    return null;
  });
});

final chaptersProvider = StreamProvider.family<List<Chapter>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchChapters(pid);
});

final chapterProvider = StreamProvider.family<Chapter, int>((ref, cid) {
  return ref.watch(databaseProvider).watchChapter(cid);
});

final entitiesProvider = StreamProvider.family<List<Entity>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchEntities(pid);
});

final entityProvider = StreamProvider.family<Entity, int>((ref, eid) {
  return ref.watch(databaseProvider).watchEntity(eid);
});

final relationsProvider =
    StreamProvider.family<List<Relation>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchRelations(pid);
});

final foreshadowsProvider =
    StreamProvider.family<List<Foreshadow>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchForeshadows(pid);
});

final mentionsProvider = StreamProvider.family<List<Mention>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchAllMentions(pid);
});

final mentionCountsProvider =
    FutureProvider.family<Map<int, int>, int>((ref, pid) async {
  ref.watch(mentionsProvider(pid));
  return ref.watch(databaseProvider).mentionCounts(pid);
});

final statsProvider =
    FutureProvider.family<ProjectStats, int>((ref, pid) async {
  // 依赖三张表，任何一张变化都要重算
  ref.watch(chaptersProvider(pid));
  ref.watch(entitiesProvider(pid));
  ref.watch(relationsProvider(pid));
  ref.watch(foreshadowsProvider(pid));
  return ref.watch(databaseProvider).statsOf(pid);
});

final suggestionsProvider =
    FutureProvider.family<List<Suggestion>, int>((ref, pid) async {
  final chapters = await ref.watch(chaptersProvider(pid).future);
  final entities = await ref.watch(entitiesProvider(pid).future);
  final relations = await ref.watch(relationsProvider(pid).future);
  final mentions = await ref.watch(mentionsProvider(pid).future);
  return SuggestionEngine.analyse(
    entities: entities,
    relations: relations,
    chapters: chapters,
    mentions: mentions,
  );
});

/// 每本书一个匹配器，实体表变了才重建。
final matcherProvider = Provider.family<EntityMatcher, int>((ref, pid) {
  final entities = ref.watch(entitiesProvider(pid)).value ?? const <Entity>[];
  return EntityMatcher(entities);
});

// ───────────────────────────── 新增：场景 / 历史 / 事件 / 情节线 / 事实 ─────────────────────────────

final scenesProvider = StreamProvider.family<List<Scene>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchScenes(pid);
});

final sceneCountsProvider =
    FutureProvider.family<Map<int, int>, int>((ref, pid) async {
  ref.watch(scenesProvider(pid));
  return ref.watch(databaseProvider).sceneCounts(pid);
});

final chapterVersionsProvider =
    StreamProvider.family<List<ChapterVersion>, int>((ref, cid) {
  return ref.watch(databaseProvider).watchVersions(cid);
});

final eventsProvider = StreamProvider.family<List<StoryEvent>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchEvents(pid);
});

final plotlinesProvider =
    StreamProvider.family<List<Plotline>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchPlotlines(pid);
});

final beatsProvider =
    StreamProvider.family<List<PlotlineBeat>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchBeats(pid);
});

final factsProvider = StreamProvider.family<List<EntityFact>, int>((ref, eid) {
  return ref.watch(databaseProvider).watchFactsOfEntity(eid);
});

final dailyWordsProvider =
    StreamProvider.family<List<DailyWord>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchDailyWords(pid);
});

// ───────────────────────────── 章纲（目标 / 冲突 / 钩子 / 字数预算） ─────────────────────────────

final outlineCardsProvider =
    StreamProvider.family<List<ChapterOutlineCard>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchOutlineCards(pid);
});

final outlineProvider = StreamProvider.family<ChapterOutline?, int>((ref, cid) {
  return ref.watch(databaseProvider).watchOutline(cid);
});

// ───────────────────────────── 总纲 / 卷（三层结构的上面两层） ─────────────────────────────

/// 全书总纲：一本书一份，没写过时是 null。
final bookPlanProvider = StreamProvider.family<BookPlan?, int>((ref, pid) {
  return ref.watch(databaseProvider).watchBookPlan(pid);
});

/// 卷卡片：卷设定 + 底下章节的计数/字数/章序区间。
final volumeCardsProvider =
    StreamProvider.family<List<VolumeCard>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchVolumeCards(pid);
});

// ───────────────────────────── 新增：AI 审校 / 抽取候选 / 文风 / 检索 ─────────────────────────────

final reviewIssuesProvider =
    StreamProvider.family<List<ReviewIssue>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchReviewIssues(pid);
});

final openReviewIssueCountsProvider =
    FutureProvider.family<Map<int, int>, int>((ref, pid) async {
  ref.watch(reviewIssuesProvider(pid));
  return ref.watch(databaseProvider).openReviewIssueCounts(pid);
});

final pendingCandidatesProvider =
    StreamProvider.family<List<ExtractionCandidate>, int>((ref, pid) {
  return ref.watch(databaseProvider).watchPendingCandidates(pid);
});

final pendingCandidateCountProvider =
    FutureProvider.family<int, int>((ref, pid) async {
  ref.watch(pendingCandidatesProvider(pid));
  return ref.watch(databaseProvider).pendingCandidateCount(pid);
});

/// 全文文风体检：把每章正文拼起来数坏习惯。
final styleProvider = FutureProvider.family<StyleReport, int>((ref, pid) async {
  final chapters = await ref.watch(chaptersProvider(pid).future);
  return StyleChecker.check([
    for (final chapter in chapters) chapter.body,
  ]);
});

final ftsAvailableProvider = FutureProvider<bool>((ref) async {
  return ref.watch(databaseProvider).ftsAvailable;
});

/// 段落级检索（FTS5 可用时走 trigram 索引，否则退化成 LIKE）。
final paragraphSearchProvider =
    FutureProvider.family<List<ParagraphHit>, ParagraphQuery>(
        (ref, query) async {
  if (query.text.trim().isEmpty) return const [];
  return ref
      .watch(databaseProvider)
      .searchParagraphs(query.projectId, query.text);
});

/// 段落检索的查询参数（riverpod family 需要值相等，用 record 包一层）。
typedef ParagraphQuery = ({int projectId, String text});

final lintProvider = FutureProvider.family<LintReport, int>((ref, pid) async {
  final chapters = await ref.watch(chaptersProvider(pid).future);
  final entities = await ref.watch(entitiesProvider(pid).future);
  final relations = await ref.watch(relationsProvider(pid).future);
  final mentions = await ref.watch(mentionsProvider(pid).future);
  final foreshadows = await ref.watch(foreshadowsProvider(pid).future);
  final reviewIssues = await ref.watch(reviewIssuesProvider(pid).future);
  final events = await ref.watch(eventsProvider(pid).future);
  final facts = await ref.watch(factsProvider(pid).future);
  final outlines = await ref.watch(outlineCardsProvider(pid).future);
  await ref.watch(volumeCardsProvider(pid).future);
  final volumes = await ref.watch(databaseProvider).volumesOf(pid);
  final style = await ref.watch(styleProvider(pid).future);
  return LintEngine.analyse(
    chapters: chapters,
    entities: entities,
    relations: relations,
    mentions: mentions,
    foreshadows: foreshadows,
    reviewIssues: reviewIssues,
    events: events,
    facts: facts,
    outlines: outlines,
    volumes: volumes,
    style: style,
  );
});

// ───────────────────────────── 设置 ─────────────────────────────

/// 书架上的同步状态。用设置表的流驱动，同步完自动刷新。
class SyncStatus {
  const SyncStatus({
    required this.configured,
    required this.autoDaily,
    this.lastSyncAt,
    this.lastError,
    this.lastErrorAt,
    this.lastOutcome,
  });

  final bool configured;
  final bool autoDaily;
  final DateTime? lastSyncAt;
  final String? lastError;
  final DateTime? lastErrorAt;

  /// 上一次同步的结果，从库里读出来，页面刷新/重进都不会丢
  final SyncOutcome? lastOutcome;

  static const unknown = SyncStatus(configured: false, autoDaily: true);

  /// 只有「错误发生在上一次成功同步之后」才算数。
  ///
  /// 之前只看有没有错误文本，导致一次失败之后即使同步成功了，
  /// 书架和同步页也一直显示「上次同步失败」。
  bool get hasError {
    final message = lastError;
    if (message == null || message.isEmpty) return false;
    final synced = lastSyncAt;
    if (synced == null) return true;
    final failedAt = lastErrorAt;
    if (failedAt == null) return false; // 旧数据没有时间戳，按已过期处理
    return failedAt.isAfter(synced);
  }
}

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllSettings().map((rows) {
    final map = {for (final row in rows) row.key: row.value};
    final repo = map['sync.repository'] ?? '';
    return SyncStatus(
      configured: repo.trim().isNotEmpty,
      autoDaily: map['sync.autoDaily'] != '0',
      lastSyncAt: DateTime.tryParse(map['sync.lastAt'] ?? ''),
      lastError: map['sync.lastAutoError'],
      lastErrorAt: DateTime.tryParse(map['sync.lastAutoErrorAt'] ?? ''),
      lastOutcome: SyncOutcome.decode(map['sync.lastResult']),
    );
  });
});

final aiStoreProvider = Provider<AiSettingsStore>((ref) {
  return AiSettingsStore(ref.watch(databaseProvider));
});

class AiConfigState {
  const AiConfigState({required this.enabled, required this.config});
  final bool enabled;
  final LlmConfig config;

  AiConfigState copyWith({bool? enabled, LlmConfig? config}) => AiConfigState(
      enabled: enabled ?? this.enabled, config: config ?? this.config);
}

class AiConfigNotifier extends AsyncNotifier<AiConfigState> {
  @override
  Future<AiConfigState> build() async {
    final store = ref.watch(aiStoreProvider);
    return AiConfigState(
      enabled: await store.isEnabled(),
      config: await store.load(),
    );
  }

  Future<void> save(AiConfigState next) async {
    final store = ref.read(aiStoreProvider);
    await store.save(enabled: next.enabled, config: next.config);
    ref.invalidateSelf();
    await future;
  }

  /// 记住模型目录（哪个模型走哪种协议），之后手填 ID 也能认对协议。
  Future<void> saveCatalog(Map<String, Map<String, String>> catalog) async {
    await ref.read(aiStoreProvider).saveCatalog(catalog);
    ref.invalidateSelf();
    await future;
  }

  /// 把「模型 → 协议族/地址」补到一份临时配置上（测试连接时用）。
  Future<LlmConfig> resolve(LlmConfig config) =>
      ref.read(aiStoreProvider).resolve(config);
}

final aiConfigProvider = AsyncNotifierProvider<AiConfigNotifier, AiConfigState>(
    AiConfigNotifier.new);

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static const _key = 'ui.themeMode';

  @override
  Future<ThemeMode> build() async {
    final raw = await ref.watch(databaseProvider).getSetting(_key);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> set(ThemeMode mode) async {
    await ref.read(databaseProvider).setSetting(
        _key,
        switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        });
    // provider 可能在 await 期间被释放（页面已销毁），此时写 state 会抛
    // StateError；只在仍挂载时更新。
    if (ref.mounted) state = AsyncData(mode);
  }
}

final themeModeProvider =
    AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// 崩溃恢复用的写作日志（存在数据库同目录下的 `drafts/` 里）。
final draftJournalProvider = FutureProvider<DraftJournal>((ref) async {
  final support = await BackupService.defaultSupportDirectory();
  return DraftJournal(Directory(p.join(support.path, 'drafts')));
});
