import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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
    final DemoRole? demoRole = ref.watch(demoRoleProvider);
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
                demoRole: demoRole,
              ),
            ),
      bottomNavigationBar: desktop
          ? null
          : _MobileNav(location: location, items: bottomItems),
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
                        demoRole: demoRole,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _WorkspacePanel(
                        child: child,
                        location: location,
                        user: user,
                        demoRole: demoRole,
                      ),
                    ),
                  ],
                )
              : _WorkspacePanel(
                  child: child,
                  location: location,
                  user: user,
                  showMenu: true,
                  demoRole: demoRole,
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
    this.demoRole,
  });

  final Widget child;
  final String location;
  final UserContextData user;
  final bool showMenu;
  final DemoRole? demoRole;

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
          _TopBar(
            location: location,
            user: user,
            showMenu: showMenu,
            demoRole: demoRole,
          ),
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
    this.demoRole,
  });

  final String location;
  final UserContextData user;
  final bool showMenu;
  final DemoRole? demoRole;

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
          if (demoRole != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ToneChip(
                label: 'DEMO — ${demoRole!.label.toUpperCase()}',
                tone: AppTone.mint,
              ),
            ),
          if (!showMenu && demoRole == null)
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
                hintText: 'Search module, project or task',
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
          Row(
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
            ],
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.destinations,
    required this.location,
    required this.user,
    this.demoRole,
  });

  final List<NavDestination> destinations;
  final String location;
  final UserContextData user;
  final DemoRole? demoRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;

    final List<NavDestination> workspaceItems = destinations
        .where((NavDestination item) => item.group == NavGroup.workspace)
        .toList();
    final List<NavDestination> deliveryItems = destinations
        .where((NavDestination item) => item.group == NavGroup.delivery)
        .toList();
    final List<NavDestination> controlItems = destinations
        .where((NavDestination item) => item.group == NavGroup.control)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: colors.sidebar,
        borderRadius: AppRadius.shell,
        border: Border.all(color: colors.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? 'assets/images/logo_white.png'
                      : 'assets/images/logo_black.png',
                  width: 44,
                  height: 44,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'TASKFLOWIA',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textPrimary,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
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
            if (demoRole != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.accentBackground,
                  borderRadius: AppRadius.pill,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(demoRole!.icon, size: 16, color: colors.textOnAccent),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        demoRole!.label.toUpperCase(),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colors.textOnAccent,
                              letterSpacing: 0.5,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (workspaceItems.isNotEmpty)
                      _SidebarGroup(
                        title: 'WORKSPACE',
                        items: workspaceItems,
                        location: location,
                      ),
                    if (deliveryItems.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      _SidebarGroup(
                        title: 'DELIVERY',
                        items: deliveryItems,
                        location: location,
                      ),
                    ],
                    if (controlItems.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      _SidebarGroup(
                        title: 'CONTROL',
                        items: controlItems,
                        location: location,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (demoRole != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(demoRoleProvider.notifier).updateRole(null);
                    context.go(AppRoutes.landing);
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: const Text('VOLVER A LANDING'),
                ),
              ),
            ],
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

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({required this.item, required this.selected});

  final NavDestination item;
  final bool selected;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final bool highlighted = widget.selected || _hovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.item.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
          decoration: BoxDecoration(
            color: _hovered && !widget.selected
                ? colors.backgroundSoft.withOpacity(0.5)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 2,
                height: 20,
                color: highlighted ? colors.accent : Colors.transparent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                widget.item.icon,
                size: 18,
                color: highlighted ? colors.textPrimary : colors.sidebarMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  widget.item.label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: highlighted
                        ? colors.textPrimary
                        : colors.sidebarMuted,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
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
  if (route.startsWith('/app/ai')) return '/app/ai';
  if (route.startsWith('/app/integrations')) return '/app/integrations';
  if (route.startsWith('/app/invoices')) return '/app/invoices';
  if (route.startsWith('/app/notifications')) return '/app/notifications';
  if (route.startsWith('/app/settings')) return '/app/settings';
  return route;
}
