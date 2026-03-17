import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/config/app_config.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/core/permissions/app_permissions.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_bloc.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_event.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_state.dart';
import 'package:sysworks_talleres/shared/widgets/permission_widget.dart';
import 'package:sysworks_talleres/shared/widgets/sync_status_indicator.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<DashboardBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inicio'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: BlocBuilder<SyncBloc, SyncState>(
                builder: (context, syncState) {
                  final status = switch (syncState) {
                    SyncLoaded(isSyncing: true) =>
                      SyncStatusType.syncing,
                    SyncLoaded(:final stats) when stats.hasFailed =>
                      SyncStatusType.failed,
                    SyncLoaded(:final stats) when stats.hasPending =>
                      SyncStatusType.pending,
                    _ => SyncStatusType.synced,
                  };
                  final pending = syncState is SyncLoaded
                      ? syncState.stats.pendingCount
                      : null;
                  return GestureDetector(
                    onTap: () =>
                        context.read<SyncBloc>().add(const SyncTriggerEvent()),
                    child: SyncStatusIndicator(
                      status: status,
                      pendingCount: pending,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        body: _DashboardContent(),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user =
        authState is AuthAuthenticated ? authState.user : null;
    final userName = user?.name ?? 'Coordinador';
    final userRole = user?.role ?? '';

    // Cargar stats del dashboard cuando el usuario está autenticado
    if (user != null) {
      final dashBloc = context.read<DashboardBloc>();
      if (dashBloc.state is DashboardInitial) {
        dashBloc.add(DashboardLoadEvent(workshopIds: user.workshopIds));
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<DashboardBloc>().add(const DashboardRefreshEvent());
        context.read<SyncBloc>().add(const SyncRefreshStatsEvent());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saludo y rol
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hola, $userName', style: AppTypography.headlineSmall),
                      const SizedBox(height: 2),
                      Text(
                        'Resumen del día',
                        style: AppTypography.bodyMedium.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (userRole.isNotEmpty)
                  _RoleBadge(role: userRole),
              ],
            ),
              if (AppConfig.enableWorkshopPairing) ...[
                const SizedBox(height: 12),
                const _EnrollmentNotice(),
              ],
            const SizedBox(height: 24),
            // Tarjetas de resumen con datos reales
            _buildSummaryGrid(context),
            const SizedBox(height: 28),
            // Acceso rápido a operaciones — solo si tiene permiso
            PermissionWidget(
              permission: AppPermissions.operationsCreate,
              child: _QuickActionCard(
                label: 'Registrar operación',
                subtitle: 'Escanea QR y registra unidades',
                icon: Icons.add_task,
                color: AppColors.primary,
                onTap: () {},
              ),
            ),
            const SizedBox(height: 12),
            PermissionWidget(
              permission: AppPermissions.damagedCreate,
              child: _QuickActionCard(
                label: 'Registrar deterioro',
                subtitle: 'Documenta prendas dañadas con foto',
                icon: Icons.report_problem_outlined,
                color: AppColors.warning,
                onTap: () {},
              ),
            ),
            const SizedBox(height: 28),
            // Panel de sincronización
            _SyncPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final isLoading = state is DashboardLoading;
        final data = state is DashboardLoaded ? state : null;

        final costFormatted = data != null
            ? NumberFormat.compactCurrency(locale: 'es_CO', symbol: '\$')
                .format(data.accumulatedCost)
            : '—';

        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          children: [
            _SummaryCard(
              label: 'Operaciones hoy',
              value: data != null ? '${data.operationsToday}' : '—',
              icon: Icons.assignment_turned_in_outlined,
              color: AppColors.primary,
              isLoading: isLoading,
            ),
            _SummaryCard(
              label: 'Costo acumulado',
              value: costFormatted,
              icon: Icons.attach_money,
              color: AppColors.success,
              isLoading: isLoading,
            ),
            _SummaryCard(
              label: 'Prendas dañadas',
              value: data != null ? '${data.damagedGarments}' : '—',
              icon: Icons.report_problem_outlined,
              color: AppColors.warning,
              isLoading: isLoading,
            ),
            _SummaryCard(
              label: 'Órdenes activas',
              value: data != null ? '${data.activeOrders}' : '—',
              icon: Icons.inventory_2_outlined,
              color: AppColors.info,
              isLoading: isLoading,
            ),
          ],
        );
      },
    );
  }
}

class _EnrollmentNotice extends StatefulWidget {
  const _EnrollmentNotice();

  @override
  State<_EnrollmentNotice> createState() => _EnrollmentNoticeState();
}

class _EnrollmentNoticeState extends State<_EnrollmentNotice>
    with WidgetsBindingObserver {
  late Future<String?> _deviceUuidFuture;
  late WorkshopsRepository _workshopsRepo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _workshopsRepo = sl<WorkshopsRepository>();
    _deviceUuidFuture = sl<SecureStorageService>().getDeviceUuid();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Llamado cuando la app vuelve a foreground (usuario retorna de otra app o scanner)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _checkDeviceStatusAndRefresh();
    }
  }

  /// Consulta el servidor para verificar si el dispositivo fue revocado
  Future<void> _checkDeviceStatusAndRefresh() async {
    try {
      final result = await _workshopsRepo.checkDeviceStatus();
      result.fold(
        (failure) {
          // Error de red u otro — no hacer nada, ya mostrará la UI existente
        },
        (status) {
          if (!status.active && status.enrolled) {
            // Dispositivo revocado o bloqueado — mostrar banner
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Tu dispositivo ha sido revocado. Contacta a tu administrador.',
                  ),
                  backgroundColor: AppColors.error,
                  duration: const Duration(seconds: 5),
                ),
              );
            }
          }
        },
      );
    } catch (_) {
      // Ignorar errores silenciosamente
    }
  }

  Future<void> _openScannerAndRefresh() async {
    await context.push(AppRoutes.scanner);
    if (!mounted) return;

    setState(() {
      _deviceUuidFuture = sl<SecureStorageService>().getDeviceUuid();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _deviceUuidFuture,
      builder: (context, snapshot) {
        final uuid = (snapshot.data ?? '').trim();
        final needsEnrollment = uuid.isEmpty;

        if (!needsEnrollment) {
          return const SizedBox.shrink();
        }

        return Card(
          color: AppColors.warningLight,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.warning),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Falta enrolarse. Escanea el QR de vinculación para poder ver órdenes y registrar operaciones.',
                    style: AppTypography.bodySmall,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _openScannerAndRefresh,
                  child: const Text('Enrolar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Role Badge ───────────────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  final String role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        role,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Summary Card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isLoading;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLoading)
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(value, style: AppTypography.headlineMedium),
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Action Card ────────────────────────────────────────────────────────

class _QuickActionCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTypography.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.neutral400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Sync Panel ───────────────────────────────────────────────────────────────

/// Panel que muestra el estado de la cola de sincronización.
/// Aparece en el Dashboard con contadores de pendientes y fallidos.
class _SyncPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, state) {
        if (state is! SyncLoaded) return const SizedBox.shrink();

        final stats = state.stats;

        // Si está limpio, mostrar resumen compacto
        if (stats.isClean) {
          return _SyncCleanBanner(lastSyncAt: stats.lastSyncAt);
        }

        // Hay elementos pendientes o fallidos
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sincronización', style: AppTypography.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    if (stats.hasPending)
                      _SyncRow(
                        icon: Icons.cloud_upload_outlined,
                        color: AppColors.syncPending,
                        label: '${stats.pendingCount} operaciones pendientes',
                      ),
                    if (stats.hasPending && stats.hasFailed)
                      const SizedBox(height: 4),
                    if (stats.hasFailed)
                      _SyncRow(
                        icon: Icons.cloud_off_outlined,
                        color: AppColors.syncFailed,
                        label: '${stats.failedCount} fallos — toca para reintentar',
                        onTap: () => context
                            .read<SyncBloc>()
                            .add(const SyncRetryFailedEvent()),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonal(
                        onPressed: state.isSyncing
                            ? null
                            : () => context
                                .read<SyncBloc>()
                                .add(const SyncTriggerEvent()),
                        child: state.isSyncing
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Sincronizar ahora'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SyncCleanBanner extends StatelessWidget {
  final DateTime? lastSyncAt;
  const _SyncCleanBanner({this.lastSyncAt});

  @override
  Widget build(BuildContext context) {
    final timeLabel = lastSyncAt != null
        ? 'Última sync: ${_formatTime(lastSyncAt!)}'
        : 'Sin sincronizaciones previas';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_done_outlined,
              size: 18, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              timeLabel,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.success),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'justo ahora';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    return 'hace ${diff.inDays} días';
  }
}

class _SyncRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  const _SyncRow({
    required this.icon,
    required this.color,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style:
                    AppTypography.bodySmall.copyWith(color: color),
              ),
            ),
            if (onTap != null)
              Icon(Icons.refresh, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}
