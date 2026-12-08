import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/input/app_shortcuts.dart';
import '../../core/theme/palette.dart';
import '../../features/editor/chapters_screen.dart';
import '../../features/entities/entities_screen.dart';
import '../../features/graph/graph_screen.dart';
import '../../features/lint/lint_screen.dart';
import '../../features/outline/book_plan_screen.dart';
import '../../features/project/overview_screen.dart';
import '../../providers.dart';
import '../export/export_sheet.dart';

/// 项目内的标签页序号。用 ValueNotifier 而不是路由，
/// 因为带 :pid 的分支路由不被 go_router 的 StatefulShellRoute 允许。
final projectTabProvider =
    Provider.family<ValueNotifier<int>, int>((ref, projectId) {
  final notifier = ValueNotifier<int>(0);
  ref.onDispose(notifier.dispose);
  return notifier;
});

const kTabPlan = 0;
const kTabOverview = 1;
const kTabGraph = 2;
const kTabEntities = 3;
const kTabChapters = 4;
const kTabLint = 5;

/// 项目内的外壳：宽屏用 NavigationRail，窄屏用底部导航。
class ProjectShell extends ConsumerWidget {
  const ProjectShell({super.key, required this.projectId});

  final int projectId;

  static const _destinations = <_Dest>[
    _Dest('总纲', Icons.account_tree_outlined, Icons.account_tree),
    _Dest('概览', Icons.dashboard_outlined, Icons.dashboard),
    _Dest('图谱', Icons.hub_outlined, Icons.hub),
    _Dest('实体', Icons.people_outline, Icons.people),
    _Dest('正文', Icons.edit_note_outlined, Icons.edit_note),
    _Dest('校对', Icons.rule_outlined, Icons.rule),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final tab = ref.watch(projectTabProvider(projectId));
    final wide = MediaQuery.sizeOf(context).width >= 720;

    void select(int index) => tab.value = index;

    return ProjectShortcuts(
      onTab: select,
      onSearch: () => context.push('/p/$projectId/search'),
      child: ValueListenableBuilder<int>(
        valueListenable: tab,
        builder: (context, current, _) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                tooltip: '书架',
                onPressed: () => context.go('/'),
              ),
              title: Text(
                project?.title ?? '…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: Serif.family,
                  fontFamilyFallback: Serif.fallback,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: '检索正文',
                  onPressed: () => context.push('/p/$projectId/search'),
                  icon: const Icon(Icons.search, size: 20),
                ),
                if (wide) ...[
                  TextButton.icon(
                    onPressed: () => context.push('/p/$projectId/import'),
                    icon: const Icon(Icons.file_download_outlined, size: 17),
                    label: const Text('导入'),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        showExportSheet(context, projectId: projectId),
                    icon: const Icon(Icons.ios_share, size: 17),
                    label: const Text('导出'),
                  ),
                  _ProjectMoreMenu(
                      projectId: projectId, includeFileActions: false),
                  IconButton(
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.tune, size: 19),
                    tooltip: '设置',
                  ),
                  const SizedBox(width: 6),
                ] else
                  _ProjectMoreMenu(
                      projectId: projectId, includeFileActions: true),
              ],
            ),
            body: wide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: current,
                        onDestinationSelected: select,
                        labelType: NavigationRailLabelType.all,
                        groupAlignment: -0.85,
                        destinations: [
                          for (final d in _destinations)
                            NavigationRailDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selectedIcon),
                              label: Text(d.label),
                            ),
                        ],
                      ),
                      VerticalDivider(
                          width: 1, thickness: 1, color: context.border),
                      Expanded(
                          child: _Tabs(projectId: projectId, index: current)),
                    ],
                  )
                : _Tabs(projectId: projectId, index: current),
            bottomNavigationBar: wide
                ? null
                : NavigationBar(
                    selectedIndex: current,
                    onDestinationSelected: select,
                    destinations: [
                      for (final d in _destinations)
                        NavigationDestination(
                          icon: Icon(d.icon, size: 22),
                          selectedIcon: Icon(d.selectedIcon, size: 22),
                          label: d.label,
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.projectId, required this.index});

  final int projectId;
  final int index;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: index,
      children: [
        BookPlanScreen(projectId: projectId),
        OverviewScreen(projectId: projectId),
        GraphScreen(projectId: projectId),
        EntitiesScreen(projectId: projectId),
        ChaptersScreen(projectId: projectId),
        LintScreen(projectId: projectId),
      ],
    );
  }
}

class _Dest {
  const _Dest(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// 项目内的「更多」菜单：把不进底部标签、但写作时经常要用的页面收在这里。
///
/// 宽屏已经有导入/导出按钮，所以只补工具页；窄屏则把文件操作也一并收进来。
class _ProjectMoreMenu extends StatelessWidget {
  const _ProjectMoreMenu(
      {required this.projectId, required this.includeFileActions});

  final int projectId;
  final bool includeFileActions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz, size: 22),
      tooltip: '更多',
      onSelected: (value) {
        switch (value) {
          case 'stats':
            context.push('/p/$projectId/stats');
            break;
          case 'scenes':
            context.push('/p/$projectId/scenes');
            break;
          case 'beats':
            context.push('/p/$projectId/beats');
            break;
          case 'events':
            context.push('/p/$projectId/events');
            break;
          case 'foreshadows':
            context.push('/p/$projectId/foreshadows');
            break;
          case 'review':
            context.push('/p/$projectId/review');
            break;
          case 'style':
            context.push('/p/$projectId/style');
            break;
          case 'candidates':
            context.push('/p/$projectId/candidates');
            break;
          case 'lore-import':
            context.push('/p/$projectId/import-lore');
            break;
          case 'heatmap':
            context.push('/p/$projectId/heatmap');
            break;
          case 'timeline':
            context.push('/p/$projectId/timeline');
            break;
          case 'import':
            context.push('/p/$projectId/import');
            break;
          case 'outline':
            context.push('/p/$projectId/outline');
            break;
          case 'outline-import':
            context.push('/p/$projectId/import-outline');
            break;
          case 'export':
            showExportSheet(context, projectId: projectId);
            break;
          case 'settings':
            context.push('/settings');
            break;
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'stats', child: Text('写作统计')),
        const PopupMenuItem(value: 'outline', child: Text('章纲')),
        const PopupMenuItem(value: 'scenes', child: Text('场景板')),
        const PopupMenuItem(value: 'beats', child: Text('情节线矩阵')),
        const PopupMenuItem(value: 'events', child: Text('事件时间线')),
        const PopupMenuItem(value: 'foreshadows', child: Text('伏笔清单')),
        const PopupMenuItem(value: 'review', child: Text('一致性报告')),
        const PopupMenuItem(value: 'style', child: Text('文风画像')),
        const PopupMenuItem(value: 'candidates', child: Text('AI 抽取候选')),
        const PopupMenuItem(value: 'lore-import', child: Text('导入设定')),
        const PopupMenuItem(value: 'heatmap', child: Text('出场热力')),
        const PopupMenuItem(value: 'timeline', child: Text('关系演化')),
        if (includeFileActions) ...[
          const PopupMenuDivider(),
          const PopupMenuItem(value: 'import', child: Text('导入旧稿')),
          const PopupMenuItem(value: 'outline-import', child: Text('导入大纲')),
          const PopupMenuItem(value: 'export', child: Text('导出')),
          const PopupMenuItem(value: 'settings', child: Text('设置')),
        ],
      ],
    );
  }
}
