import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';



import '../data/mock_models.dart';

import '../data/mock_repository.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';



final demoRoleProvider = StateProvider<DemoRole?>((Ref ref) => null);



final currentUserProvider = Provider<UserContextData>((Ref ref) {

  final DemoRole? role = ref.watch(demoRoleProvider);
  
  // Si hay un rol de demo, usar los datos del demo
  if (role != null) {
    return role.user;
  }
  
  // En caso contrario, obtener el usuario autenticado actual de Supabase
  final User? authUser = ref.watch(currentAuthUserProvider);
  
  // Mapear el usuario de Supabase a UserContextData
  if (authUser != null) {
    final String name = authUser.userMetadata?['name'] as String? ?? authUser.email ?? 'Usuario';
    final String initials = _calculateInitials(name);
    
    return UserContextData(
      name: name,
      email: authUser.email ?? '',
      role: 'Miembro',
      tenant: 'TaskFlowIA',
      plan: 'Standard',
      initials: initials,
    );
  }

  return currentUser;
});



String _calculateInitials(String name) {
  final List<String> parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
  return parts.isNotEmpty ? parts[0].substring(0, 1).toUpperCase() : 'U';
}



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

final workspacePageProvider = Provider.family<WorkspacePageData, String>(

  (Ref ref, String route) => pageForRoute(route),

);

final searchQueryProvider = StateProvider<String>((Ref ref) => '');

