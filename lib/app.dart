import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:travel_planner_app/core/router/app_router.dart';
import 'package:travel_planner_app/core/services/shared_preferences_service.dart';
import 'package:travel_planner_app/core/theme/app_theme.dart';

part 'app.g.dart';

// ── Theme mode provider ────────────────────────────────────────────────────

@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() {
    return ref.watch(sharedPreferencesServiceProvider).getThemeMode();
  }

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(sharedPreferencesServiceProvider).setThemeMode(mode);
    state = mode;
  }

  void toggle() => setMode(
        state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      );
}

// ── Root widget ────────────────────────────────────────────────────────────

class TravelPlannerApp extends ConsumerWidget {
  const TravelPlannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeNotifierProvider);

    return MaterialApp.router(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
