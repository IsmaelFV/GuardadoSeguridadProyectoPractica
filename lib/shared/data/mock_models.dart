import 'package:flutter/material.dart';

enum NavGroup { workspace, delivery, control }

enum AppTone { mint, amber, coral, sky, slate }

enum DemoRole { admin, pm, member, client }

extension DemoRoleExt on DemoRole {
  String get label {
    switch (this) {
      case DemoRole.admin:
        return 'Admin de empresa';
      case DemoRole.pm:
        return 'Jefe de proyecto';
      case DemoRole.member:
        return 'Miembro';
      case DemoRole.client:
        return 'Cliente';
    }
  }

  IconData get icon {
    switch (this) {
      case DemoRole.admin:
        return Icons.admin_panel_settings_rounded;
      case DemoRole.pm:
        return Icons.engineering_rounded;
      case DemoRole.member:
        return Icons.person_rounded;
      case DemoRole.client:
        return Icons.visibility_rounded;
    }
  }

  UserContextData get user {
    switch (this) {
      case DemoRole.admin:
        return const UserContextData(
          name: 'Carlos Vega',
          email: 'carlos@atlasstudio.dev',
          role: 'Administrador',
          tenant: 'Atlas Studio',
          plan: 'Enterprise',
          initials: 'CV',
        );
      case DemoRole.pm:
        return const UserContextData(
          name: 'Jesus Martin',
          email: 'jesus@atlasstudio.dev',
          role: 'Project Lead',
          tenant: 'Atlas Studio',
          plan: 'Growth',
          initials: 'JM',
        );
      case DemoRole.member:
        return const UserContextData(
          name: 'Ana Ruiz',
          email: 'ana@atlasstudio.dev',
          role: 'Developer',
          tenant: 'Atlas Studio',
          plan: 'Growth',
          initials: 'AR',
        );
      case DemoRole.client:
        return const UserContextData(
          name: 'Laura Pinto',
          email: 'laura@clientcorp.com',
          role: 'Cliente externo',
          tenant: 'Atlas Studio',
          plan: 'Invitado',
          initials: 'LP',
        );
    }
  }

  Set<String> get allowedSections {
    switch (this) {
      case DemoRole.admin:
        return <String>{
          '/app/dashboard', '/app/projects', '/app/tasks', '/app/time',
          '/app/reports', '/app/ai', '/app/integrations', '/app/invoices',
          '/app/notifications', '/app/settings', '/app/profile',
        };
      case DemoRole.pm:
        return <String>{
          '/app/dashboard', '/app/projects', '/app/tasks', '/app/time',
          '/app/reports', '/app/ai', '/app/profile',
        };
      case DemoRole.member:
        return <String>{
          '/app/dashboard', '/app/tasks', '/app/time',
          '/app/notifications', '/app/profile',
        };
      case DemoRole.client:
        return <String>{
          '/app/dashboard', '/app/projects', '/app/notifications',
        };
    }
  }
}

class NavDestination {
  const NavDestination({
    required this.label,
    required this.route,
    required this.hint,
    required this.icon,
    required this.group,
    this.inBottomBar = false,
  });

  final String label;
  final String route;
  final String hint;
  final IconData icon;
  final NavGroup group;
  final bool inBottomBar;
}

class ActionModel {
  const ActionModel({
    required this.label,
    required this.icon,
    this.route,
    this.message = 'Funcion disponible en el siguiente sprint.',
    this.isPrimary = true,
  });

  final String label;
  final IconData icon;
  final String? route;
  final String message;
  final bool isPrimary;
}

class StatMetric {
  const StatMetric({
    required this.title,
    required this.value,
    required this.delta,
    required this.footnote,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String value;
  final String delta;
  final String footnote;
  final IconData icon;
  final AppTone tone;
}

class CollectionItem {
  const CollectionItem({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.chipLabel,
    required this.icon,
    required this.tone,
    this.route,
    this.actionLabel = 'Abrir',
  });

  final String title;
  final String subtitle;
  final String meta;
  final String chipLabel;
  final IconData icon;
  final AppTone tone;
  final String? route;
  final String actionLabel;
}

class TimelineItem {
  const TimelineItem({
    required this.title,
    required this.when,
    required this.summary,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String when;
  final String summary;
  final IconData icon;
  final AppTone tone;
}

class TableRowData {
  const TableRowData({
    required this.cells,
    this.actionLabel = 'Ver',
    this.route,
  });

  final List<String> cells;
  final String actionLabel;
  final String? route;
}

class BoardCardData {
  const BoardCardData({
    required this.title,
    required this.owner,
    required this.due,
    required this.tag,
    required this.tone,
  });

  final String title;
  final String owner;
  final String due;
  final String tag;
  final AppTone tone;
}

class BoardLaneData {
  const BoardLaneData({
    required this.title,
    required this.count,
    required this.cards,
    required this.tone,
  });

  final String title;
  final String count;
  final List<BoardCardData> cards;
  final AppTone tone;
}

class FormSectionData {
  const FormSectionData({
    required this.title,
    required this.description,
    required this.fields,
    this.note = '',
  });

  final String title;
  final String description;
  final List<String> fields;
  final String note;
}

enum WorkspaceSpecialPanelType { themeModeControl }

class WorkspaceSpecialPanelData {
  const WorkspaceSpecialPanelData({
    required this.type,
    required this.title,
    required this.description,
  });

  final WorkspaceSpecialPanelType type;
  final String title;
  final String description;
}

class WorkspacePageData {
  const WorkspacePageData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.heroLabel,
    required this.primaryAction,
    required this.secondaryAction,
    this.metrics = const [],
    this.collections = const [],
    this.timeline = const [],
    this.tableColumns = const [],
    this.tableRows = const [],
    this.lanes = const [],
    this.formSections = const [],
    this.specialPanels = const [],
    this.showInsightPanel = false,
    this.collectionTitle = 'Bloques clave',
    this.timelineTitle = 'Actividad reciente',
    this.tableTitle = 'Estado del modulo',
    this.insightTitle = 'Preparado para conectar backend',
    this.insightValue = 'Mock mode',
    this.insightBody =
        'Todos los botones producen navegacion o feedback visual.',
  });

  final String eyebrow;
  final String title;
  final String description;
  final String heroLabel;
  final ActionModel primaryAction;
  final ActionModel secondaryAction;
  final List<StatMetric> metrics;
  final List<CollectionItem> collections;
  final List<TimelineItem> timeline;
  final List<String> tableColumns;
  final List<TableRowData> tableRows;
  final List<BoardLaneData> lanes;
  final List<FormSectionData> formSections;
  final List<WorkspaceSpecialPanelData> specialPanels;
  final bool showInsightPanel;
  final String collectionTitle;
  final String timelineTitle;
  final String tableTitle;
  final String insightTitle;
  final String insightValue;
  final String insightBody;
}

class UserContextData {
  const UserContextData({
    required this.name,
    required this.email,
    required this.role,
    required this.tenant,
    required this.plan,
    required this.initials,
  });

  final String name;
  final String email;
  final String role;
  final String tenant;
  final String plan;
  final String initials;
}

class DashboardTaskBannerData {
  const DashboardTaskBannerData({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.taskCount,
    required this.cta,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String taskCount;
  final ActionModel cta;
}

class SprintPanelData {
  const SprintPanelData({
    required this.title,
    required this.sprintLabel,
    required this.percent,
    required this.completed,
    required this.inProgress,
    required this.pending,
  });

  final String title;
  final String sprintLabel;
  final int percent;
  final String completed;
  final String inProgress;
  final String pending;
}

class StreetTaskItem {
  const StreetTaskItem({
    required this.title,
    required this.meta,
    required this.counts,
    required this.due,
    required this.statusLabel,
    required this.statusTone,
    this.route,
  });

  final String title;
  final String meta;
  final String counts;
  final String due;
  final String statusLabel;
  final AppTone statusTone;
  final String? route;
}

class ProjectMonogramData {
  const ProjectMonogramData({
    required this.initials,
    required this.name,
    required this.client,
    required this.dateLabel,
    this.route,
  });

  final String initials;
  final String name;
  final String client;
  final String dateLabel;
  final String? route;
}

class TeamMemberData {
  const TeamMemberData({
    required this.initials,
    required this.name,
    required this.role,
  });

  final String initials;
  final String name;
  final String role;
}

class MessagePreviewData {
  const MessagePreviewData({
    required this.author,
    required this.preview,
    required this.unread,
    this.route,
  });

  final String author;
  final String preview;
  final bool unread;
  final String? route;
}

class UpgradeNoteData {
  const UpgradeNoteData({
    required this.title,
    required this.priceLine,
    required this.description,
    required this.cta,
  });

  final String title;
  final String priceLine;
  final String description;
  final ActionModel cta;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.banner,
    required this.sprint,
    required this.tasks,
    required this.projects,
    required this.team,
    required this.messages,
    required this.upgrade,
  });

  final DashboardTaskBannerData banner;
  final SprintPanelData sprint;
  final List<StreetTaskItem> tasks;
  final List<ProjectMonogramData> projects;
  final List<TeamMemberData> team;
  final List<MessagePreviewData> messages;
  final UpgradeNoteData upgrade;
}
