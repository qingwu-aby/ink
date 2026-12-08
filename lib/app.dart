import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/sync_watcher.dart';
import 'providers.dart';

class MopuApp extends ConsumerStatefulWidget {
  const MopuApp({super.key});

  @override
  ConsumerState<MopuApp> createState() => _MopuAppState();
}

class _MopuAppState extends ConsumerState<MopuApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return SyncWatcher(
      messengerKey: _messengerKey,
      child: MaterialApp.router(
        title: '可道',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messengerKey,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        scrollBehavior: const AppScrollBehavior(),
        routerConfig: router,
        locale: const Locale('zh', 'CN'),
        supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}

/// 桌面端的滚动观感：去掉 Material 的拉伸光晕（overscroll indicator）。
/// Windows / macOS 官方应用滚到头就是停住，不会出现一圈彩色涟漪；
/// 触摸设备仍然保留 Material 的默认反馈。
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (getPlatform(context)) {
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
        return child;
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
        return super.buildOverscrollIndicator(context, child, details);
    }
  }
}
