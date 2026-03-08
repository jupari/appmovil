import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(context, user?.name ?? '—', user?.email ?? '—'),
            const SizedBox(height: 24),
            _buildInfoSection(context, user),
            const SizedBox(height: 24),
            _buildLogoutButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    String name,
    String email,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: AppColors.primary,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: AppTypography.headlineLarge.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        Text(name, style: AppTypography.titleLarge),
        const SizedBox(height: 4),
        Text(
          email,
          style: AppTypography.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, dynamic user) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Rol'),
            subtitle: Text(user?.role ?? '—'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.factory_outlined),
            title: const Text('Talleres asignados'),
            subtitle: Text(
              user?.workshopIds.isNotEmpty == true
                  ? '${user!.workshopIds.length} taller(es)'
                  : 'Sin talleres asignados',
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.sync_outlined),
            title: const Text('Sincronización'),
            subtitle: const Text('Se configura en la Fase 7'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _confirmLogout(context),
      icon: const Icon(Icons.logout, color: AppColors.error),
      label: const Text(
        'Cerrar sesión',
        style: TextStyle(color: AppColors.error),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.error),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          '¿Estás seguro? Las operaciones no sincronizadas se guardan '
          'localmente y se enviarán la próxima vez que tengas conexión.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AuthBloc>().add(const AuthLogoutEvent());
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
