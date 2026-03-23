import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/mock_models.dart';
import '../data/mock_repository.dart';
import '../theme/app_theme_mode.dart';
import '../theme/theme_preferences_store.dart';
import '../../features/auth/presentation/providers/tenant_provider.dart';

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

final currentUserProvider = Provider<UserContextData>((Ref ref) {
  final User? authUser = Supabase.instance.client.auth.currentUser;
  final TenantState tenantState = ref.watch(tenantProvider);
  final String tenantName = tenantState.currentTenant?.name ?? 'TaskFlowIA';
  final String planLabel = _planLabel(tenantState.currentTenant?.plan ?? 'free');

  if (authUser != null) {
    final String name = authUser.userMetadata?['name'] as String? ??
        authUser.email ??
        'Usuario';
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    final String initials = parts.length >= 2
        ? (parts[0][0] + parts[1][0]).toUpperCase()
        : (parts.isNotEmpty ? parts[0][0].toUpperCase() : 'U');
    return UserContextData(
      name: name,
      email: authUser.email ?? '',
      role: 'Miembro',
      tenant: tenantName,
      plan: planLabel,
      initials: initials,
    );
  }
  return currentUser;
});

String _planLabel(String plan) {
  switch (plan) {
    case 'pro':
      return 'Profesional';
    case 'enterprise':
      return 'Empresarial';
    default:
      return 'Estándar';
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
