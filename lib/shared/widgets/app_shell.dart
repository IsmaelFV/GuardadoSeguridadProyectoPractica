// TODO: Queda por implementar un apartado de ajustes del menú lateral de cada rol.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:taskflow_ia/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:taskflow_ia/features/auth/presentation/providers/auth_provider.dart';
import 'package:taskflow_ia/features/auth/presentation/providers/tenant_provider.dart';
import 'package:taskflow_ia/features/auth/data/models/tenant.dart';
import 'package:taskflow_ia/config/theme/app_tokens.dart';
import 'package:taskflow_ia/shared/data/mock_models.dart';
import 'package:taskflow_ia/shared/providers/app_providers.dart';
import 'package:taskflow_ia/shared/widgets/app_widgets.dart';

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



          const NotificationBell(),



          IconButton(



            onPressed: () => ref.read(authProvider.notifier).signOut(),



            icon: Icon(Icons.logout_rounded, color: colors.textMuted),



            tooltip: 'Cerrar sesin',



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



  });







  final List<NavDestination> destinations;



  final String location;



  final UserContextData user;







  @override



  Widget build(BuildContext context, WidgetRef ref) {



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



            _TenantSelector(fallbackName: user.tenant),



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



                      title: 'DELIVERY',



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







// ---------------------------------------------------------------------------



// Tenant selector



// ---------------------------------------------------------------------------







/// Widget que muestra el nombre del tenant activo.



///



/// Si el usuario pertenece a más de un tenant, muestra un [DropdownButton]



/// que permite seleccionar el espacio de trabajo. En caso contrario,



/// muestra Ãºnicamente el nombre del tenant como texto.



class _TenantSelector extends ConsumerWidget {



  const _TenantSelector({required this.fallbackName});







  /// Nombre de reserva mientras los tenants se cargan o si no hay sesión.



  final String fallbackName;







  @override



  Widget build(BuildContext context, WidgetRef ref) {



    final AppColorTokens colors = context.colors;



    final TenantState tenantState = ref.watch(tenantProvider);







    // Mientras carga o sin tenants, mostrar el nombre de reserva



    if (tenantState.isLoading || tenantState.tenants.isEmpty) {



      return Text(



        (tenantState.currentTenant?.name ?? fallbackName).toUpperCase(),



        style: Theme.of(



          context,



        ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),



      );



    }







    // Un solo tenant â€” solo mostrar el nombre



    if (!tenantState.hasMultipleTenants) {



      return Text(



        tenantState.currentTenant!.name.toUpperCase(),



        style: Theme.of(



          context,



        ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),



      );



    }







    // MÃºltiples tenants â€” selector desplegable



    return DropdownButtonHideUnderline(



      child: DropdownButton<String>(



        value: tenantState.currentTenant?.id,



        isDense: true,



        icon: Icon(



          Icons.unfold_more_rounded,



          size: 16,



          color: colors.textMuted,



        ),



        style: Theme.of(



          context,



        ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),



        dropdownColor: colors.panel,



        onChanged: (String? tenantId) {

          if (tenantId == null) return;

          final tenant = tenantState.tenants.whereType<Tenant>().firstWhere(

            (t) => t.id == tenantId,

            orElse: () => tenantState.tenants.first!,

          );

          ref.read(tenantProvider.notifier).selectTenant(tenant);

        },

        items: tenantState.tenants

            .whereType<Tenant>()

            .map(

              (t) => DropdownMenuItem<String>(

                value: t.id,

                child: Text(

                  (t.name).toUpperCase(),

                  style: Theme.of(context).textTheme.titleMedium?.copyWith(

                    color: colors.textPrimary,

                  ),

                ),

              ),

            )



            .toList(),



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



                  color: selected ? colors.textPrimary : colors.sidebarMuted,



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



  if (route.startsWith('/app/ai')) return '/app/ai';



  if (route.startsWith('/app/integrations')) return '/app/integrations';



  if (route.startsWith('/app/invoices')) return '/app/invoices';



  if (route.startsWith('/app/notifications')) return '/app/notifications';



  if (route.startsWith('/app/settings')) return '/app/settings';



  return route;



}



