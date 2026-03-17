import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../providers/member_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../../../shared/widgets/app_widgets.dart';

import '../../data/models/member.dart';



// ---------------------------------------------------------------------------

// Página principal de miembros

// ---------------------------------------------------------------------------



/// Pantalla de gestión de miembros del workspace.

///

/// Permite ver la lista de miembros, invitar nuevos por email y

/// cambiar roles o eliminar miembros existentes.

class MembersPage extends ConsumerWidget {

  const MembersPage({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<List<Member>> membersAsync = ref.watch(membersProvider);



    return Padding(

      padding: const EdgeInsets.all(AppSpacing.lg),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          // â”€â”€ Cabecera â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Row(

            children: <Widget>[

              Icon(Icons.people_rounded, color: colors.accent),

              const SizedBox(width: AppSpacing.sm),

              Text(

                'Miembros del workspace',

                style: Theme.of(context)

                    .textTheme

                    .headlineSmall

                    ?.copyWith(color: colors.textPrimary),

              ),

              const Spacer(),

              FilledButton.icon(

                onPressed: () => _showInviteDialog(context, ref),

                icon: const Icon(Icons.person_add_rounded, size: 18),

                label: const Text('Invitar miembro'),

                style: FilledButton.styleFrom(

                  backgroundColor: colors.accent,

                  foregroundColor: colors.background,

                ),

              ),

            ],

          ),

          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Lista de miembros â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Expanded(

            child: membersAsync.when(

              loading: () =>

                  const Center(child: CircularProgressIndicator()),

              error: (Object error, _) => Center(

                child: Text(

                  'Error al cargar miembros',

                  style: TextStyle(color: colors.urgent),

                ),

              ),

              data: (List<Member> members) {

                if (members.isEmpty) {

                  return Center(

                    child: Column(

                      mainAxisSize: MainAxisSize.min,

                      children: <Widget>[

                        Icon(

                          Icons.group_off_rounded,

                          size: 56,

                          color: colors.textMuted,

                        ),

                        const SizedBox(height: AppSpacing.md),

                        Text(

                          'No hay miembros en el workspace',

                          style: Theme.of(context)

                              .textTheme

                              .titleMedium

                              ?.copyWith(color: colors.textMuted),

                        ),

                      ],

                    ),

                  );

                }

                return _MemberList(members: members);

              },

            ),

          ),

        ],

      ),

    );

  }



  void _showInviteDialog(BuildContext context, WidgetRef ref) {

    showDialog<void>(

      context: context,

      builder: (BuildContext ctx) => _InviteMemberDialog(ref: ref),

    );

  }

}



// ---------------------------------------------------------------------------

// Lista de miembros

// ---------------------------------------------------------------------------



class _MemberList extends StatelessWidget {

  const _MemberList({required this.members});



  final List<Member> members;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          // Header de la tabla

          Padding(

            padding: const EdgeInsets.symmetric(

              horizontal: AppSpacing.md,

              vertical: AppSpacing.sm,

            ),

            child: Row(

              children: <Widget>[

                Expanded(

                  flex: 3,

                  child: Text(

                    'MIEMBRO',

                    style: Theme.of(context)

                        .textTheme

                        .labelSmall

                        ?.copyWith(color: colors.textSoft),

                  ),

                ),

                Expanded(

                  flex: 2,

                  child: Text(

                    'ROL',

                    style: Theme.of(context)

                        .textTheme

                        .labelSmall

                        ?.copyWith(color: colors.textSoft),

                  ),

                ),

                Expanded(

                  child: Text(

                    'ESTADO',

                    style: Theme.of(context)

                        .textTheme

                        .labelSmall

                        ?.copyWith(color: colors.textSoft),

                  ),

                ),

                const SizedBox(width: 48),

              ],

            ),

          ),

          Divider(height: 1, color: colors.stroke),

          // Rows

          Flexible(

            child: ListView.separated(

              shrinkWrap: true,

              itemCount: members.length,

              separatorBuilder: (_, __) =>

                  Divider(height: 1, color: colors.stroke),

              itemBuilder: (BuildContext context, int index) =>

                  _MemberRow(member: members[index]),

            ),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Fila de miembro

// ---------------------------------------------------------------------------



class _MemberRow extends ConsumerWidget {

  const _MemberRow({required this.member});



  final Member member;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final bool isOwner = member.role == 'owner';



    return Padding(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.md,

        vertical: AppSpacing.sm,

      ),

      child: Row(

        children: <Widget>[

          // Avatar + info

          Expanded(

            flex: 3,

            child: Row(

              children: <Widget>[

                AvatarBadge(label: member.initials),

                const SizedBox(width: AppSpacing.sm),

                Expanded(

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: <Widget>[

                      Text(

                        member.name,

                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(

                              fontWeight: FontWeight.w600,

                              color: colors.textPrimary,

                            ),

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                      ),

                      Text(

                        member.email,

                        style: Theme.of(context)

                            .textTheme

                            .bodySmall

                            ?.copyWith(color: colors.textMuted),

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                      ),

                    ],

                  ),

                ),

              ],

            ),

          ),

          // Rol (selector)

          Expanded(

            flex: 2,

            child: isOwner

                ? Text(

                    member.roleLabel,

                    style: TextStyle(

                      color: colors.accent,

                      fontWeight: FontWeight.w600,

                    ),

                  )

                : _RoleDropdown(

                    currentRole: member.role,

                    onChanged: (String newRole) {

                      ref.read(memberControllerProvider).changeRole(

                            userId: member.userId,

                            newRole: newRole,

                          );

                    },

                  ),

          ),

          // Estado

          Expanded(

            child: _StatusBadge(status: member.status),

          ),

          // Acciones

          SizedBox(

            width: 48,

            child: isOwner

                ? const SizedBox.shrink()

                : PopupMenuButton<String>(

                    icon: Icon(

                      Icons.more_vert_rounded,

                      color: colors.textMuted,

                      size: 20,

                    ),

                    onSelected: (String action) {

                      if (action == 'remove') {

                        _confirmRemove(context, ref);

                      }

                    },

                    itemBuilder: (BuildContext context) =>

                        <PopupMenuEntry<String>>[

                      PopupMenuItem<String>(

                        value: 'remove',

                        child: Row(

                          children: <Widget>[

                            Icon(Icons.person_remove_rounded,

                                size: 18, color: colors.urgent),

                            const SizedBox(width: AppSpacing.sm),

                            Text(

                              'Eliminar miembro',

                              style: TextStyle(color: colors.urgent),

                            ),

                          ],

                        ),

                      ),

                    ],

                  ),

          ),

        ],

      ),

    );

  }



  void _confirmRemove(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;



    showDialog<void>(

      context: context,

      builder: (BuildContext ctx) => AlertDialog(

        title: const Text('Eliminar miembro'),

        content: Text(

          'ÂEstás seguro de que quieres eliminar a ${member.name} del workspace?',

        ),

        actions: <Widget>[

          TextButton(

            onPressed: () => Navigator.of(ctx).pop(),

            child: const Text('Cancelar'),

          ),

          FilledButton(

            onPressed: () {

              ref.read(memberControllerProvider).removeMember(member.userId);

              Navigator.of(ctx).pop();

            },

            style: FilledButton.styleFrom(backgroundColor: colors.urgent),

            child: const Text('Eliminar'),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Selector de rol

// ---------------------------------------------------------------------------



class _RoleDropdown extends StatelessWidget {

  const _RoleDropdown({

    required this.currentRole,

    required this.onChanged,

  });



  final String currentRole;

  final ValueChanged<String> onChanged;



  static const List<_RoleOption> _roles = <_RoleOption>[

    _RoleOption(value: 'admin', label: 'Administrador'),

    _RoleOption(value: 'member', label: 'Miembro'),

  ];



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return DropdownButtonHideUnderline(

      child: DropdownButton<String>(

        value: _roles.any((_RoleOption r) => r.value == currentRole)

            ? currentRole

            : 'member',

        isDense: true,

        icon: Icon(Icons.unfold_more_rounded, size: 14, color: colors.textMuted),

        style: Theme.of(context)

            .textTheme

            .bodyMedium

            ?.copyWith(color: colors.textPrimary),

        dropdownColor: colors.panel,

        onChanged: (String? value) {

          if (value != null && value != currentRole) {

            onChanged(value);

          }

        },

        items: _roles

            .map((_RoleOption role) => DropdownMenuItem<String>(

                  value: role.value,

                  child: Text(role.label),

                ))

            .toList(),

      ),

    );

  }

}



class _RoleOption {

  const _RoleOption({required this.value, required this.label});

  final String value;

  final String label;

}



// ---------------------------------------------------------------------------

// Badge de estado

// ---------------------------------------------------------------------------



class _StatusBadge extends StatelessWidget {

  const _StatusBadge({required this.status});



  final String status;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    Color color;

    String label;



    switch (status) {

      case 'active':

        color = colors.done;

        label = 'Activo';

      case 'invited':

        color = colors.progress;

        label = 'Invitado';

      case 'inactive':

        color = colors.textMuted;

        label = 'Inactivo';

      case 'suspended':

        color = colors.urgent;

        label = 'Suspendido';

      default:

        color = colors.textSoft;

        label = status;

    }



    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.sm,

        vertical: 4,

      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.12),

        borderRadius: AppRadius.pill,

      ),

      child: Text(

        label,

        style: TextStyle(

          fontSize: 12,

          fontWeight: FontWeight.w600,

          color: color,

        ),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Diálogo de invitación

// ---------------------------------------------------------------------------



class _InviteMemberDialog extends StatefulWidget {

  const _InviteMemberDialog({required this.ref});



  final WidgetRef ref;



  @override

  State<_InviteMemberDialog> createState() => _InviteMemberDialogState();

}



class _InviteMemberDialogState extends State<_InviteMemberDialog> {

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailCtrl = TextEditingController();

  final TextEditingController _nameCtrl = TextEditingController();

  bool _isLoading = false;



  @override

  void dispose() {

    _emailCtrl.dispose();

    _nameCtrl.dispose();

    super.dispose();

  }



  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {

      await widget.ref.read(memberControllerProvider).inviteMember(

            email: _emailCtrl.text.trim(),

            name: _nameCtrl.text.trim(),

          );

      if (mounted) Navigator.of(context).pop();

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(content: Text('Error al invitar: $e')),

        );

      }

    } finally {

      if (mounted) setState(() => _isLoading = false);

    }

  }



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return AlertDialog(

      title: Row(

        children: <Widget>[

          Icon(Icons.person_add_rounded, color: colors.accent),

          const SizedBox(width: AppSpacing.sm),

          const Text('Invitar miembro'),

        ],

      ),

      content: Form(

        key: _formKey,

        child: SizedBox(

          width: 400,

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: <Widget>[

              TextFormField(

                controller: _emailCtrl,

                decoration: const InputDecoration(

                  labelText: 'Email',

                  hintText: 'usuario@empresa.com',

                  prefixIcon: Icon(Icons.email_outlined),

                ),

                keyboardType: TextInputType.emailAddress,

                validator: (String? value) {

                  if (value == null || value.trim().isEmpty) {

                    return 'El email es requerido';

                  }

                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')

                      .hasMatch(value.trim())) {

                    return 'Email inválido';

                  }

                  return null;

                },

              ),

              const SizedBox(height: AppSpacing.md),

              TextFormField(

                controller: _nameCtrl,

                decoration: const InputDecoration(

                  labelText: 'Nombre (opcional)',

                  hintText: 'María García',

                  prefixIcon: Icon(Icons.person_outline),

                ),

              ),

            ],

          ),

        ),

      ),

      actions: <Widget>[

        TextButton(

          onPressed: () => Navigator.of(context).pop(),

          child: const Text('Cancelar'),

        ),

        FilledButton(

          onPressed: _isLoading ? null : _submit,

          style: FilledButton.styleFrom(

            backgroundColor: colors.accent,

            foregroundColor: colors.background,

          ),

          child: _isLoading

              ? const SizedBox(

                  width: 18,

                  height: 18,

                  child: CircularProgressIndicator(strokeWidth: 2),

                )

              : const Text('Invitar'),

        ),

      ],

    );

  }

}

