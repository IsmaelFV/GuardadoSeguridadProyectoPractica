import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import './app_theme_mode.dart';
import './theme_preferences_store.dart';

class ThemePreferenceController extends StateNotifier<AppThemePreference> {
  ThemePreferenceController(this._store) : super(AppThemePreference.system) {
    _loadPreference();
  }

  final ThemePreferencesStore _store;

  Future<void> _loadPreference() async {
    try {
      state = await _store.load();
    } catch (_) {
      state = AppThemePreference.system;
    }
  }

  Future<void> update(AppThemePreference preference) async {
    if (state == preference) {
      return;
    }

    state = preference;
    await _store.save(preference);
  }
}

final themePreferencesStoreProvider = Provider<ThemePreferencesStore>(
  (Ref ref) => ThemePreferencesStore(),
);
final themePreferenceProvider =
    StateNotifierProvider<ThemePreferenceController, AppThemePreference>(
      (Ref ref) =>
          ThemePreferenceController(ref.watch(themePreferencesStoreProvider)),
    );
final themeModeProvider = Provider<ThemeMode>(
  (Ref ref) => ref.watch(themePreferenceProvider).themeMode,
);
