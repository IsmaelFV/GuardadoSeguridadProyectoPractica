import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_models.dart';
import '../data/mock_repository.dart';
import '../theme/app_theme_mode.dart';
import '../theme/theme_preferences_store.dart';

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

final currentUserProvider = Provider<UserContextData>((Ref ref) => currentUser);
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
final destinationsProvider = Provider<List<NavDestination>>(
  (Ref ref) => appDestinations,
);
final bottomDestinationsProvider = Provider<List<NavDestination>>(
  (Ref ref) => bottomDestinations,
);
final workspacePageProvider = Provider.family<WorkspacePageData, String>(
  (Ref ref, String route) => pageForRoute(route),
);
final searchQueryProvider = StateProvider<String>((Ref ref) => '');
