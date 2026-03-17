import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';



import '../../features/landing/presentation/pages/landing_page.dart';

import '../../features/onboarding/presentation/pages/onboarding_pages.dart';

import '../../features/auth/presentation/pages/public_pages.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';

import '../../features/members/presentation/pages/members_page.dart';

import '../../features/notifications/presentation/pages/notifications_page.dart';

import '../../features/projects/presentation/pages/projects_page.dart';

import '../../features/reports/presentation/pages/reports_page.dart';

import '../../features/tasks/presentation/pages/tasks_page.dart';

import '../../shared/widgets/workspace_pages.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';

import '../../shared/providers/app_providers.dart';

import '../../shared/widgets/app_shell.dart';

import './app_routes.dart';

import './auth_guard.dart';



final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();



/// Provider que expone el GoRouter configurado con protección de rutas.

///

/// El router escucha [authProvider] a través de [AuthStateListenable] y

/// re-evalÃºa el redirect cada vez que la sesión cambia.

final routerProvider = Provider<GoRouter>((ref) {

  final notifier = AuthStateListenable(ref);



  final router = GoRouter(

    navigatorKey: _rootNavigatorKey,

    initialLocation: AppRoutes.landing,

    refreshListenable: notifier,

    redirect: (BuildContext context, GoRouterState state) {

      final isDemoMode = ref.read(demoRoleProvider) != null;

      return authRedirect(state, ref.read(authProvider), isDemoMode);

    },

    routes: <RouteBase>[

      GoRoute(

        path: AppRoutes.landing,

        builder: (BuildContext context, GoRouterState state) =>

            const LandingPage(),

      ),

      GoRoute(

        path: AppRoutes.login,

        builder: (BuildContext context, GoRouterState state) =>

            const PublicAuthPage(mode: AuthMode.login),

      ),

      GoRoute(

        path: AppRoutes.register,

        builder: (BuildContext context, GoRouterState state) =>

            const PublicAuthPage(mode: AuthMode.register),

      ),

      GoRoute(

        path: AppRoutes.forgotPassword,

        builder: (BuildContext context, GoRouterState state) =>

            const PublicAuthPage(mode: AuthMode.forgot),

      ),

      GoRoute(

        path: '${AppRoutes.invitation}/:token',

        builder: (BuildContext context, GoRouterState state) => PublicAuthPage(

          mode: AuthMode.invitation,

          token: state.pathParameters['token'],

        ),

      ),

      GoRoute(

        path: AppRoutes.onboardingCompany,

        builder: (BuildContext context, GoRouterState state) =>

            const OnboardingStepPage(route: AppRoutes.onboardingCompany),

      ),

      GoRoute(

        path: AppRoutes.onboardingPlan,

        builder: (BuildContext context, GoRouterState state) =>

            const OnboardingStepPage(route: AppRoutes.onboardingPlan),

      ),

      GoRoute(

        path: AppRoutes.onboardingTeam,

        builder: (BuildContext context, GoRouterState state) =>

            const OnboardingStepPage(route: AppRoutes.onboardingTeam),

      ),

      GoRoute(

        path: AppRoutes.onboardingComplete,

        builder: (BuildContext context, GoRouterState state) =>

            const OnboardingStepPage(route: AppRoutes.onboardingComplete),

      ),

      ShellRoute(

        builder: (BuildContext context, GoRouterState state, Widget child) {

          return AppWorkspaceShell(

            location: state.uri.toString(),

            child: child,

          );

        },

        routes: <RouteBase>[

          GoRoute(

            path: AppRoutes.dashboard,

            builder: (BuildContext context, GoRouterState state) =>

                const DashboardPage(),

          ),

          GoRoute(

            path: AppRoutes.projects,

            builder: (BuildContext context, GoRouterState state) =>

                const ProjectsPage(),

          ),

          GoRoute(

            path: AppRoutes.projectsNew,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.projectsNew),

          ),

          GoRoute(

            path: '/app/projects/:projectId/tasks',

            builder: (BuildContext context, GoRouterState state) =>

                TasksPage(

                  projectId: state.pathParameters['projectId']!,

                  projectName: (state.extra as String?) ?? 'Proyecto',

                ),

          ),

          GoRoute(

            path: '/app/projects/:projectId/members',

            builder: (BuildContext context, GoRouterState state) =>

                ProjectMembersPage(

                  projectId: state.pathParameters['projectId']!,

                ),

          ),

          GoRoute(

            path: '/app/projects/:projectId/milestones',

            builder: (BuildContext context, GoRouterState state) =>

                ProjectMilestonesPage(

                  projectId: state.pathParameters['projectId']!,

                ),

          ),

          GoRoute(

            path: '/app/projects/:projectId',

            builder: (BuildContext context, GoRouterState state) =>

                ProjectDetailPage(

                  projectId: state.pathParameters['projectId']!,

                ),

          ),

          GoRoute(

            path: AppRoutes.tasks,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.tasks),

          ),

          GoRoute(

            path: AppRoutes.tasksNew,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.tasksNew),

          ),

          GoRoute(

            path: '/app/tasks/:taskId',

            builder: (BuildContext context, GoRouterState state) =>

                TaskDetailPage(taskId: state.pathParameters['taskId']!),

          ),

          GoRoute(

            path: AppRoutes.time,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.time),

          ),

          GoRoute(

            path: AppRoutes.timeEntries,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.timeEntries),

          ),

          GoRoute(

            path: AppRoutes.timeWeekly,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.timeWeekly),

          ),

          GoRoute(

            path: AppRoutes.reports,

            builder: (BuildContext context, GoRouterState state) =>

                const ReportsPage(),

          ),

          GoRoute(

            path: AppRoutes.reportsEstimate,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.reportsEstimate),

          ),

          GoRoute(

            path: AppRoutes.reportsCapacity,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.reportsCapacity),

          ),

          GoRoute(

            path: AppRoutes.aiEstimate,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.aiEstimate),

          ),

          GoRoute(

            path: AppRoutes.aiPlan,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.aiPlan),

          ),

          GoRoute(

            path: AppRoutes.aiSummary,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.aiSummary),

          ),

          GoRoute(

            path: AppRoutes.integrations,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.integrations),

          ),

          GoRoute(

            path: AppRoutes.integrationsGit,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.integrationsGit),

          ),

          GoRoute(

            path: AppRoutes.integrationsCalendar,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(

                  route: AppRoutes.integrationsCalendar,

                ),

          ),

          GoRoute(

            path: AppRoutes.integrationsNotifications,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(

                  route: AppRoutes.integrationsNotifications,

                ),

          ),

          GoRoute(

            path: AppRoutes.invoices,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.invoices),

          ),

          GoRoute(

            path: AppRoutes.invoicesGenerate,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.invoicesGenerate),

          ),

          GoRoute(

            path: '/app/invoices/:invoiceId',

            builder: (BuildContext context, GoRouterState state) =>

                InvoiceDetailPage(

                  invoiceId: state.pathParameters['invoiceId']!,

                ),

          ),

          GoRoute(

            path: AppRoutes.notifications,

            builder: (BuildContext context, GoRouterState state) =>

                const NotificationsPage(),

          ),

          GoRoute(

            path: AppRoutes.notificationPreferences,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(

                  route: AppRoutes.notificationPreferences,

                ),

          ),

          GoRoute(

            path: AppRoutes.settingsCompany,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.settingsCompany),

          ),

          GoRoute(

            path: AppRoutes.settingsUsersRoles,

            builder: (BuildContext context, GoRouterState state) =>

                const MembersPage(),

          ),

          GoRoute(

            path: AppRoutes.settingsBranding,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.settingsBranding),

          ),

          GoRoute(

            path: AppRoutes.settingsInterface,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.settingsInterface),

          ),

          GoRoute(

            path: AppRoutes.settingsSecurity,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.settingsSecurity),

          ),

          GoRoute(

            path: AppRoutes.profile,

            builder: (BuildContext context, GoRouterState state) =>

                const WorkspaceRoutePage(route: AppRoutes.profile),

          ),

        ],

      ),

    ],

  );



  ref.onDispose(() {

    router.dispose();

    notifier.dispose();

  });



  return router;

});



/// Mantiene compatibilidad con codigo existente que use [AppRouter.router].

/// @deprecated Usa [routerProvider] en su lugar.

class AppRouter {

  static GoRouter? _instance;

  static GoRouter get router {

    assert(

      _instance != null,

      'AppRouter.router accessed before routerProvider was created. '

      'Use ref.watch(routerProvider) instead.',

    );

    return _instance!;

  }

}

