class AppRoutes {
  static const landing = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const invitation = '/invitation';

  static const onboardingCompany = '/onboarding/company';
  static const onboardingPlan = '/onboarding/plan';
  static const onboardingTeam = '/onboarding/team';
  static const onboardingComplete = '/onboarding/complete';

  static const dashboard = '/app/dashboard';
  static const projects = '/app/projects';
  static const projectsNew = '/app/projects/new';
  static const projectDetailBase = '/app/projects';

  static const tasks = '/app/tasks';
  static const tasksNew = '/app/tasks/new';
  static const taskDetailBase = '/app/tasks';

  static const time = '/app/time';
  static const timeEntries = '/app/time/entries';
  static const timeWeekly = '/app/time/weekly';

  static const reports = '/app/reports';
  static const reportsEstimate = '/app/reports/estimate-vs-real';
  static const reportsCapacity = '/app/reports/capacity';

  static const aiEstimate = '/app/ai/estimate';
  static const aiPlan = '/app/ai/plan';
  static const aiSummary = '/app/ai/summary';

  static const integrations = '/app/integrations';
  static const integrationsGit = '/app/integrations/git';
  static const integrationsCalendar = '/app/integrations/calendar';
  static const integrationsNotifications = '/app/integrations/notifications';

  static const invoices = '/app/invoices';
  static const invoicesGenerate = '/app/invoices/generate';
  static const invoiceDetailBase = '/app/invoices';

  static const notifications = '/app/notifications';
  static const notificationPreferences = '/app/notifications/preferences';

  static const settingsCompany = '/app/settings/company';
  static const settingsUsersRoles = '/app/settings/users-roles';
  static const settingsBranding = '/app/settings/branding';
  static const settingsInterface = '/app/settings/interface';
  static const settingsSecurity = '/app/settings/security';

  static const profile = '/app/profile';

  static String invitationToken(String token) => '$invitation/$token';
  static String projectDetail(String projectId) =>
      '$projectDetailBase/$projectId';
  static String projectMembers(String projectId) =>
      '$projectDetailBase/$projectId/members';
  static String projectMilestones(String projectId) =>
      '$projectDetailBase/$projectId/milestones';
  static String projectTasks(String projectId) =>
      '$projectDetailBase/$projectId/tasks';
  static String taskDetail(String taskId) => '$taskDetailBase/$taskId';
  static String invoiceDetail(String invoiceId) =>
      '$invoiceDetailBase/$invoiceId';
}
