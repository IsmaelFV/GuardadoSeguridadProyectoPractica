import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_models.dart';
import '../data/mock_repository.dart';

final demoRoleProvider = StateProvider<DemoRole?>((Ref ref) => null);

final currentUserProvider = Provider<UserContextData>((Ref ref) {
  final DemoRole? role = ref.watch(demoRoleProvider);
  return role?.user ?? currentUser;
});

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
