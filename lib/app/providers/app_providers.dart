import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_models.dart';
import '../data/demo_role_store.dart';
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

final demoRoleStoreProvider = Provider<DemoRoleStore>(
  (Ref ref) => DemoRoleStore(),
);

class DemoRoleController extends StateNotifier<DemoRole?> {
  DemoRoleController(this._store) : super(null) {
    _loadRole();
  }

  final DemoRoleStore _store;

  Future<void> _loadRole() async {
    state = await _store.load();
  }

  Future<void> updateRole(DemoRole? role) async {
    if (state == role) return;
    state = role;
    await _store.save(role);
  }
}

final demoRoleProvider = StateNotifierProvider<DemoRoleController, DemoRole?>((
  Ref ref,
) {
  return DemoRoleController(ref.watch(demoRoleStoreProvider));
});

final currentUserProvider = Provider<UserContextData>((Ref ref) {
  final DemoRole? role = ref.watch(demoRoleProvider);
  return role?.user ?? currentUser;
});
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

final customCursorEnabledProvider = StateProvider<bool>((Ref ref) => true);

String _sectionForRoute(String route) {
  final int thirdSlash = route.indexOf('/', 5);
  return thirdSlash > 0 ? route.substring(0, thirdSlash) : route;
}

final destinationsProvider = Provider<List<NavDestination>>((Ref ref) {
  final DemoRole? role = ref.watch(demoRoleProvider);
  if (role == null) return appDestinations;
  final Set<String> allowed = role.allowedSections;
  return appDestinations
      .where((NavDestination d) => allowed.contains(_sectionForRoute(d.route)))
      .toList();
});
final bottomDestinationsProvider = Provider<List<NavDestination>>((Ref ref) {
  final DemoRole? role = ref.watch(demoRoleProvider);
  if (role == null) return bottomDestinations;
  final Set<String> allowed = role.allowedSections;
  return bottomDestinations
      .where((NavDestination d) => allowed.contains(_sectionForRoute(d.route)))
      .toList();
});
final workspacePageProvider = Provider.family<WorkspacePageData, String>((
  Ref ref,
  String route,
) {
  final UserContextData user = ref.watch(currentUserProvider);
  return pageForRoute(route, user);
});
final searchQueryProvider = StateProvider<String>((Ref ref) => '');
