import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_service.g.dart';

// Raw SharedPreferences instance provider — populated in main() before runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider'),
);

@riverpod
SharedPreferencesService sharedPreferencesService(Ref ref) {
  return SharedPreferencesService(ref.watch(sharedPreferencesProvider));
}

class SharedPreferencesService {
  SharedPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _keyThemeMode = 'theme_mode';
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyCurrency = 'currency';
  static const _keyLocale = 'locale';

  // ── Theme ──────────────────────────────────────────────────────────────────

  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_keyThemeMode, mode.name);

  // ── Onboarding ─────────────────────────────────────────────────────────────

  bool isOnboardingDone() => _prefs.getBool(_keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone() => _prefs.setBool(_keyOnboardingDone, true);

  // ── Currency ───────────────────────────────────────────────────────────────

  String getCurrency() => _prefs.getString(_keyCurrency) ?? 'USD';

  Future<void> setCurrency(String code) => _prefs.setString(_keyCurrency, code);

  // ── Locale ─────────────────────────────────────────────────────────────────

  String getLocale() => _prefs.getString(_keyLocale) ?? 'en';

  Future<void> setLocale(String languageCode) =>
      _prefs.setString(_keyLocale, languageCode);

  // ── Generic helpers ────────────────────────────────────────────────────────

  Future<void> clear() => _prefs.clear();
}
