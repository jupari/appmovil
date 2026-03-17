import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/permissions/app_permissions.dart';
import 'package:sysworks_talleres/shared/widgets/empty_state_widget.dart';
import 'package:sysworks_talleres/shared/widgets/permission_widget.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_event.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_state.dart';
import 'package:sysworks_talleres/features/orders/presentation/widgets/order_card.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_bloc.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_event.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_state.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';

/// Detalle de un taller: información + lista de órdenes de producción.
///
/// Usa el [WorkshopsBloc] compartido para obtener datos del taller
/// y crea un [OrdersBloc] local para las órdenes de este taller.
class WorkshopDetailPage extends StatelessWidget {
  final int workshopId;

  const WorkshopDetailPage({super.key, required this.workshopId});

  @override
  Widget build(BuildContext context) {
    // Obtener el singleton del bloc. Si no tiene talleres cargados aún
    // (navegación directa / deep link), disparar la carga.
    final workshopsBloc = sl<WorkshopsBloc>();
    if (workshopsBloc.state is WorkshopsInitial) {
      workshopsBloc.add(const WorkshopsLoadEvent());
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkshopsBloc>.value(value: workshopsBloc),
        // OrdersBloc: factory independiente para este taller
        BlocProvider<OrdersBloc>(
          create: (_) =>
              sl<OrdersBloc>()..add(OrdersLoadEvent(workshopId: workshopId)),
        ),
      ],
      child: _WorkshopDetailView(workshopId: workshopId),
    );
  }
}

class _WorkshopDetailView extends StatelessWidget {
  final int workshopId;
  const _WorkshopDetailView({required this.workshopId});

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrdersBloc, OrdersState>(
      listener: (context, ordersState) {
        if (ordersState is OrdersDeviceRevoked) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ordersState.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (ordersState is OrdersEnrollmentRequired) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ordersState.message),
              backgroundColor: AppColors.warning,
            ),
          );

          context.push(
            AppRoutes.scanner,
            extra: ScannerContext(workshopId: workshopId),
          );
        }
      },
      child: BlocBuilder<WorkshopsBloc, WorkshopsState>(
        builder: (context, workshopsState) {
          // Buscar el taller en el estado del bloc
          final workshop = _findWorkshop(workshopsState);

          return Scaffold(
            appBar: AppBar(
              title: Text(workshop?.name ?? 'Taller'),
              actions: [
                // Acceso a registro de operación — solo con permiso
                PermissionWidget(
                  permission: AppPermissions.operationsCreate,
                  child: IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    tooltip: 'Registrar operación',
                    onPressed: () => context.push(
                      AppRoutes.scanner,
                      extra: ScannerContext(workshopId: workshopId),
                    ),
                  ),
                ),
              ],
            ),
            body: workshop == null
                ? const Center(child: CircularProgressIndicator())
                : _WorkshopBody(workshop: workshop),
          );
        },
      ),
    );
  }

  Workshop? _findWorkshop(WorkshopsState state) {
    if (state is WorkshopsLoaded) {
      try {
        return state.workshops.firstWhere((w) => w.id == workshopId);
      } catch (_) {
        return null;
      }
    }
    if (state is WorkshopsRefreshing) {
      try {
        return state.current.firstWhere((w) => w.id == workshopId);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

// ─── Cuerpo del detalle ───────────────────────────────────────────────────────

class _WorkshopBody extends StatelessWidget {
  final Workshop workshop;
  const _WorkshopBody({required this.workshop});

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(child: _WorkshopHeader(workshop: workshop)),
      ],
      body: _OrdersSection(workshopId: workshop.id),
    );
  }
}

// ─── Header del taller ────────────────────────────────────────────────────────

class _WorkshopHeader extends StatelessWidget {
  final Workshop workshop;
  const _WorkshopHeader({required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Estado + código
          Row(
            children: [
              _StatusChip(label: workshop.status.label, isActive: workshop.isActive),
              const SizedBox(width: 8),
              if (workshop.code.isNotEmpty)
                Text(
                  workshop.code,
                  style: AppTypography.codeLabel.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Métricas clave
          Row(
            children: [
              _HeaderMetric(
                icon: Icons.assignment_outlined,
                value: '${workshop.activeOrdersCount}',
                label: 'Órdenes\nactivas',
                color: AppColors.primary,
              ),
              const SizedBox(width: 24),
              _HeaderMetric(
                icon: Icons.group_outlined,
                value: '${workshop.totalOperatorsCount}',
                label: 'Operarios',
                color: AppColors.info,
              ),
            ],
          ),
          if (workshop.coordinatorName.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 16, color: AppColors.neutral500),
                const SizedBox(width: 8),
                Text(
                  workshop.coordinatorName,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ],
          if (workshop.address.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppColors.neutral500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    workshop.address,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          _OrdersSectionLabel(),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isActive;
  const _StatusChip({required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.success : AppColors.neutral500;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _HeaderMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: AppTypography.titleLarge.copyWith(color: color)),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.neutral600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrdersSectionLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        final count = switch (state) {
          OrdersLoaded(:final orders) => orders.length,
          _ => null,
        };
        return Row(
          children: [
            const Text('Órdenes de producción', style: AppTypography.titleMedium),
            if (count != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─── Sección de órdenes ───────────────────────────────────────────────────────

class _OrdersSection extends StatelessWidget {
  final int workshopId;
  const _OrdersSection({required this.workshopId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        return switch (state) {
          OrdersInitial() || OrdersLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          OrdersRefreshing(:final current) => _OrdersList(
              orders: current,
              workshopId: workshopId,
              isRefreshing: true,
            ),
          OrdersUpdatingStatus(:final current) => _OrdersList(
              orders: current,
              workshopId: workshopId,
            ),
          OrdersStatusUpdateFailed() => const Center(
              child: CircularProgressIndicator(),
            ),
          OrdersLoaded(:final orders) => _OrdersList(
              orders: orders,
              workshopId: workshopId,
            ),
          OrdersDeviceRevoked(:final message) => EmptyStateWidget(
              icon: Icons.lock_outline,
              title: 'Dispositivo revocado',
              subtitle: message,
              actionLabel: 'Contactar administrador',
              onAction: () {},
            ),
          OrdersEnrollmentRequired(:final message) => EmptyStateWidget(
              icon: Icons.qr_code_2,
              title: 'Dispositivo no enrolado',
              subtitle: message,
              actionLabel: 'Escanear QR de vinculación',
              onAction: () => context.push(
                AppRoutes.scanner,
                extra: ScannerContext(workshopId: workshopId),
              ),
            ),
          OrdersError(:final message, :final stale) =>
            stale != null && stale.isNotEmpty
                ? _OrdersList(
                    orders: stale,
                    workshopId: workshopId,
                    errorBanner: message,
                  )
                : EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'No se pudieron cargar las órdenes',
                    subtitle: message,
                    actionLabel: 'Reintentar',
                    onAction: () => context.read<OrdersBloc>().add(
                          OrdersLoadEvent(
                            workshopId: workshopId,
                            forceRefresh: true,
                          ),
                        ),
                  ),
        };
      },
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<ProductionOrder> orders;
  final int workshopId;
  final bool isRefreshing;
  final String? errorBanner;

  const _OrdersList({
    required this.orders,
    required this.workshopId,
    this.isRefreshing = false,
    this.errorBanner,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty && !isRefreshing) {
      return const EmptyStateWidget(
        icon: Icons.inventory_2_outlined,
        title: 'Sin órdenes activas',
        subtitle: 'Este taller no tiene órdenes de producción asignadas.',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<OrdersBloc>()
            .add(OrdersRefreshEvent(workshopId: workshopId));
        await context.read<OrdersBloc>().stream.firstWhere(
              (s) => s is OrdersLoaded || s is OrdersError,
            );
      },
      child: Column(
        children: [
          if (errorBanner != null)
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: AppColors.warningLight,
              child: Text(
                errorBanner!,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.warning,
                ),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final order = orders[index];
                return OrderCard(
                  order: order,
                  onTap: () => context.push(
                    AppRoutes.orderDetailPath(workshopId, order.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
