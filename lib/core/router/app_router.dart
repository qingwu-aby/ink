import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai/candidates_screen.dart';
import '../../features/ai/review_screen.dart';
import '../../features/editor/chapter_versions_screen.dart';
import '../../features/editor/editor_screen.dart';
import '../../features/editor/reader_view_screen.dart';
import '../../features/entities/entity_editor_screen.dart';
import '../../features/foreshadow/foreshadow_screen.dart';
import '../../features/graph/entity_heatmap_screen.dart';
import '../../features/import/import_screen.dart';
import '../../features/import/lore_import_screen.dart';
import '../../features/import/outline_import_screen.dart';
import '../../features/library/library_screen.dart';
import '../../features/library/trash_screen.dart';
import '../../features/lint/lint_screen.dart';
import '../../features/outline/beat_matrix_screen.dart';
import '../../features/outline/chapter_outline_screen.dart';
import '../../features/outline/scene_board_screen.dart';
import '../../features/project/project_shell.dart';
import '../../features/settings/backup_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/sync_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/snapshot/snapshot_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/style/style_screen.dart';
import '../../features/suggest/suggestions_screen.dart';
import '../../features/timeline/events_screen.dart';
import '../../features/timeline/timeline_screen.dart';

int _intParam(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? 0;

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/trash',
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: '/settings/sync',
        builder: (context, state) => const SyncScreen(),
      ),
      GoRoute(
        path: '/settings/backup',
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: '/p/:pid',
        builder: (context, state) =>
            ProjectShell(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/entity/:eid',
        builder: (context, state) => EntityEditorScreen(
          projectId: _intParam(state, 'pid'),
          entityId: _intParam(state, 'eid'),
        ),
      ),
      GoRoute(
        path: '/p/:pid/chapter/:cid',
        builder: (context, state) => EditorScreen(
          projectId: _intParam(state, 'pid'),
          chapterId: _intParam(state, 'cid'),
          initialOffset: int.tryParse(state.uri.queryParameters['at'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/p/:pid/chapter/:cid/versions',
        builder: (context, state) => ChapterVersionsScreen(
          projectId: _intParam(state, 'pid'),
          chapterId: _intParam(state, 'cid'),
        ),
      ),
      GoRoute(
        path: '/p/:pid/chapter/:cid/read',
        builder: (context, state) => ReaderViewScreen(
          projectId: _intParam(state, 'pid'),
          chapterId: _intParam(state, 'cid'),
        ),
      ),
      GoRoute(
        path: '/p/:pid/suggestions',
        builder: (context, state) =>
            SuggestionsScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/stats',
        builder: (context, state) =>
            StatsScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/lint',
        builder: (context, state) =>
            LintScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/review',
        builder: (context, state) =>
            ReviewScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/style',
        builder: (context, state) =>
            StyleScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/scenes',
        builder: (context, state) =>
            SceneBoardScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/beats',
        builder: (context, state) =>
            BeatMatrixScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/events',
        builder: (context, state) =>
            EventsScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/foreshadows',
        builder: (context, state) =>
            ForeshadowScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/candidates',
        builder: (context, state) =>
            CandidatesScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/heatmap',
        builder: (context, state) =>
            EntityHeatmapScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/search',
        builder: (context, state) => SearchScreen(
          projectId: _intParam(state, 'pid'),
          entityId: int.tryParse(state.uri.queryParameters['eid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/p/:pid/snapshot',
        builder: (context, state) => SnapshotScreen(
          projectId: _intParam(state, 'pid'),
          initialChapter: int.tryParse(state.uri.queryParameters['c'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/p/:pid/timeline',
        builder: (context, state) =>
            TimelineScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/import',
        builder: (context, state) =>
            ImportScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/outline',
        builder: (context, state) =>
            ChapterOutlineScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/import-outline',
        builder: (context, state) =>
            OutlineImportScreen(projectId: _intParam(state, 'pid')),
      ),
      GoRoute(
        path: '/p/:pid/import-lore',
        builder: (context, state) =>
            LoreImportScreen(projectId: _intParam(state, 'pid')),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('走错路了')),
      body: Center(
        child: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('回书架'),
        ),
      ),
    ),
  );
});
