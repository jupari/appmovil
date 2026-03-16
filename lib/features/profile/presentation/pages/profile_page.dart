import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_bloc.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_event.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_state.dart';
import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_bloc.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_state.dart';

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
            _buildRoleSection(user),
            const SizedBox(height: 12),
            _buildWorkshopsSection(context, user),
            const SizedBox(height: 12),
            _buildSyncSection(context),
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

  Widget _buildRoleSection(User? user) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.badge_outlined),
        title: const Text('Rol'),
        subtitle: Text(_roleLabel(user?.role)),
      ),
    );
  }

  Widget _buildWorkshopsSection(BuildContext context, User? user) {
    final workshopsState = sl<WorkshopsBloc>().state;
    final List<Workshop> workshops;

    if (workshopsState is WorkshopsLoaded) {
      workshops = workshopsState.workshops;
    } else {
      workshops = [];
    }

    // Filtrar solo los talleres asignados al usuario
    final userWorkshopIds = user?.workshopIds ?? [];
    final assignedWorkshops = workshops
        .where((w) => userWorkshopIds.contains(w.id))
        .toList();

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.factory_outlined),
            title: const Text('Talleres asignados'),
            subtitle: Text(
              assignedWorkshops.isEmpty
                  ? 'Sin talleres asignados'
                  : '${assignedWorkshops.length} taller(es)',
            ),
          ),
          if (assignedWorkshops.isNotEmpty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                children: assignedWorkshops.map((w) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: w.isActive ? AppColors.success : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${w.code} — ${w.name}',
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSyncSection(BuildContext context) {
    final syncBloc = sl<SyncBloc>();
    final syncState = syncBloc.state;

    final bool isSyncing;
    final int pending;
    final int failed;
    final DateTime? lastSync;

    if (syncState is SyncLoaded) {
      isSyncing = syncState.isSyncing;
      pending = syncState.stats.pendingCount;
      failed = syncState.stats.failedCount;
      lastSync = syncState.stats.lastSyncAt;
    } else {
      isSyncing = false;
      pending = 0;
      failed = 0;
      lastSync = null;
    }

    final total = pending + failed;

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.sync_outlined,
              color: isSyncing
                  ? AppColors.primary
                  : total > 0
                      ? AppColors.warning
                      : AppColors.success,
            ),
            title: const Text('Sincronización'),
            subtitle: Text(
              isSyncing
                  ? 'Sincronizando...'
                  : total == 0
                      ? 'Todo sincronizado'
                      : '$total pendiente(s) de sincronizar',
            ),
            trailing: isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.sync),
                    tooltip: 'Sincronizar ahora',
                    onPressed: () {
                      syncBloc.add(const SyncTriggerEvent());
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                _syncInfoRow(
                  'Pendientes',
                  '$pending',
                  pending > 0 ? AppColors.warning : null,
                ),
                const SizedBox(height: 4),
                _syncInfoRow(
                  'Fallidos',
                  '$failed',
                  failed > 0 ? AppColors.error : null,
                ),
                const SizedBox(height: 4),
                _syncInfoRow(
                  'Última sincronización',
                  lastSync != null
                      ? DateFormat('dd/MM/yyyy HH:mm').format(lastSync)
                      : 'Nunca',
                  null,
                ),
                if (failed > 0) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        syncBloc.add(const SyncRetryFailedEvent());
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Reintentar fallidos'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _syncInfoRow(String label, String value, Color? valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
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

  String _roleLabel(String? role) => switch (role) {
        'coordinator' => 'Coordinador de planta',
        'senior_coordinator' => 'Coordinador senior',
        'supervisor' => 'Supervisor',
        'admin' => 'Administrador',
        _ => role ?? '—',
      };
}
