import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _savingProfile = false;
  bool _savingPassword = false;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    final user = _client.auth.currentUser;
    if (user != null) {
      _nameController.text =
          user.userMetadata?['name'] as String? ?? user.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      showFeatureSnackBar(context, 'El nombre no puede estar vacío.');
      return;
    }

    setState(() => _savingProfile = true);
    try {
      await _client.auth.updateUser(UserAttributes(data: {'name': name}));

      final String? userId = _client.auth.currentUser?.id;
      if (userId != null) {
        await _client.from('users').update({'name': name}).eq('id', userId);
      }

      if (mounted) {
        showFeatureSnackBar(context, 'Perfil actualizado correctamente.');
        ref.invalidate(currentUserProvider);
      }
    } catch (e) {
      if (mounted) {
        showFeatureSnackBar(context, 'Error al actualizar el perfil.');
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _savePassword() async {
    final String newPassword = _newPasswordController.text;
    final String confirmPassword = _confirmPasswordController.text;

    if (newPassword.isEmpty) {
      showFeatureSnackBar(context, 'La nueva contraseña no puede estar vacía.');
      return;
    }
    if (newPassword.length < 6) {
      showFeatureSnackBar(
          context, 'La contraseña debe tener al menos 6 caracteres.');
      return;
    }
    if (newPassword != confirmPassword) {
      showFeatureSnackBar(context, 'Las contraseñas no coinciden.');
      return;
    }

    setState(() => _savingPassword = true);
    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      if (mounted) {
        showFeatureSnackBar(context, 'Contraseña actualizada correctamente.');
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }
    } on AuthException catch (e) {
      if (mounted) {
        showFeatureSnackBar(context, e.message);
      }
    } catch (_) {
      if (mounted) {
        showFeatureSnackBar(context, 'Error inesperado al cambiar la contraseña.');
      }
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final user = _client.auth.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'MI PERFIL',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Datos y ajustes de tu cuenta',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Datos del perfil ──────────────────────────────────
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'INFORMACIÓN PERSONAL',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _InfoRow(
                    label: 'EMAIL',
                    value: user?.email ?? '—',
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoRow(
                    label: 'MIEMBRO DESDE',
                    value: user?.createdAt != null
                        ? _formatDate(user!.createdAt)
                        : '—',
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    onPressed: _savingProfile ? null : _saveProfile,
                    child: _savingProfile
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('GUARDAR CAMBIOS'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Cambiar contraseña ────────────────────────────────
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'CAMBIAR CONTRASEÑA',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _newPasswordController,
                    obscureText: true,
                    decoration:
                        const InputDecoration(labelText: 'Nueva contraseña'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                        labelText: 'Confirmar nueva contraseña'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    onPressed: _savingPassword ? null : _savePassword,
                    child: _savingPassword
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('CAMBIAR CONTRASEÑA'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: colors.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
