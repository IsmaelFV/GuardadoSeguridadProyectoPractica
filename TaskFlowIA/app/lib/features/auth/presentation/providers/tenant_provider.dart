import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/tenant_repository.dart';

import '../../data/models/tenant.dart';

import './auth_provider.dart';

// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------

final tenantRepositoryProvider = Provider<TenantRepository>(
  (Ref ref) => TenantRepository(),
);

// ---------------------------------------------------------------------------

// Estado del notifier

// ---------------------------------------------------------------------------

/// Estado que encapsula la lista de tenants y el tenant activo.

class TenantState {
  const TenantState({
    this.tenants = const <Tenant>[],
    this.currentTenant,
    this.isLoading = false,
    this.error,
  });

  final List<Tenant> tenants;

  final Tenant? currentTenant;

  final bool isLoading;

  final String? error;

  bool get hasMultipleTenants => tenants.length > 1;

  bool get hasTenant => currentTenant != null;

  TenantState copyWith({
    List<Tenant>? tenants,
    Tenant? currentTenant,
    bool clearCurrentTenant = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return TenantState(
      tenants: tenants ?? this.tenants,
      currentTenant:
          clearCurrentTenant ? null : (currentTenant ?? this.currentTenant),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ---------------------------------------------------------------------------

// Notifier

// ---------------------------------------------------------------------------

class TenantNotifier extends StateNotifier<TenantState> {
  TenantNotifier(this._repo) : super(const TenantState());

  final TenantRepository _repo;

  /// Carga los tenants del usuario autenticado y restaura la selección

  /// previa desde SharedPreferences.

  ///

  /// Debe llamarse tras [AuthAuthenticated].

  Future<void> loadTenants() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<Tenant> tenants = await _repo.getUserTenants();

      // Intentar restaurar el tenant guardado

      Tenant? current = await _repo.getCurrentTenant();

      // Si no había tenant guardado o era inválido, tomar el primero

      if (current == null && tenants.isNotEmpty) {
        current = tenants.first;

        await _repo.setCurrentTenant(current.id);
      }

      state = state.copyWith(
        tenants: tenants,
        currentTenant: current,
        clearCurrentTenant: current == null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'No se pudieron cargar los espacios de trabajo: $e',
      );
    }
  }

  /// Cambia el tenant activo, lo persiste y notifica a los suscriptores.

  Future<void> selectTenant(Tenant tenant) async {
    await _repo.setCurrentTenant(tenant.id);

    state = state.copyWith(currentTenant: tenant, clearError: true);
  }

  /// Limpia el estado al cerrar sesión.

  void clear() {
    state = const TenantState();
  }

  /// Actualiza el plan del tenant actual en Supabase y en el estado local.
  Future<void> updatePlan(String newPlan) async {
    final Tenant? current = state.currentTenant;
    if (current == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.updateTenantPlan(current.id, newPlan);
      final Tenant updated = current.copyWith(plan: newPlan);
      final List<Tenant> updatedTenants = state.tenants
          .map((Tenant t) => t.id == updated.id ? updated : t)
          .toList();
      state = state.copyWith(
        tenants: updatedTenants,
        currentTenant: updated,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'No se pudo actualizar el plan: $e',
      );
    }
  }
}

// ---------------------------------------------------------------------------

// Providers expuestos a la UI

// ---------------------------------------------------------------------------

/// Provider principal de multi-tenancy.

final tenantProvider = StateNotifierProvider<TenantNotifier, TenantState>(
  (Ref ref) => TenantNotifier(ref.watch(tenantRepositoryProvider)),
);

/// Acceso directo a la lista de tenants del usuario.

final userTenantsProvider = Provider<List<Tenant>>(
  (Ref ref) => ref.watch(tenantProvider).tenants,
);

/// Acceso directo al tenant actualmente seleccionado (puede ser null).

final currentTenantProvider = Provider<Tenant?>(
  (Ref ref) => ref.watch(tenantProvider).currentTenant,
);

// ---------------------------------------------------------------------------

// Reacción automática: cargar tenants al autenticarse

// ---------------------------------------------------------------------------

/// Provider auxiliar que carga los tenants cada vez que la sesión cambia.

///

/// Debe mantenerse activo mientras la app esté corriendo; se instancia

/// en [TaskFlowIAApp] mediante `ref.listen`.

final tenantSessionSyncProvider = Provider<void>((Ref ref) {
  ref.listen<AuthSessionState>(authProvider,
      (AuthSessionState? previous, AuthSessionState next) {
    if (next is AuthAuthenticated) {
      ref.read(tenantProvider.notifier).loadTenants();
    } else if (next is AuthUnauthenticated) {
      ref.read(tenantProvider.notifier).clear();
    }
  });
});
