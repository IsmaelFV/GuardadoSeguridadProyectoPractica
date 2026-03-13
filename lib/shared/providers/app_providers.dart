import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:practicas_pm_ai/shared/data/mock_models.dart';
import 'package:practicas_pm_ai/shared/data/mock_repository.dart';

final currentUserProvider = Provider<UserContextData>((Ref ref) => currentUser);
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
