import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/mock_models.dart';
import '../providers/app_providers.dart';
import '../router/app_routes.dart';
import '../theme/app_tokens.dart';
import 'app_widgets.dart';

class AppWorkspaceShell extends ConsumerWidget {
  const AppWorkspaceShell({
    required this.child,
    required this.location,
    super.key,
  });

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final List<NavDestination> destinations = ref.watch(destinationsProvider);
    final List<NavDestination> bottomItems = ref.watch(
      bottomDestinationsProvider,
    );
    final UserContextData user = ref.watch(currentUserProvider);
    final double width = MediaQuery.of(context).size.width;
    final bool desktop = isDesktopWidth(width);

    return Scaffold(
      backgroundColor: colors.background,
      drawer: desktop
          ? null
          : Drawer(
              width: 280,
              backgroundColor: Colors.transparent,
              child: _Sidebar(
                destinations: destinations,
                location: location,
                user: user,
              ),
            ),
      bottomNavigationBar:
          desktop ? null : _MobileNav(location: location, items: bottomItems),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: desktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 248,
                      child: _Sidebar(
                        destinations: destinations,
                        location: location,
                        user: user,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _WorkspacePanel(
                        child: child,
                        location: location,
                        user: user,
                      ),
                    ),
                  ],
                )
              : _WorkspacePanel(
                  child: child,
                  location: location,
                  user: user,
                  showMenu: true,
                ),
        ),
      ),
    );
  }
}

class _WorkspacePanel extends StatelessWidget {
  const _WorkspacePanel({
    required this.child,
    required this.location,
    required this.user,
    this.showMenu = false,
  });

  final Widget child;
  final String location;
  final UserContextData user;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundSoft,
        borderRadius: AppRadius.shell,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        children: <Widget>[
          _TopBar(location: location, user: user, showMenu: showMenu),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.background,
                border: Border(top: BorderSide(color: colors.stroke)),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(6),
                  bottomRight: Radius.circular(6),
                ),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({
    required this.location,
    required this.user,
    required this.showMenu,
  });

  final String location;
  final UserContextData user;
  final bool showMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final String dateLabel = DateFormat(
      'EEE dd MMM yyyy',
    ).format(DateTime.now()).toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          if (showMenu)
            Builder(
              builder: (BuildContext context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: Icon(Icons.menu_rounded, color: colors.textPrimary),
              ),
            ),
          if (!showMenu)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: Text(
                dateLabel,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          Expanded(
            child: TextField(
              onChanged: (String value) =>
                  ref.read(searchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: 'Buscar módulo, proyecto o tarea',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.textMuted,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          IconButton(
            onPressed: () => context.go(AppRoutes.notifications),
            icon: Icon(
              Icons.notifications_none_rounded,
              color: colors.textMuted,
            ),
            tooltip: 'Notificaciones',
          ),
          const SizedBox(width: AppSpacing.md),
          PopupMenuButton<String>(
            tooltip: '',
            offset: const Offset(0, 48),
            onSelected: (String value) async {
              if (value == 'profile') {
                context.go(AppRoutes.profile);
              } else if (value == 'logout') {
                await Supabase.instance.client.auth.signOut();
                if (context.mounted) context.go(AppRoutes.login);
              }
            },
            itemBuilder: (_) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.person_outline_rounded, size: 16),
                    SizedBox(width: 8),
                    Text('Mi perfil'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.logout_rounded, size: 16),
                    SizedBox(width: 8),
                    Text('Cerrar sesión'),
                  ],
                ),
              ),
            ],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AvatarBadge(label: user.initials),
                const SizedBox(width: AppSpacing.sm),
                if (!showMenu)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.keyboard_arrow_down_rounded,
                    size: 16, color: colors.textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.destinations,
    required this.location,
    required this.user,
  });

  final List<NavDestination> destinations;
  final String location;
  final UserContextData user;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.sidebar,
        borderRadius: AppRadius.shell,
        border: Border.all(color: colors.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'TASKFLOWIA',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textPrimary,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              user.tenant.toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              user.plan.toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.sidebarMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _SidebarGroup(
                      title: 'WORKSPACE',
                      items: destinations
                          .where(
                            (NavDestination item) =>
                                item.group == NavGroup.workspace,
                          )
                          .toList(),
                      location: location,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _SidebarGroup(
                      title: 'ENTREGA',
                      items: destinations
                          .where(
                            (NavDestination item) =>
                                item.group == NavGroup.delivery,
                          )
                          .toList(),
                      location: location,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _SidebarGroup(
                      title: 'CONTROL',
                      items: destinations
                          .where(
                            (NavDestination item) =>
                                item.group == NavGroup.control,
                          )
                          .toList(),
                      location: location,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarGroup extends StatelessWidget {
  const _SidebarGroup({
    required this.title,
    required this.items,
    required this.location,
  });

  final String title;
  final List<NavDestination> items;
  final String location;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: colors.sidebarMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...items.map(
          (NavDestination item) => _SidebarItem(
            item: item,
            selected: _sectionKey(location) == _sectionKey(item.route),
          ),
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.item, required this.selected});

  final NavDestination item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return InkWell(
      onTap: () => context.go(item.route),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
        child: Row(
          children: <Widget>[
            Container(
              width: 2,
              height: 20,
              color: selected ? colors.accent : Colors.transparent,
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              item.icon,
              size: 18,
              color: selected ? colors.textPrimary : colors.sidebarMuted,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                item.label.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color:
                          selected ? colors.textPrimary : colors.sidebarMuted,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1.0,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.location, required this.items});

  final String location;
  final List<NavDestination> items;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final String currentSection = _sectionKey(location);
    final int index = items.indexWhere(
      (NavDestination item) => _sectionKey(item.route) == currentSection,
    );

    return NavigationBar(
      backgroundColor: colors.panel,
      selectedIndex: index < 0 ? 0 : index,
      destinations: items
          .map(
            (NavDestination item) => NavigationDestination(
              icon: Icon(item.icon, color: colors.textMuted),
              selectedIcon: Icon(item.icon, color: colors.textPrimary),
              label: item.label.toUpperCase(),
            ),
          )
          .toList(),
      onDestinationSelected: (int selectedIndex) =>
          context.go(items[selectedIndex].route),
    );
  }
}

String _sectionKey(String route) {
  if (route.startsWith('/app/projects')) return '/app/projects';
  if (route.startsWith('/app/tasks')) return '/app/tasks';
  if (route.startsWith('/app/time')) return '/app/time';
  if (route.startsWith('/app/reports')) return '/app/reports';
  if (route.startsWith('/app/members')) return '/app/members';
  if (route.startsWith('/app/ai')) return '/app/ai';
  if (route.startsWith('/app/integrations')) return '/app/integrations';
  if (route.startsWith('/app/invoices')) return '/app/invoices';
  if (route.startsWith('/app/notifications')) return '/app/notifications';
  if (route.startsWith('/app/settings')) return '/app/settings';
  if (route.startsWith('/app/subscriptions')) return '/app/subscriptions';
  return route;
}
