import 'package:flutter/material.dart';

import '../../config/router/app_routes.dart';
import './mock_models.dart';

const UserContextData currentUser = UserContextData(
  name: 'Jesus Martin',
  email: 'jesus@atlasstudio.dev',
  role: 'Project Lead',
  tenant: 'Atlas Studio',
  plan: 'Growth tenant',
  initials: 'JM',
);

const List<String> onboardingSteps = <String>[
  'Empresa',
  'Plan',
  'Equipo',
  'Listo',
];

final DashboardSnapshot dashboardSnapshot = DashboardSnapshot(
  banner: DashboardTaskBannerData(
    eyebrow: 'HOY / TASKFLOWIA',
    title: 'TABLERO DE TAREAS',
    subtitle: 'Control total sobre entregas, tiempo y alcance.',
    taskCount: '18',
    cta: ActionModel(
      label: 'ABRIR TABLERO',
      icon: Icons.arrow_outward_rounded,
      route: AppRoutes.tasks,
    ),
  ),
  sprint: SprintPanelData(
    title: 'ESTADO DEL SPRINT',
    sprintLabel: 'SPRINT 04',
    percent: 72,
    completed: '22 COMPLETADAS',
    inProgress: '07 EN PROGRESO',
    pending: '05 POR HACER',
  ),
  tasks: <StreetTaskItem>[
    StreetTaskItem(
      title: 'CASOS EXTREMOS RBAC MULTI-INQUILINO',
      meta: 'Ana Ruiz / backend',
      counts: '50 / 30',
      due: '17.03.2026',
      statusLabel: 'EN PROGRESO',
      statusTone: AppTone.amber,
      route: AppRoutes.taskDetail('rbac-multiempresa'),
    ),
    StreetTaskItem(
      title: 'NORMALIZACIN INGESTA WEBHOOK',
      meta: 'Nora Diaz / integrations',
      counts: '24 / 12',
      due: '18.03.2026',
      statusLabel: 'POR HACER',
      statusTone: AppTone.slate,
      route: AppRoutes.taskDetail('ai-summary'),
    ),
    StreetTaskItem(
      title: 'ESTIMACIN VS PASE REAL HEADER',
      meta: 'Luis Vega / frontend',
      counts: '40 / 26',
      due: '19.03.2026',
      statusLabel: 'COMPLETADO',
      statusTone: AppTone.sky,
      route: AppRoutes.taskDetail('board-responsive'),
    ),
  ],
  projects: <ProjectMonogramData>[
    ProjectMonogramData(
      initials: 'PM',
      name: 'PLATAFORMA PM + IA',
      client: 'Atlas Client',
      dateLabel: '22.03.2026',
      route: AppRoutes.projectDetail('pm-ai-core'),
    ),
    ProjectMonogramData(
      initials: 'GB',
      name: 'GIT BRIDGE',
      client: 'Internal Lab',
      dateLabel: '26.03.2026',
      route: AppRoutes.projectDetail('git-bridge'),
    ),
    ProjectMonogramData(
      initials: 'MC',
      name: 'MOBILE COMPANION',
      client: 'North Studio',
      dateLabel: '02.04.2026',
      route: AppRoutes.projectDetail('mobile-companion'),
    ),
  ],
  team: <TeamMemberData>[
    TeamMemberData(initials: 'JM', name: 'Jesus Martin', role: 'lder de proyecto'),
    TeamMemberData(initials: 'AR', name: 'Ana Ruiz', role: 'backend'),
    TeamMemberData(initials: 'LV', name: 'Luis Vega', role: 'frontend'),
    TeamMemberData(initials: 'ND', name: 'Nora Diaz', role: 'integraciones'),
  ],
  messages: <MessagePreviewData>[
    MessagePreviewData(
      author: 'Ana Ruiz',
      preview: 'Se necesita una decisin sobre la poltica antes de conectar la API.',
      unread: true,
      route: AppRoutes.notifications,
    ),
    MessagePreviewData(
      author: 'Client Demo',
      preview: 'Por favor, manten la exportacin de facturas visible en la UI.',
      unread: false,
      route: AppRoutes.invoices,
    ),
    MessagePreviewData(
      author: 'Luis Vega',
      preview: 'El diseo del tablero est listo para compresin en tablet.',
      unread: false,
      route: AppRoutes.tasks,
    ),
  ],
  upgrade: UpgradeNoteData(
    title: 'ACTUALIZAR PLAN',
    priceLine: 'PRO / 24 EUR',
    description:
        'Desbloquea reportes avanzados, flujos de aprobacin y exportaciones.',
    cta: ActionModel(
      label: 'VER PLANES',
      icon: Icons.arrow_forward_rounded,
      route: AppRoutes.settingsCompany,
      isPrimary: false,
    ),
  ),
);

const List<NavDestination> appDestinations = <NavDestination>[
  NavDestination(
    label: 'Dashboard',
    route: AppRoutes.dashboard,
    hint: 'Pulso operativo',
    icon: Icons.space_dashboard_outlined,
    group: NavGroup.workspace,
    inBottomBar: true,
  ),
  NavDestination(
    label: 'Proyectos',
    route: AppRoutes.projects,
    hint: 'Portafolio y detalle',
    icon: Icons.layers_outlined,
    group: NavGroup.workspace,
    inBottomBar: true,
  ),
  NavDestination(
    label: 'Tareas',
    route: AppRoutes.tasks,
    hint: 'Board y backlog',
    icon: Icons.checklist_rtl_outlined,
    group: NavGroup.workspace,
    inBottomBar: true,
  ),
  NavDestination(
    label: 'Tiempo',
    route: AppRoutes.time,
    hint: 'Timer y partes',
    icon: Icons.timer_outlined,
    group: NavGroup.workspace,
    inBottomBar: true,
  ),
  NavDestination(
    label: 'Reportes',
    route: AppRoutes.reports,
    hint: 'Estimado vs real',
    icon: Icons.query_stats_outlined,
    group: NavGroup.workspace,
    inBottomBar: true,
  ),
  NavDestination(
    label: 'IA',
    route: AppRoutes.aiEstimate,
    hint: 'Estimacion y resumen',
    icon: Icons.auto_awesome_outlined,
    group: NavGroup.delivery,
  ),
  NavDestination(
    label: 'Integraciones',
    route: AppRoutes.integrations,
    hint: 'Git, calendar y push',
    icon: Icons.hub_outlined,
    group: NavGroup.delivery,
  ),
  NavDestination(
    label: 'Facturas',
    route: AppRoutes.invoices,
    hint: 'PDF e informes',
    icon: Icons.receipt_long_outlined,
    group: NavGroup.delivery,
  ),
  NavDestination(
    label: 'Notificaciones',
    route: AppRoutes.notifications,
    hint: 'Inbox y preferencias',
    icon: Icons.notifications_active_outlined,
    group: NavGroup.control,
  ),
  NavDestination(
    label: 'Ajustes',
    route: AppRoutes.settingsCompany,
    hint: 'Tenant, roles y seguridad',
    icon: Icons.settings_outlined,
    group: NavGroup.control,
  ),
  NavDestination(
    label: 'Interfaz',
    route: AppRoutes.settingsInterface,
    hint: 'Tema y cursor personalizado',
    icon: Icons.palette_outlined,
    group: NavGroup.control,
  ),
];

List<NavDestination> get bottomDestinations => appDestinations
    .where((NavDestination item) => item.inBottomBar)
    .toList(growable: false);

WorkspacePageData pageForRoute(String route) {
  switch (route) {
    case AppRoutes.dashboard:
      return WorkspacePageData(
        eyebrow: 'Pulse center',
        title: 'Vista ejecutiva del tenant',
        description:
            'Resumen del estado de proyectos, tiempo, desviacion y automatizaciones listas para futuros sprints.',
        heroLabel: 'Base visual inspirada en FD Project Management',
        primaryAction: const ActionModel(
          label: 'Crear proyecto',
          icon: Icons.add_business_rounded,
          route: AppRoutes.projectsNew,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver reportes',
          icon: Icons.insights_rounded,
          route: AppRoutes.reports,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Proyectos activos',
            value: '12',
            delta: '+3 este mes',
            footnote: '4 con desvio critico',
            icon: Icons.layers_rounded,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'Horas registradas',
            value: '428h',
            delta: '84% del presupuesto',
            footnote: 'Timer + manual mock',
            icon: Icons.timer_rounded,
            tone: AppTone.sky,
          ),
          StatMetric(
            title: 'Sprints a riesgo',
            value: '03',
            delta: '2 requieren rebalanceo',
            footnote: 'Alertas visuales listas',
            icon: Icons.warning_amber_rounded,
            tone: AppTone.amber,
          ),
          StatMetric(
            title: 'Workflows IA',
            value: '09',
            delta: '3 sugerencias nuevas',
            footnote: 'Sin conexion real todavia',
            icon: Icons.auto_awesome_rounded,
            tone: AppTone.coral,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Tenant health board',
            subtitle: 'Multiempresa, roles y reporting en un solo shell.',
            meta: '82% listo para backend',
            chipLabel: 'Estructura',
            icon: Icons.domain_verification_rounded,
            tone: AppTone.mint,
            route: AppRoutes.settingsCompany,
            actionLabel: 'Revisar tenant',
          ),
          CollectionItem(
            title: 'Proyecto SaaS PM + IA',
            subtitle:
                'Dashboard principal con flujo completo desde onboarding.',
            meta: 'Sprint 0 visual cerrado',
            chipLabel: 'Proyecto faro',
            icon: Icons.rocket_launch_rounded,
            tone: AppTone.sky,
            route: AppRoutes.projectDetail('pm-ai-core'),
            actionLabel: 'Abrir detalle',
          ),
          CollectionItem(
            title: 'Integraciones base',
            subtitle: 'GitHub, GitLab, Calendar y FCM visibles en UX.',
            meta: '4 conectores maquetados',
            chipLabel: 'Delivery',
            icon: Icons.hub_rounded,
            tone: AppTone.amber,
            route: AppRoutes.integrations,
            actionLabel: 'Entrar al hub',
          ),
        ],
        timeline: const <TimelineItem>[
          TimelineItem(
            title: 'Onboarding de empresa completado',
            when: 'Hoy 09:00',
            summary:
                'La demo puede arrancar desde login hasta dashboard sin backend.',
            icon: Icons.flag_circle_rounded,
            tone: AppTone.mint,
          ),
          TimelineItem(
            title: 'Resumen ejecutivo IA preparado',
            when: 'Hoy 10:20',
            summary:
                'La experiencia de IA ya tiene inputs, resultados y CTA mock.',
            icon: Icons.auto_graph_rounded,
            tone: AppTone.sky,
          ),
          TimelineItem(
            title: 'Bloque de facturacion maquetado',
            when: 'Hoy 11:40',
            summary: 'El flujo de generar factura y ver PDF queda visible.',
            icon: Icons.receipt_long_rounded,
            tone: AppTone.amber,
          ),
        ],
        tableColumns: const <String>[
          'Modulo',
          'Estado visual',
          'Siguiente conexion',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>[
              'Auth + onboarding',
              'Completo',
              'Sanctum + tenant bootstrap',
            ],
            route: AppRoutes.onboardingCompany,
          ),
          TableRowData(
            cells: <String>['Projects + tasks', 'Completo', 'CRUD Laravel v1'],
            route: AppRoutes.projects,
          ),
          TableRowData(
            cells: <String>['Tiempo', 'Completo', 'Timer y validaciones'],
            route: AppRoutes.time,
          ),
          TableRowData(
            cells: <String>['IA', 'Completo', 'Responses API + JSON schema'],
            route: AppRoutes.aiEstimate,
          ),
        ],
        insightTitle: 'Demo lista',
        insightValue: '11 modulos',
        insightBody:
            'Toda la app mantiene diseno, botones y flujo aunque la logica de negocio aun este mockeada.',
        showInsightPanel: true,
      );
    case AppRoutes.projects:
      return WorkspacePageData(
        eyebrow: 'Portfolio',
        title: 'Mapa de proyectos del tenant',
        description:
            'Lista principal, filtros, estados, accesos a miembros, hitos y detalle de proyecto.',
        heroLabel: 'Pipeline visual listo para CRUD y permisos',
        primaryAction: const ActionModel(
          label: 'Nuevo proyecto',
          icon: Icons.add_circle_outline_rounded,
          route: AppRoutes.projectsNew,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver tablero de tareas',
          icon: Icons.view_kanban_outlined,
          route: AppRoutes.tasks,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Activos',
            value: '08',
            delta: '3 enterprise',
            footnote: '2 con Git vinculado',
            icon: Icons.workspaces_outline,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'En discovery',
            value: '03',
            delta: '1 nuevo cliente',
            footnote: 'Backlog plantillas',
            icon: Icons.explore_outlined,
            tone: AppTone.sky,
          ),
          StatMetric(
            title: 'En riesgo',
            value: '02',
            delta: '+1 hoy',
            footnote: 'Presupuesto tensionado',
            icon: Icons.error_outline,
            tone: AppTone.coral,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Plataforma PM + IA',
            subtitle:
                'Proyecto principal de practicas con tenant multiempresa.',
            meta: '240h previstas',
            chipLabel: 'Activo',
            icon: Icons.space_dashboard_rounded,
            tone: AppTone.mint,
            route: AppRoutes.projectDetail('pm-ai-core'),
            actionLabel: 'Detalle',
          ),
          CollectionItem(
            title: 'App movil companion',
            subtitle: 'Shell movil, timer, push y tareas rapidas.',
            meta: '150h previstas',
            chipLabel: 'Discovery',
            icon: Icons.phone_iphone_rounded,
            tone: AppTone.sky,
            route: AppRoutes.projectDetail('mobile-companion'),
            actionLabel: 'Detalle',
          ),
          CollectionItem(
            title: 'Integracion Git enterprise',
            subtitle: 'OAuth, webhooks y normalizacion de eventos.',
            meta: '95h previstas',
            chipLabel: 'Riesgo',
            icon: Icons.merge_type_rounded,
            tone: AppTone.amber,
            route: AppRoutes.projectDetail('git-bridge'),
            actionLabel: 'Detalle',
          ),
        ],
        timeline: const <TimelineItem>[
          TimelineItem(
            title: 'Kickoff tenant Atlas Studio',
            when: 'Lunes',
            summary: 'Se activa plan Growth y onboarding de equipo inicial.',
            icon: Icons.groups_rounded,
            tone: AppTone.sky,
          ),
          TimelineItem(
            title: 'Reunion de estimacion',
            when: 'Martes',
            summary: 'El PM revisa alcance de IA, Git y facturacion.',
            icon: Icons.draw_rounded,
            tone: AppTone.amber,
          ),
          TimelineItem(
            title: 'Control semanal',
            when: 'Viernes',
            summary: 'Resumen ejecutivo programado para direccion.',
            icon: Icons.insights_rounded,
            tone: AppTone.mint,
          ),
        ],
        tableColumns: const <String>[
          'Proyecto',
          'Owner',
          'Estado',
          'Siguiente paso',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>[
              'Plataforma PM + IA',
              'Ana Ruiz',
              'Activo',
              'Abrir detalle',
            ],
            route: AppRoutes.projectDetail('pm-ai-core'),
          ),
          TableRowData(
            cells: <String>[
              'App movil companion',
              'Luis Vega',
              'Discovery',
              'Revisar hitos',
            ],
            route: AppRoutes.projectMilestones('mobile-companion'),
          ),
          TableRowData(
            cells: <String>[
              'Integracion Git enterprise',
              'Nora Diaz',
              'Riesgo',
              'Gestionar miembros',
            ],
            route: AppRoutes.projectMembers('git-bridge'),
          ),
        ],
      );
    case AppRoutes.projectsNew:
      return WorkspacePageData(
        eyebrow: 'Project wizard',
        title: 'Nuevo proyecto listo para demo',
        description:
            'Formulario visual con presupuesto, roles, fechas e integraciones preparadas para conectarse luego a Laravel.',
        heroLabel: 'Wizard estructural sin persistencia real',
        primaryAction: const ActionModel(
          label: 'Guardar borrador',
          icon: Icons.save_outlined,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a proyectos',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.projects,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Datos base',
            description: 'Nombre, cliente, estado, fechas y stack.',
            fields: <String>[
              'Nombre del proyecto',
              'Cliente',
              'Fecha inicio',
              'Fecha fin estimada',
            ],
          ),
          FormSectionData(
            title: 'Presupuesto',
            description: 'Horas, coste orientativo y visibilidad para cliente.',
            fields: <String>[
              'Horas estimadas',
              'Tarifa por hora',
              'Modo facturable',
              'Rango de desviacion',
            ],
            note: 'Se mostrara en reportes y facturacion.',
          ),
          FormSectionData(
            title: 'Equipo e integraciones',
            description:
                'Define roles iniciales y activadores de Git o calendario.',
            fields: <String>[
              'Project lead',
              'Miembros iniciales',
              'Proveedor Git',
              'Calendario destino',
            ],
          ),
        ],
        collectionTitle: 'Atajos del wizard',
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Invitar equipo',
            subtitle: 'Atajo al paso de miembros antes de publicar.',
            meta: '3 perfiles sugeridos',
            chipLabel: 'Roles',
            icon: Icons.group_add_rounded,
            tone: AppTone.sky,
            route: AppRoutes.projectMembers('draft-project'),
            actionLabel: 'Abrir panel',
          ),
          CollectionItem(
            title: 'Ver hitos sugeridos',
            subtitle: 'Plantilla de entregables iniciales del proyecto.',
            meta: '4 hitos base',
            chipLabel: 'Planning',
            icon: Icons.flag_circle_rounded,
            tone: AppTone.amber,
            route: AppRoutes.projectMilestones('draft-project'),
            actionLabel: 'Revisar hitos',
          ),
        ],
        insightTitle: 'Flujo visible',
        insightValue: '3 bloques',
        insightBody:
            'El usuario puede recorrer todo el alta de proyecto aunque todavia no exista guardado real.',
        showInsightPanel: true,
      );
    case AppRoutes.tasks:
      return WorkspacePageData(
        eyebrow: 'Delivery board',
        title: 'Board y backlog de tareas',
        description:
            'Vista operativa para asignacion, prioridad, comentarios y detalle de tarea con estructura lista.',
        heroLabel: 'Kanban mock con detalle navegable',
        primaryAction: const ActionModel(
          label: 'Nueva tarea',
          icon: Icons.post_add_rounded,
          route: AppRoutes.tasksNew,
        ),
        secondaryAction: const ActionModel(
          label: 'Ir al timer',
          icon: Icons.timer_outlined,
          route: AppRoutes.time,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Backlog total',
            value: '34',
            delta: '12 esta semana',
            footnote: 'Incluye subtareas mock',
            icon: Icons.list_alt_rounded,
            tone: AppTone.sky,
          ),
          StatMetric(
            title: 'En curso',
            value: '09',
            delta: '3 bloqueadas',
            footnote: 'Con vista board y lista',
            icon: Icons.pending_actions_rounded,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'Comentarios',
            value: '57',
            delta: '18 sin leer',
            footnote: 'Panel lateral preparado',
            icon: Icons.forum_outlined,
            tone: AppTone.amber,
          ),
        ],
        lanes: const <BoardLaneData>[
          BoardLaneData(
            title: 'Backlog',
            count: '12',
            tone: AppTone.slate,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Modelo tenant aware',
                owner: 'Ana',
                due: 'Hoy',
                tag: 'Backend',
                tone: AppTone.slate,
              ),
              BoardCardData(
                title: 'Dashboard overview cards',
                owner: 'Luis',
                due: 'Jue',
                tag: 'UI',
                tone: AppTone.sky,
              ),
            ],
          ),
          BoardLaneData(
            title: 'En curso',
            count: '9',
            tone: AppTone.mint,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Flujo login + onboarding',
                owner: 'Nora',
                due: 'Hoy',
                tag: 'Auth',
                tone: AppTone.mint,
              ),
              BoardCardData(
                title: 'Timer hub responsive',
                owner: 'Mario',
                due: 'Vie',
                tag: 'Tiempo',
                tone: AppTone.mint,
              ),
            ],
          ),
          BoardLaneData(
            title: 'Revision',
            count: '5',
            tone: AppTone.amber,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Conector GitHub mock',
                owner: 'Eva',
                due: 'Manana',
                tag: 'Integracion',
                tone: AppTone.amber,
              ),
            ],
          ),
          BoardLaneData(
            title: 'Done',
            count: '8',
            tone: AppTone.sky,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Sidebar shell',
                owner: 'Jesus',
                due: 'Hecho',
                tag: 'Core',
                tone: AppTone.sky,
              ),
            ],
          ),
        ],
        tableColumns: const <String>[
          'Tarea',
          'Asignado',
          'Prioridad',
          'Detalle',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['RBAC multiempresa', 'Ana', 'Alta', 'Abrir'],
            route: AppRoutes.taskDetail('rbac-multiempresa'),
          ),
          TableRowData(
            cells: <String>['Board responsive', 'Luis', 'Media', 'Abrir'],
            route: AppRoutes.taskDetail('board-responsive'),
          ),
          TableRowData(
            cells: <String>['Resumen IA', 'Nora', 'Alta', 'Abrir'],
            route: AppRoutes.taskDetail('ai-summary'),
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Vista detalle',
            subtitle: 'Comentarios, adjuntos y dependencias ya visibles.',
            meta: 'Panel lateral listo',
            chipLabel: 'Task detail',
            icon: Icons.description_outlined,
            tone: AppTone.mint,
            route: AppRoutes.taskDetail('rbac-multiempresa'),
            actionLabel: 'Abrir tarea',
          ),
          CollectionItem(
            title: 'Carga por sprint',
            subtitle: 'Tarjetas listas para conectar con reglas de capacidad.',
            meta: '2 equipos simulados',
            chipLabel: 'Capacity',
            icon: Icons.groups_2_outlined,
            tone: AppTone.sky,
            route: AppRoutes.reportsCapacity,
            actionLabel: 'Ver carga',
          ),
        ],
      );
    case AppRoutes.tasksNew:
      return WorkspacePageData(
        eyebrow: 'Task composer',
        title: 'Crear tarea y subtareas',
        description:
            'Formulario de UI para prioridad, asignacion, estimacion, dependencias y comentarios iniciales.',
        heroLabel: 'Estructura preparada para validaciones futuras',
        primaryAction: const ActionModel(
          label: 'Guardar tarea',
          icon: Icons.task_alt_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al board',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.tasks,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Contexto',
            description: 'Proyecto, titulo y descripcion funcional.',
            fields: <String>[
              'Proyecto',
              'Titulo de tarea',
              'Descripcion',
              'Etiquetas',
            ],
          ),
          FormSectionData(
            title: 'Planificacion',
            description: 'Estimacion, prioridad, dependencias y fecha.',
            fields: <String>[
              'Estimacion en horas',
              'Prioridad',
              'Fecha limite',
              'Dependencia',
            ],
          ),
          FormSectionData(
            title: 'Asignacion',
            description: 'Responsable, seguidores y checklist inicial.',
            fields: <String>[
              'Asignado',
              'Stakeholders',
              'Checklist',
              'Canal de notificacion',
            ],
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Generar WBS con IA',
            subtitle: 'Atajo futuro para desglosar tareas automaticamente.',
            meta: 'Flujo maquetado',
            chipLabel: 'IA',
            icon: Icons.auto_awesome_motion_rounded,
            tone: AppTone.amber,
            route: AppRoutes.aiPlan,
            actionLabel: 'Abrir IA',
          ),
        ],
      );
    case AppRoutes.time:
      return WorkspacePageData(
        eyebrow: 'Time control',
        title: 'Hub de tiempo y productividad',
        description:
            'Pantalla de timer, registros manuales, resumen por proyecto y alertas de solape.',
        heroLabel: 'Timer visual preparado para persistencia futura',
        primaryAction: const ActionModel(
          label: 'Iniciar timer',
          icon: Icons.play_arrow_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver partes',
          icon: Icons.schedule_rounded,
          route: AppRoutes.timeEntries,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Hoy',
            value: '06:24h',
            delta: '2 entradas activas',
            footnote: 'Sincronizable con tareas',
            icon: Icons.today_rounded,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'Semana',
            value: '29:10h',
            delta: '4h por imputar',
            footnote: 'Cierre semanal listo',
            icon: Icons.calendar_view_week_rounded,
            tone: AppTone.sky,
          ),
          StatMetric(
            title: 'Anomalias',
            value: '02',
            delta: '1 solape detectado',
            footnote: 'RNF preparado',
            icon: Icons.rule_folder_outlined,
            tone: AppTone.amber,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Entrada manual',
            subtitle: 'Formulario mock para registrar horas por tarea.',
            meta: 'Validaciones visuales',
            chipLabel: 'Manual',
            icon: Icons.edit_calendar_outlined,
            tone: AppTone.sky,
            route: AppRoutes.timeEntries,
            actionLabel: 'Registrar horas',
          ),
          CollectionItem(
            title: 'Cierre semanal',
            subtitle: 'Vista para revisar, aprobar y comentar horas.',
            meta: 'Estado pending',
            chipLabel: 'Weekly review',
            icon: Icons.fact_check_outlined,
            tone: AppTone.amber,
            route: AppRoutes.timeWeekly,
            actionLabel: 'Abrir cierre',
          ),
        ],
        tableColumns: const <String>['Tarea', 'Fecha', 'Minutos', 'Accion'],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['Shell responsive', 'Hoy', '95', 'Editar'],
            route: AppRoutes.timeEntries,
          ),
          TableRowData(
            cells: <String>['Integracion calendar', 'Ayer', '70', 'Editar'],
            route: AppRoutes.timeEntries,
          ),
          TableRowData(
            cells: <String>['Resumen IA', 'Ayer', '50', 'Editar'],
            route: AppRoutes.timeEntries,
          ),
        ],
      );
    case AppRoutes.timeEntries:
      return WorkspacePageData(
        eyebrow: 'Entries ledger',
        title: 'Parte diario y entradas manuales',
        description:
            'Tabla de imputaciones lista para filtros, exportaciones y aprobacion posterior.',
        heroLabel: 'Ledger visual preparado para paginacion',
        primaryAction: const ActionModel(
          label: 'Nueva entrada',
          icon: Icons.add_alarm_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al hub',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.time,
          isPrimary: false,
        ),
        tableColumns: const <String>[
          'Proyecto',
          'Tarea',
          'Usuario',
          'Minutos',
          'Estado',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['PM + IA', 'Dashboard', 'Jesus', '120', 'Enviado'],
            route: AppRoutes.timeWeekly,
          ),
          TableRowData(
            cells: <String>[
              'Git bridge',
              'Webhook parser',
              'Ana',
              '80',
              'Borrador',
            ],
            route: AppRoutes.timeWeekly,
          ),
          TableRowData(
            cells: <String>[
              'Mobile companion',
              'Push settings',
              'Luis',
              '65',
              'Enviado',
            ],
            route: AppRoutes.timeWeekly,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Export CSV',
            subtitle: 'Boton visible para siguiente sprint.',
            meta: 'Accion mock',
            chipLabel: 'Export',
            icon: Icons.file_download_outlined,
            tone: AppTone.mint,
          ),
          CollectionItem(
            title: 'Reglas de cierre',
            subtitle: 'Panel listo para bloqueos por semana o tenant.',
            meta: 'Configurable',
            chipLabel: 'Policy',
            icon: Icons.gpp_good_outlined,
            tone: AppTone.sky,
            route: AppRoutes.settingsSecurity,
            actionLabel: 'Ver politica',
          ),
        ],
      );
    case AppRoutes.timeWeekly:
      return WorkspacePageData(
        eyebrow: 'Weekly review',
        title: 'Cierre semanal de horas',
        description:
            'Resumen de la semana, observaciones y estado de aprobacion future-ready.',
        heroLabel: 'Cierre operativo para PM o admin',
        primaryAction: const ActionModel(
          label: 'Enviar para revision',
          icon: Icons.send_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a entradas',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.timeEntries,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Horas semana',
            value: '39:20h',
            delta: 'Objetivo 40h',
            footnote: '1h pendiente',
            icon: Icons.schedule_send_rounded,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'Proyectos tocados',
            value: '04',
            delta: 'Mayor foco en PM + IA',
            footnote: 'Distribucion lista',
            icon: Icons.account_tree_outlined,
            tone: AppTone.sky,
          ),
        ],
        timeline: const <TimelineItem>[
          TimelineItem(
            title: 'Bloqueo de viernes',
            when: '18:00',
            summary: 'El tenant cierra cargas y activa digest de revision.',
            icon: Icons.lock_clock_rounded,
            tone: AppTone.amber,
          ),
          TimelineItem(
            title: 'Comentario de PM',
            when: '18:15',
            summary: 'Notas de calidad y riesgo en dos tareas.',
            icon: Icons.mode_comment_outlined,
            tone: AppTone.sky,
          ),
        ],
      );
    case AppRoutes.reports:
      return WorkspacePageData(
        eyebrow: 'Reporting hub',
        title: 'Reportes ejecutivos y control operativo',
        description:
            'Bloques principales de estimado vs real, eficiencia, capacidad y desviaciones por proyecto.',
        heroLabel: 'Dashboards listos para datos reales',
        primaryAction: const ActionModel(
          label: 'Ver estimado vs real',
          icon: Icons.stacked_line_chart_rounded,
          route: AppRoutes.reportsEstimate,
        ),
        secondaryAction: const ActionModel(
          label: 'Capacidad del equipo',
          icon: Icons.groups_outlined,
          route: AppRoutes.reportsCapacity,
          isPrimary: false,
        ),
        metrics: const <StatMetric>[
          StatMetric(
            title: 'Budget used',
            value: '41%',
            delta: '+7% semanal',
            footnote: 'Sobre 240h contratadas',
            icon: Icons.pie_chart_outline_rounded,
            tone: AppTone.mint,
          ),
          StatMetric(
            title: 'Tasks fuera de plan',
            value: '05',
            delta: '2 nuevas',
            footnote: 'Severidad media',
            icon: Icons.signal_cellular_alt_rounded,
            tone: AppTone.amber,
          ),
          StatMetric(
            title: 'Equipos saturados',
            value: '01',
            delta: 'Frontend web',
            footnote: 'Redistribucion sugerida',
            icon: Icons.group_work_outlined,
            tone: AppTone.coral,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Estimado vs real',
            subtitle: 'Comparativas por proyecto, tarea y sprint.',
            meta: 'Grafica mock activa',
            chipLabel: 'Core KPI',
            icon: Icons.query_stats_rounded,
            tone: AppTone.mint,
            route: AppRoutes.reportsEstimate,
            actionLabel: 'Abrir grafica',
          ),
          CollectionItem(
            title: 'Capacidad',
            subtitle: 'Vista de carga por miembro y sprint.',
            meta: 'Heatmap placeholder',
            chipLabel: 'Team load',
            icon: Icons.view_timeline_outlined,
            tone: AppTone.sky,
            route: AppRoutes.reportsCapacity,
            actionLabel: 'Abrir capacidad',
          ),
        ],
      );
    case AppRoutes.reportsEstimate:
      return WorkspacePageData(
        eyebrow: 'KPI estimate',
        title: 'Estimado vs real por proyecto',
        description:
            'Comparativa visual pensada para detectar overruns antes de cerrar la semana.',
        heroLabel: 'Metrica estrella del MVP',
        primaryAction: const ActionModel(
          label: 'Exportar CSV',
          icon: Icons.file_download_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al hub',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.reports,
          isPrimary: false,
        ),
        tableColumns: const <String>['Tarea', 'Estimado', 'Real', 'Desvio'],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['RBAC multiempresa', '10h', '16h', '+60%'],
            route: AppRoutes.taskDetail('rbac-multiempresa'),
          ),
          TableRowData(
            cells: <String>['Dashboard overview', '12h', '9h', '-25%'],
            route: AppRoutes.taskDetail('board-responsive'),
          ),
          TableRowData(
            cells: <String>['AI summary', '6h', '8h', '+33%'],
            route: AppRoutes.taskDetail('ai-summary'),
          ),
        ],
        timeline: const <TimelineItem>[
          TimelineItem(
            title: 'Alerta de desviacion',
            when: 'Hoy',
            summary: 'Tarea de RBAC supera el umbral P90.',
            icon: Icons.notification_important_outlined,
            tone: AppTone.coral,
          ),
          TimelineItem(
            title: 'Digest semanal',
            when: 'Viernes',
            summary: 'El resumen ejecutivo se alimentara desde este bloque.',
            icon: Icons.feed_outlined,
            tone: AppTone.mint,
          ),
        ],
      );
    case AppRoutes.reportsCapacity:
      return WorkspacePageData(
        eyebrow: 'Team load',
        title: 'Capacidad, carga y equilibrio del equipo',
        description:
            'Vista preparada para mostrar disponibilidad por sprint, rol o proyecto.',
        heroLabel: 'Capacity planning listo para reglas',
        primaryAction: const ActionModel(
          label: 'Reasignar carga',
          icon: Icons.swap_horiz_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Ir a tareas',
          icon: Icons.task_outlined,
          route: AppRoutes.tasks,
          isPrimary: false,
        ),
        tableColumns: const <String>[
          'Miembro',
          'Capacidad',
          'Asignado',
          'Estado',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['Jesus', '40h', '34h', 'Sano'],
            route: AppRoutes.profile,
          ),
          TableRowData(
            cells: <String>['Ana', '40h', '43h', 'Sobrecarga'],
            route: AppRoutes.profile,
          ),
          TableRowData(
            cells: <String>['Luis', '35h', '28h', 'Disponible'],
            route: AppRoutes.profile,
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Heatmap sprint',
            subtitle: 'Seccion visual para picos y valles de esfuerzo.',
            meta: 'Matriz mock',
            chipLabel: 'Heatmap',
            icon: Icons.grid_view_rounded,
            tone: AppTone.sky,
          ),
        ],
      );
    case AppRoutes.aiEstimate:
      return WorkspacePageData(
        eyebrow: 'AI estimate',
        title: 'Estimacion asistida por IA',
        description:
            'Pantalla preparada para enviar contexto y recibir P50, P90, riesgos y pasos sugeridos.',
        heroLabel: 'Responses API + Structured Outputs',
        primaryAction: const ActionModel(
          label: 'Generar estimacion',
          icon: Icons.auto_awesome_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Planificar WBS',
          icon: Icons.schema_rounded,
          route: AppRoutes.aiPlan,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Contexto de tarea',
            description:
                'Titulo, stack, experiencia del equipo y restricciones.',
            fields: <String>[
              'Titulo',
              'Descripcion',
              'Tecnologias',
              'Experiencia del equipo',
            ],
          ),
          FormSectionData(
            title: 'Salida esperada',
            description: 'Define si quieres horas, riesgos, supuestos o pasos.',
            fields: <String>['P50', 'P90', 'Riesgos', 'Pasos recomendados'],
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Respuesta estructurada',
            subtitle: 'Tarjeta mock con JSON validable por esquema.',
            meta: '{ p50_hours: 12 }',
            chipLabel: 'Schema',
            icon: Icons.data_object_rounded,
            tone: AppTone.mint,
          ),
          CollectionItem(
            title: 'Historial de prompts',
            subtitle: 'Preparado para auditoria y reproducibilidad.',
            meta: 'Modelo: gpt-5.x',
            chipLabel: 'Trace',
            icon: Icons.history_rounded,
            tone: AppTone.sky,
          ),
        ],
      );
    case AppRoutes.aiPlan:
      return WorkspacePageData(
        eyebrow: 'AI planner',
        title: 'Generador de WBS y dependencias',
        description:
            'Experiencia visual para transformar un objetivo en tareas, subtareas y dependencias.',
        heroLabel: 'WBS mock listo para persistir en tareas',
        primaryAction: const ActionModel(
          label: 'Generar plan',
          icon: Icons.account_tree_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a estimacion',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.aiEstimate,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Objetivo',
            description: 'Explica el modulo, alcance y restricciones.',
            fields: <String>[
              'Objetivo',
              'Contexto',
              'Restricciones',
              'Entrega deseada',
            ],
          ),
        ],
        lanes: const <BoardLaneData>[
          BoardLaneData(
            title: 'Analisis',
            count: '3',
            tone: AppTone.sky,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Desglosar auth',
                owner: 'IA',
                due: 'P50 4h',
                tag: 'WBS',
                tone: AppTone.sky,
              ),
            ],
          ),
          BoardLaneData(
            title: 'Build',
            count: '4',
            tone: AppTone.mint,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Crear endpoints',
                owner: 'IA',
                due: 'P50 8h',
                tag: 'API',
                tone: AppTone.mint,
              ),
            ],
          ),
          BoardLaneData(
            title: 'QA',
            count: '2',
            tone: AppTone.amber,
            cards: <BoardCardData>[
              BoardCardData(
                title: 'Cobertura HTTP',
                owner: 'IA',
                due: 'P50 3h',
                tag: 'Tests',
                tone: AppTone.amber,
              ),
            ],
          ),
        ],
      );
    case AppRoutes.aiSummary:
      return WorkspacePageData(
        eyebrow: 'Executive digest',
        title: 'Resumen ejecutivo para direccion o cliente',
        description:
            'Vista disenada para weekly digest, riesgos, hitos y acciones recomendadas.',
        heroLabel: 'Resumen listo para compartir en web y movil',
        primaryAction: const ActionModel(
          label: 'Generar resumen',
          icon: Icons.summarize_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver reportes',
          icon: Icons.analytics_outlined,
          route: AppRoutes.reportsEstimate,
          isPrimary: false,
        ),
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Top riesgos',
            subtitle: 'RBAC, webhooks y timing de entregas.',
            meta: '3 riesgos prioritarios',
            chipLabel: 'Risk',
            icon: Icons.warning_rounded,
            tone: AppTone.coral,
          ),
          CollectionItem(
            title: 'Proximos hitos',
            subtitle: 'Sprint D, GitHub basic y facturacion PDF.',
            meta: '3 hitos',
            chipLabel: 'Roadmap',
            icon: Icons.rocket_launch_outlined,
            tone: AppTone.mint,
          ),
        ],
        timeline: const <TimelineItem>[
          TimelineItem(
            title: 'Digest enviado',
            when: 'Viernes 18:00',
            summary: 'El resumen se prepara para email, push o inbox.',
            icon: Icons.mark_email_read_outlined,
            tone: AppTone.sky,
          ),
        ],
      );
    case AppRoutes.integrations:
      return WorkspacePageData(
        eyebrow: 'Connections hub',
        title: 'Integraciones del tenant',
        description:
            'Centro visual para GitHub, GitLab, Google Calendar y notificaciones push.',
        heroLabel: 'Todos los conectores visibles antes de activar APIs reales',
        primaryAction: const ActionModel(
          label: 'Git y webhooks',
          icon: Icons.merge_type_rounded,
          route: AppRoutes.integrationsGit,
        ),
        secondaryAction: const ActionModel(
          label: 'Calendario',
          icon: Icons.calendar_today_rounded,
          route: AppRoutes.integrationsCalendar,
          isPrimary: false,
        ),
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Git providers',
            subtitle: 'OAuth, repos vinculados, webhooks e ingest.',
            meta: 'GitHub + GitLab',
            chipLabel: 'Code sync',
            icon: Icons.device_hub_rounded,
            tone: AppTone.mint,
            route: AppRoutes.integrationsGit,
            actionLabel: 'Configurar',
          ),
          CollectionItem(
            title: 'Google Calendar',
            subtitle: 'Export de hitos, deadlines y eventos de sprint.',
            meta: 'events.insert mock',
            chipLabel: 'Calendar',
            icon: Icons.event_available_outlined,
            tone: AppTone.sky,
            route: AppRoutes.integrationsCalendar,
            actionLabel: 'Abrir setup',
          ),
          CollectionItem(
            title: 'Push y digest',
            subtitle: 'FCM y preferencias por canal.',
            meta: 'HTTP v1 preparado',
            chipLabel: 'Notifications',
            icon: Icons.notifications_active_rounded,
            tone: AppTone.amber,
            route: AppRoutes.integrationsNotifications,
            actionLabel: 'Ver canales',
          ),
        ],
      );
    case AppRoutes.integrationsGit:
      return WorkspacePageData(
        eyebrow: 'Git sync',
        title: 'Conexion GitHub y GitLab',
        description:
            'Vista de OAuth, repos, permisos, webhooks y actividad enlazada a tareas internas.',
        heroLabel: 'Integracion realista orientada a trazabilidad',
        primaryAction: const ActionModel(
          label: 'Conectar proveedor',
          icon: Icons.link_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al hub',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.integrations,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Proveedor',
            description: 'Selecciona GitHub o GitLab y permisos necesarios.',
            fields: <String>[
              'Proveedor',
              'Workspace/Org',
              'Permisos',
              'Modo de autenticacion',
            ],
          ),
          FormSectionData(
            title: 'Webhook receiver',
            description:
                'Configura endpoint, firma y eventos de sincronizacion.',
            fields: <String>[
              'Endpoint',
              'Secret',
              'Eventos push/PR/issues',
              'Modo de reintento',
            ],
          ),
        ],
        tableColumns: const <String>[
          'Repositorio',
          'Proyecto',
          'Estado',
          'Webhook',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['atlas/pm-ai', 'PM + IA', 'Conectado', 'Activo'],
            route: AppRoutes.projectDetail('pm-ai-core'),
          ),
          TableRowData(
            cells: <String>['atlas/mobile', 'Companion', 'Pendiente', 'Draft'],
            route: AppRoutes.projectDetail('mobile-companion'),
          ),
        ],
      );
    case AppRoutes.integrationsCalendar:
      return WorkspacePageData(
        eyebrow: 'Calendar sync',
        title: 'Sincronizacion con Google Calendar',
        description:
            'Configuracion visual para calendario, hitos, eventos de sprint y deadlines.',
        heroLabel: 'Calendario listo para events.insert',
        primaryAction: const ActionModel(
          label: 'Conectar calendar',
          icon: Icons.event_repeat_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al hub',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.integrations,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Destino',
            description: 'Selecciona calendarId y visibilidad.',
            fields: <String>[
              'Calendar ID',
              'Zona horaria',
              'Visibilidad',
              'Color de eventos',
            ],
          ),
          FormSectionData(
            title: 'Que exportar',
            description: 'Hitos, deadlines, revisiones o demos.',
            fields: <String>['Hitos', 'Deadlines', 'Demos', 'Recordatorios'],
          ),
        ],
      );
    case AppRoutes.integrationsNotifications:
      return WorkspacePageData(
        eyebrow: 'Push channel',
        title: 'Push, inbox y digests',
        description:
            'Centro de notificaciones multicanal listo para FCM e inbox in-app.',
        heroLabel: 'Canales y preferencias visibles',
        primaryAction: const ActionModel(
          label: 'Configurar canal',
          icon: Icons.campaign_outlined,
        ),
        secondaryAction: const ActionModel(
          label: 'Preferencias',
          icon: Icons.tune_rounded,
          route: AppRoutes.notificationPreferences,
          isPrimary: false,
        ),
        tableColumns: const <String>['Evento', 'Canal', 'Estado', 'Prioridad'],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>[
              'Asignacion de tarea',
              'Push + inbox',
              'Activo',
              'Alta',
            ],
            route: AppRoutes.notificationPreferences,
          ),
          TableRowData(
            cells: <String>['Comentario', 'Inbox', 'Activo', 'Media'],
            route: AppRoutes.notificationPreferences,
          ),
          TableRowData(
            cells: <String>[
              'Desviacion de estimacion',
              'Digest',
              'Activo',
              'Alta',
            ],
            route: AppRoutes.notificationPreferences,
          ),
        ],
      );
    case AppRoutes.invoices:
      return WorkspacePageData(
        eyebrow: 'Billing',
        title: 'Facturas e informes PDF',
        description:
            'Modulo visual para generar factura por periodo y revisar desglose por proyecto o cliente.',
        heroLabel: 'Facturacion lista para Dompdf despues',
        primaryAction: const ActionModel(
          label: 'Generar factura',
          icon: Icons.note_add_rounded,
          route: AppRoutes.invoicesGenerate,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver reporte de horas',
          icon: Icons.bar_chart_rounded,
          route: AppRoutes.reportsEstimate,
          isPrimary: false,
        ),
        tableColumns: const <String>['Factura', 'Periodo', 'Cliente', 'Estado'],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>[
              'FAC-2026-001',
              '01-15 mar',
              'Atlas Client',
              'Draft',
            ],
            route: AppRoutes.invoiceDetail('fac-2026-001'),
          ),
          TableRowData(
            cells: <String>[
              'FAC-2026-002',
              '16-31 mar',
              'Studio North',
              'Ready',
            ],
            route: AppRoutes.invoiceDetail('fac-2026-002'),
          ),
        ],
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Preview PDF',
            subtitle: 'Marco visual para ver factura antes de descargar.',
            meta: 'Layout preparado',
            chipLabel: 'PDF',
            icon: Icons.picture_as_pdf_outlined,
            tone: AppTone.coral,
            route: AppRoutes.invoiceDetail('fac-2026-001'),
            actionLabel: 'Abrir preview',
          ),
        ],
      );
    case AppRoutes.invoicesGenerate:
      return WorkspacePageData(
        eyebrow: 'Invoice wizard',
        title: 'Generar factura por periodo',
        description:
            'Formulario estructural para cliente, periodo, tarifa, filtros y branding.',
        heroLabel: 'Wizard mock para billing y reporting',
        primaryAction: const ActionModel(
          label: 'Generar preview',
          icon: Icons.preview_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a facturas',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.invoices,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Periodo y cliente',
            description: 'Selecciona proyecto, cliente y rango.',
            fields: <String>[
              'Proyecto',
              'Cliente',
              'Fecha inicio',
              'Fecha fin',
            ],
          ),
          FormSectionData(
            title: 'Tarifa y branding',
            description: 'Controla lineas, descuentos y estilo visual.',
            fields: <String>[
              'Tarifa por hora',
              'Descuento',
              'Marca del tenant',
              'Notas finales',
            ],
          ),
        ],
      );
    case AppRoutes.notifications:
      return WorkspacePageData(
        eyebrow: 'Inbox',
        title: 'Centro de notificaciones',
        description:
            'Feed principal de asignaciones, comentarios, riesgos y alertas del sistema.',
        heroLabel: 'Inbox unificado preparado para eventos reales',
        primaryAction: const ActionModel(
          label: 'Marcar todo como leido',
          icon: Icons.done_all_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Preferencias',
          icon: Icons.settings_input_antenna_rounded,
          route: AppRoutes.notificationPreferences,
          isPrimary: false,
        ),
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Nueva asignacion en PM + IA',
            subtitle: 'Tu tarea Dashboard overview necesita revision.',
            meta: 'Hace 12 min',
            chipLabel: 'Asignacion',
            icon: Icons.assignment_ind_outlined,
            tone: AppTone.mint,
            route: AppRoutes.taskDetail('board-responsive'),
            actionLabel: 'Abrir tarea',
          ),
          CollectionItem(
            title: 'Comentario de cliente',
            subtitle: 'Se solicita PDF con branding personalizado.',
            meta: 'Hace 40 min',
            chipLabel: 'Comentario',
            icon: Icons.chat_bubble_outline_rounded,
            tone: AppTone.sky,
            route: AppRoutes.invoiceDetail('fac-2026-001'),
            actionLabel: 'Ver factura',
          ),
          CollectionItem(
            title: 'Desviacion detectada',
            subtitle: 'RBAC supera el tiempo previsto para el sprint.',
            meta: 'Hace 1h',
            chipLabel: 'Alerta',
            icon: Icons.crisis_alert_outlined,
            tone: AppTone.coral,
            route: AppRoutes.reportsEstimate,
            actionLabel: 'Revisar KPI',
          ),
        ],
      );
    case AppRoutes.notificationPreferences:
      return WorkspacePageData(
        eyebrow: 'Channel rules',
        title: 'Preferencias de notificacion',
        description:
            'Pantalla estructural para definir canales, digests y reglas por evento.',
        heroLabel: 'Preferencias mock por tenant y usuario',
        primaryAction: const ActionModel(
          label: 'Guardar preferencias',
          icon: Icons.save_as_outlined,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al inbox',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.notifications,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Canales',
            description: 'Activa inbox, push o digest.',
            fields: <String>[
              'Inbox',
              'Push',
              'Digest diario',
              'Digest semanal',
            ],
          ),
          FormSectionData(
            title: 'Eventos',
            description: 'Define que cambios disparan cada canal.',
            fields: <String>[
              'Asignacion',
              'Comentario',
              'Vencimiento',
              'Desviacion',
            ],
          ),
        ],
      );
    case AppRoutes.settingsCompany:
      return WorkspacePageData(
        eyebrow: 'Tenant admin',
        title: 'Ajustes de empresa y workspace',
        description:
            'Base para branding, usuarios, plan, estado del tenant y configuraciones globales.',
        heroLabel: 'Admin shell listo para multiempresa',
        primaryAction: const ActionModel(
          label: 'Usuarios y roles',
          icon: Icons.admin_panel_settings_outlined,
          route: AppRoutes.settingsUsersRoles,
        ),
        secondaryAction: const ActionModel(
          label: 'Branding',
          icon: Icons.palette_outlined,
          route: AppRoutes.settingsBranding,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Empresa',
            description: 'Datos principales del tenant.',
            fields: <String>['Nombre empresa', 'Subdominio', 'Plan', 'Estado'],
          ),
          FormSectionData(
            title: 'Operacion',
            description: 'Reglas generales y defaults.',
            fields: <String>[
              'Zona horaria',
              'Moneda',
              'Semana laboral',
              'Politica de cierres',
            ],
          ),
        ],
      );
    case AppRoutes.settingsUsersRoles:
      return WorkspacePageData(
        eyebrow: 'Access control',
        title: 'Usuarios, roles y permisos',
        description: 'UI preparada para RBAC por tenant y por proyecto.',
        heroLabel: 'Control de acceso listo para policies',
        primaryAction: const ActionModel(
          label: 'Invitar usuario',
          icon: Icons.person_add_alt_1_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a empresa',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.settingsCompany,
          isPrimary: false,
        ),
        tableColumns: const <String>[
          'Usuario',
          'Rol tenant',
          'Rol proyecto',
          'Estado',
        ],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['Jesus Martin', 'Admin empresa', 'PM', 'Activo'],
            route: AppRoutes.profile,
          ),
          TableRowData(
            cells: <String>['Ana Ruiz', 'Miembro', 'Backend', 'Activo'],
            route: AppRoutes.profile,
          ),
          TableRowData(
            cells: <String>[
              'Cliente Demo',
              'Cliente lectura',
              'Viewer',
              'Invitado',
            ],
            route: AppRoutes.profile,
          ),
        ],
      );
    case AppRoutes.settingsBranding:
      return WorkspacePageData(
        eyebrow: 'Brand system',
        title: 'Branding del tenant',
        description:
            'Pantalla para logo, tonos, PDF, emails y apariencia del workspace.',
        heroLabel: 'Branding listo para white label futuro',
        primaryAction: const ActionModel(
          label: 'Guardar branding',
          icon: Icons.color_lens_outlined,
        ),
        secondaryAction: const ActionModel(
          label: 'Seguridad',
          icon: Icons.shield_outlined,
          route: AppRoutes.settingsSecurity,
          isPrimary: false,
        ),
        formSections: const <FormSectionData>[
          FormSectionData(
            title: 'Identidad',
            description: 'Logo, nombre publico y claim.',
            fields: <String>[
              'Logo',
              'Nombre publico',
              'Color primario',
              'Color acento',
            ],
          ),
          FormSectionData(
            title: 'Salidas de marca',
            description: 'Aplicacin de marca en PDF y notificaciones.',
            fields: <String>[
              'Plantilla PDF',
              'Firma email',
              'Header login',
              'Footer reportes',
            ],
          ),
        ],
      );
    case AppRoutes.settingsInterface:
      return WorkspacePageData(
        eyebrow: 'Personalizacin',
        title: 'Preferencias de Interfaz',
        description:
            'Ajusta la apariencia del sistema y el comportamiento del cursor para tu sesin.',
        heroLabel: 'Configuracin visual universal',
        primaryAction: const ActionModel(
          label: 'Guardar cambios',
          icon: Icons.check_circle_outline_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver al perfil',
          icon: Icons.person_outline_rounded,
          route: AppRoutes.profile,
          isPrimary: false,
        ),
        specialPanels: const <WorkspaceSpecialPanelData>[
          WorkspaceSpecialPanelData(
            type: WorkspaceSpecialPanelType.themeModeControl,
            title: 'Modo de interfaz',
            description:
                'Controla la apariencia global del workspace en claro, oscuro o siguiendo el sistema.',
          ),
        ],
      );
    case AppRoutes.settingsSecurity:
      return WorkspacePageData(
        eyebrow: 'Security posture',
        title: 'Seguridad, sesiones y polticas',
        description:
            'Capa visual para reglas de acceso, expiracin de tokens, backups y auditora.',
        heroLabel: 'Hardening visible antes de implementarlo',
        primaryAction: const ActionModel(
          label: 'Guardar politicas',
          icon: Icons.security_rounded,
        ),
        secondaryAction: const ActionModel(
          label: 'Volver a empresa',
          icon: Icons.arrow_back_rounded,
          route: AppRoutes.settingsCompany,
          isPrimary: false,
        ),
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Sesin y expiracin',
            subtitle: 'Parmetros mock para SPA y mobile.',
            meta: 'Sanctum ready',
            chipLabel: 'Auth',
            icon: Icons.password_rounded,
            tone: AppTone.mint,
          ),
          CollectionItem(
            title: 'Auditoria',
            subtitle: 'Cambios sensibles listos para trazas y export.',
            meta: 'Logs estructurados',
            chipLabel: 'Audit',
            icon: Icons.manage_history_rounded,
            tone: AppTone.amber,
          ),
          CollectionItem(
            title: 'Backups',
            subtitle: 'Politicas de retencion y restauracion futura.',
            meta: 'Daily + weekly',
            chipLabel: 'Recovery',
            icon: Icons.backup_table_outlined,
            tone: AppTone.sky,
          ),
        ],
      );
    case AppRoutes.profile:
      return WorkspacePageData(
        eyebrow: 'My workspace',
        title: 'Perfil y preferencias personales',
        description:
            'Resumen del usuario actual, sus accesos, preferencias y atajos de trabajo.',
        heroLabel: 'Perfil listo para web y movil',
        primaryAction: const ActionModel(
          label: 'Editar perfil',
          icon: Icons.edit_outlined,
        ),
        secondaryAction: const ActionModel(
          label: 'Ver notificaciones',
          icon: Icons.notifications_outlined,
          route: AppRoutes.notifications,
          isPrimary: false,
        ),
        collections: <CollectionItem>[
          CollectionItem(
            title: 'Preferencias de vista',
            subtitle: 'Tema, densidad y pagina inicial.',
            meta: 'Mock settings',
            chipLabel: 'UX',
            icon: Icons.tune_rounded,
            tone: AppTone.sky,
            route: AppRoutes.settingsBranding,
            actionLabel: 'Abrir ajustes',
          ),
          CollectionItem(
            title: 'Accesos directos',
            subtitle: 'Ruta rapida a dashboard, proyectos y timer.',
            meta: '5 shortcuts',
            chipLabel: 'Productividad',
            icon: Icons.flash_on_outlined,
            tone: AppTone.mint,
            route: AppRoutes.dashboard,
            actionLabel: 'Ir al dashboard',
          ),
        ],
        tableColumns: const <String>['Contexto', 'Valor', 'Estado'],
        tableRows: <TableRowData>[
          TableRowData(
            cells: <String>['Tenant actual', 'Atlas Studio', 'Activo'],
            route: AppRoutes.settingsCompany,
          ),
          TableRowData(
            cells: <String>['Rol', 'Project Lead', 'Con permisos'],
            route: AppRoutes.settingsUsersRoles,
          ),
          TableRowData(
            cells: <String>['Canal preferido', 'Inbox + push', 'Configurado'],
            route: AppRoutes.notificationPreferences,
          ),
        ],
      );
    default:
      return WorkspacePageData(
        eyebrow: 'Modulo',
        title: 'Pantalla en preparacion',
        description:
            'Esta ruta ya esta creada y conectada al shell, pero aun no tiene copy especifica.',
        heroLabel: 'Base navegable del producto',
        primaryAction: const ActionModel(
          label: 'Volver al dashboard',
          icon: Icons.home_rounded,
          route: AppRoutes.dashboard,
        ),
        secondaryAction: const ActionModel(
          label: 'Ir a ajustes',
          icon: Icons.settings_rounded,
          route: AppRoutes.settingsCompany,
          isPrimary: false,
        ),
      );
  }
}

WorkspacePageData projectDetailData(String id) {
  return WorkspacePageData(
    eyebrow: 'Project detail',
    title: 'Detalle del proyecto $id',
    description:
        'Ficha central con resumen, KPIs, miembros, hitos y enlaces a tareas, tiempo e integraciones.',
    heroLabel: 'Detalle listo para conectar con /projects/{id}',
    primaryAction: ActionModel(
      label: 'Ver miembros',
      icon: Icons.groups_rounded,
      route: AppRoutes.projectMembers(id),
    ),
    secondaryAction: ActionModel(
      label: 'Ver hitos',
      icon: Icons.flag_outlined,
      route: AppRoutes.projectMilestones(id),
      isPrimary: false,
    ),
    metrics: const <StatMetric>[
      StatMetric(
        title: 'Horas plan',
        value: '240h',
        delta: 'Presupuesto base',
        footnote: '40% usado',
        icon: Icons.av_timer_rounded,
        tone: AppTone.mint,
      ),
      StatMetric(
        title: 'Open tasks',
        value: '18',
        delta: '6 alta prioridad',
        footnote: 'Board disponible',
        icon: Icons.list_alt_rounded,
        tone: AppTone.sky,
      ),
      StatMetric(
        title: 'Riesgos',
        value: '03',
        delta: '1 critico',
        footnote: 'Seguimiento semanal',
        icon: Icons.warning_amber_rounded,
        tone: AppTone.amber,
      ),
    ],
    collections: <CollectionItem>[
      CollectionItem(
        title: 'Repositorio vinculado',
        subtitle: 'Referencia a commits, PR y issues del proyecto.',
        meta: 'GitHub mock',
        chipLabel: 'Code',
        icon: Icons.code_rounded,
        tone: AppTone.sky,
        route: AppRoutes.integrationsGit,
        actionLabel: 'Abrir Git',
      ),
      CollectionItem(
        title: 'Facturacion relacionada',
        subtitle: 'Acceso rapido al informe PDF y periodo actual.',
        meta: '2 borradores',
        chipLabel: 'Billing',
        icon: Icons.request_quote_outlined,
        tone: AppTone.coral,
        route: AppRoutes.invoices,
        actionLabel: 'Ver facturas',
      ),
    ],
    tableColumns: const <String>['Area', 'Estado', 'Siguiente accion'],
    tableRows: <TableRowData>[
      TableRowData(
        cells: const <String>['Miembros', '6 asignados', 'Gestionar'],
        route: AppRoutes.projectMembers(id),
      ),
      TableRowData(
        cells: const <String>['Hitos', '4 activos', 'Revisar'],
        route: AppRoutes.projectMilestones(id),
      ),
      TableRowData(
        cells: const <String>['Tareas', '18 abiertas', 'Abrir'],
        route: AppRoutes.tasks,
      ),
    ],
  );
}

WorkspacePageData projectMembersData(String id) {
  return WorkspacePageData(
    eyebrow: 'Project team',
    title: 'Miembros y roles del proyecto $id',
    description:
        'Vista preparada para asignacion de usuarios y rol por proyecto.',
    heroLabel: 'RBAC por proyecto listo para la siguiente fase',
    primaryAction: const ActionModel(
      label: 'Anadir miembro',
      icon: Icons.person_add_alt_rounded,
    ),
    secondaryAction: ActionModel(
      label: 'Volver al detalle',
      icon: Icons.arrow_back_rounded,
      route: AppRoutes.projectDetail(id),
      isPrimary: false,
    ),
    tableColumns: const <String>['Miembro', 'Rol', 'Carga', 'Estado'],
    tableRows: <TableRowData>[
      TableRowData(
        cells: <String>['Ana Ruiz', 'Backend lead', 'Alta', 'Activo'],
        route: AppRoutes.profile,
      ),
      TableRowData(
        cells: <String>['Luis Vega', 'Frontend', 'Media', 'Activo'],
        route: AppRoutes.profile,
      ),
      TableRowData(
        cells: <String>['Cliente Demo', 'Lectura', 'N/A', 'Invitado'],
        route: AppRoutes.profile,
      ),
    ],
  );
}

WorkspacePageData projectMilestonesData(String id) {
  return WorkspacePageData(
    eyebrow: 'Milestones',
    title: 'Hitos y entregables de $id',
    description:
        'Timeline de entregas preparado para conectarse con calendario y reporting.',
    heroLabel: 'Roadmap visual y exportable',
    primaryAction: const ActionModel(
      label: 'Nuevo hito',
      icon: Icons.add_road_rounded,
    ),
    secondaryAction: const ActionModel(
      label: 'Sincronizar calendario',
      icon: Icons.calendar_month_rounded,
      route: AppRoutes.integrationsCalendar,
      isPrimary: false,
    ),
    timeline: const <TimelineItem>[
      TimelineItem(
        title: 'Sprint C listo',
        when: '15 abr',
        summary: 'CRUD proyectos y tareas con UI finalizada.',
        icon: Icons.check_circle_outline_rounded,
        tone: AppTone.mint,
      ),
      TimelineItem(
        title: 'Sprint E',
        when: '30 abr',
        summary: 'Integraciones Git, push y calendar visibles.',
        icon: Icons.route_rounded,
        tone: AppTone.sky,
      ),
      TimelineItem(
        title: 'Sprint F',
        when: '15 may',
        summary: 'IA, PDF y hardening de demo final.',
        icon: Icons.bolt_outlined,
        tone: AppTone.amber,
      ),
    ],
  );
}

WorkspacePageData taskDetailData(String id) {
  return WorkspacePageData(
    eyebrow: 'Task detail',
    title: 'Detalle de tarea $id',
    description:
        'Vista con descripcion, checklist, comentarios, adjuntos y tiempo vinculado.',
    heroLabel: 'Tarea lista para comentarios y timer real',
    primaryAction: const ActionModel(
      label: 'Registrar tiempo',
      icon: Icons.timer_rounded,
      route: AppRoutes.time,
    ),
    secondaryAction: const ActionModel(
      label: 'Volver al board',
      icon: Icons.arrow_back_rounded,
      route: AppRoutes.tasks,
      isPrimary: false,
    ),
    collections: <CollectionItem>[
      CollectionItem(
        title: 'Checklist',
        subtitle: 'Subtareas visibles con estado mock.',
        meta: '6 items',
        chipLabel: 'Subtasks',
        icon: Icons.checklist_rounded,
        tone: AppTone.mint,
      ),
      CollectionItem(
        title: 'Comentarios',
        subtitle: 'Hilo de conversacion preparado para in-app notifications.',
        meta: '4 comentarios',
        chipLabel: 'Thread',
        icon: Icons.comment_outlined,
        tone: AppTone.sky,
      ),
      CollectionItem(
        title: 'Adjuntos',
        subtitle: 'Zona para evidencia, specs y capturas.',
        meta: '2 archivos mock',
        chipLabel: 'Files',
        icon: Icons.attach_file_rounded,
        tone: AppTone.amber,
      ),
    ],
    timeline: const <TimelineItem>[
      TimelineItem(
        title: 'Asignada',
        when: 'Ayer',
        summary: 'La tarea entra al sprint con prioridad alta.',
        icon: Icons.flag_circle_outlined,
        tone: AppTone.sky,
      ),
      TimelineItem(
        title: 'Comentario PM',
        when: 'Hoy',
        summary: 'Se pide cubrir edge case de autorizacion por recurso.',
        icon: Icons.record_voice_over_outlined,
        tone: AppTone.amber,
      ),
    ],
  );
}

WorkspacePageData invoiceDetailData(String id) {
  return WorkspacePageData(
    eyebrow: 'Invoice detail',
    title: 'Factura $id',
    description:
        'Preview visual de factura e informe, con lineas y acciones de export mock.',
    heroLabel: 'Marco PDF listo para Dompdf',
    primaryAction: const ActionModel(
      label: 'Descargar PDF',
      icon: Icons.download_rounded,
    ),
    secondaryAction: const ActionModel(
      label: 'Volver a facturas',
      icon: Icons.arrow_back_rounded,
      route: AppRoutes.invoices,
      isPrimary: false,
    ),
    tableColumns: const <String>['Linea', 'Minutos', 'Tarifa', 'Importe'],
    tableRows: <TableRowData>[
      TableRowData(
        cells: <String>['Dashboard shell', '240', '40 EUR', '160 EUR'],
      ),
      TableRowData(
        cells: <String>['Board de tareas', '180', '40 EUR', '120 EUR'],
      ),
      TableRowData(cells: <String>['Resumen IA', '90', '40 EUR', '60 EUR']),
    ],
    collections: <CollectionItem>[
      CollectionItem(
        title: 'Branding aplicado',
        subtitle: 'Logo, claim y datos del tenant visibles.',
        meta: 'White label ready',
        chipLabel: 'Brand',
        icon: Icons.workspace_premium_outlined,
        tone: AppTone.mint,
        route: AppRoutes.settingsBranding,
        actionLabel: 'Editar branding',
      ),
    ],
  );
}
