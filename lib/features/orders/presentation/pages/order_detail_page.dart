import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/permissions/app_permissions.dart';
import 'package:sysworks_talleres/shared/widgets/permission_widget.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_event.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_state.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';

/// Detalle de una orden de producción.
/// Muestra métricas, progreso y acceso rápido a registro de operaciones.
class OrderDetailPage extends StatelessWidget {
  final int workshopId;
  final int orderId;

  const OrderDetailPage({
    super.key,
    required this.workshopId,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersBloc>(
      create: (_) => sl<OrdersBloc>()
        ..add(OrdersLoadEvent(workshopId: workshopId)),
      child: _OrderDetailView(workshopId: workshopId, orderId: orderId),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  final int workshopId;
  final int orderId;
  const _OrderDetailView({required this.workshopId, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de orden'),
      ),
      body: BlocConsumer<OrdersBloc, OrdersState>(
        listener: (context, state) {
          if (state is OrdersDeviceRevoked) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is OrdersEnrollmentRequired) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.warning,
              ),
            );

            context.push(
              AppRoutes.scanner,
              extra: ScannerContext(workshopId: workshopId),
            );
          }

          if (state is OrdersStatusUpdateFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is OrdersDeviceRevoked) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline,
                        size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text('Dispositivo revocado',
                        style: AppTypography.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is OrdersEnrollmentRequired) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.qr_code_2,
                        size: 56, color: AppColors.neutral400),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push(
                        AppRoutes.scanner,
                        extra: ScannerContext(workshopId: workshopId),
                      ),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Vincular dispositivo'),
                    ),
                  ],
                ),
              ),
            );
          }

          final order = _findOrder(state);

          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return _OrderDetailBody(order: order, workshopId: workshopId);
        },
      ),
      floatingActionButton: PermissionWidget(
        permission: AppPermissions.operationsCreate,
        child: FloatingActionButton.extended(
          onPressed: () => context.push(
            AppRoutes.registerOperation,
            extra: RegisterOperationArgs(
              workshopId: workshopId,
              orderId: orderId,
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Registrar operación'),
        ),
      ),
    );
  }

  ProductionOrder? _findOrder(OrdersState state) {
    final orders = switch (state) {
      OrdersLoaded(:final orders) => orders,
      OrdersRefreshing(:final current) => current,
      OrdersUpdatingStatus(:final current) => current,
      _ => <ProductionOrder>[],
    };
    try {
      return orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }
}

class _OrderDetailBody extends StatelessWidget {
  final ProductionOrder order;
  final int workshopId;
  const _OrderDetailBody({required this.order, required this.workshopId});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'es');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera: código + estado
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.orderCode, style: AppTypography.headlineSmall),
                    if (order.garmentType.isNotEmpty)
                      Text(
                        order.garmentType,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: order.status.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: order.status.color.withOpacity(0.4)),
                ),
                child: Text(
                  order.status.label,
                  style: AppTypography.labelMedium.copyWith(
                    color: order.status.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Barra de progreso
          _ProgressSection(order: order),
          const SizedBox(height: 20),
          // Métricas
          _MetricsGrid(order: order),
          const SizedBox(height: 20),
          // Fechas
          _DatesSection(order: order, dateFormat: dateFormat),
          const SizedBox(height: 28),
          // Progreso por actividad
          if (order.requiredActivities.isNotEmpty) ...[
            _ActivityProgressSection(order: order),
            const SizedBox(height: 16),
          ],
          // Resumen de costo total
          _CostSummary(order: order),
          const SizedBox(height: 16),
          // Reportar daño
          PermissionWidget(
            permission: AppPermissions.operationsCreate,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  AppRoutes.damageReport,
                  extra: DamageRegistrationArgs(
                    workshopId: workshopId,
                    orderId: order.id,
                    orderCode: order.orderCode,
                  ),
                ),
                icon: const Icon(Icons.report_problem_outlined),
                label: const Text('Reportar prendas dañadas'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Acciones de cambio de estado
          _StatusActions(order: order, workshopId: workshopId),
        ],
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final ProductionOrder order;
  const _ProgressSection({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Progreso', style: AppTypography.titleSmall),
                Text(
                  '${(order.progressRatio * 100).toStringAsFixed(1)}%',
                  style: AppTypography.titleSmall.copyWith(
                    color: order.status.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: order.progressRatio,
                minHeight: 12,
                backgroundColor: AppColors.neutral300,
                valueColor:
                    AlwaysStoppedAnimation<Color>(order.status.color),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${order.completedUnits} de ${order.totalUnits} unidades completadas'
              '${order.damagedUnits > 0 ? ' · ${order.damagedUnits} dañadas' : ''}',
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  final ProductionOrder order;
  const _MetricsGrid({required this.order});

  @override
  Widget build(BuildContext context) {
    final currencyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                label: 'Costo/unidad',
                value: currencyFormat.format(order.costPerUnit),
                icon: Icons.attach_money,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                label: 'Costo acumulado',
                value: currencyFormat.format(order.totalCost),
                icon: Icons.payments_outlined,
                color: AppColors.primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                label: 'Pendientes',
                value: '${order.pendingUnits}',
                icon: Icons.pending_outlined,
                color: AppColors.warning,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                label: 'Dañadas',
                value: '${order.damagedUnits}',
                icon: Icons.warning_amber_outlined,
                color: order.damagedUnits > 0 ? AppColors.error : AppColors.info,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: AppTypography.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.neutral500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DatesSection extends StatelessWidget {
  final ProductionOrder order;
  final DateFormat dateFormat;
  const _DatesSection({required this.order, required this.dateFormat});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Fechas', style: AppTypography.titleSmall),
        const SizedBox(height: 8),
        _DateRow(
          icon: Icons.play_circle_outline,
          label: 'Inicio',
          value: dateFormat.format(order.startDate),
          color: AppColors.success,
        ),
        if (order.deadline != null) ...[
          const SizedBox(height: 4),
          _DateRow(
            icon: Icons.flag_outlined,
            label: 'Entrega',
            value: dateFormat.format(order.deadline!),
            color: order.isOverdue ? AppColors.error : AppColors.warning,
            isAlert: order.isOverdue,
          ),
        ],
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isAlert;
  const _DateRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: AppTypography.bodySmall.copyWith(color: AppColors.neutral600),
        ),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            color: isAlert ? AppColors.error : null,
            fontWeight: isAlert ? FontWeight.w700 : null,
          ),
        ),
        if (isAlert) ...[
          const SizedBox(width: 4),
          Text(
            '⚠ Vencida',
            style: AppTypography.labelSmall.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

// ─── Activity Progress ───────────────────────────────────────────────────────

class _ActivityProgressSection extends StatelessWidget {
  final ProductionOrder order;
  const _ActivityProgressSection({required this.order});

  @override
  Widget build(BuildContext context) {
    final activities = order.requiredActivities;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Progreso por actividad', style: AppTypography.titleSmall),
            const SizedBox(height: 12),
            ...activities.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              a.name,
                              style: AppTypography.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${a.completedQty}/${a.totalQty}',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.neutral500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: a.ratio,
                          minHeight: 8,
                          backgroundColor: AppColors.neutral300,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            a.ratio >= 1.0 ? AppColors.success : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Cost Summary ────────────────────────────────────────────────────────────

class _CostSummary extends StatelessWidget {
  final ProductionOrder order;
  const _CostSummary({required this.order});

  @override
  Widget build(BuildContext context) {
    final currencyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Resumen de costos', style: AppTypography.titleSmall),
            const SizedBox(height: 12),
            _CostRow(
              label: 'Costo por unidad',
              value: currencyFormat.format(order.costPerUnit),
            ),
            const Divider(height: 16),
            _CostRow(
              label: 'Unidades completadas',
              value: '${order.completedUnits} de ${order.totalUnits}',
            ),
            if (order.damagedUnits > 0) ...[
              const Divider(height: 16),
              _CostRow(
                label: 'Prendas dañadas',
                value: '${order.damagedUnits}',
                color: AppColors.error,
              ),
            ],
            const Divider(height: 16),
            _CostRow(
              label: 'Costo total acumulado',
              value: currencyFormat.format(order.totalCost),
              isBold: true,
              color: AppColors.success,
            ),
            if (order.status == OrderStatus.completed) ...[
              const Divider(height: 16),
              _CostRow(
                label: 'Costo final de la orden',
                value: currencyFormat.format(order.totalUnits * order.costPerUnit),
                isBold: true,
                color: AppColors.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CostRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _CostRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        Text(
          value,
          style: (isBold ? AppTypography.titleSmall : AppTypography.bodyMedium)
              .copyWith(color: color),
        ),
      ],
    );
  }
}

// ─── Status Actions ──────────────────────────────────────────────────────────

class _StatusActions extends StatelessWidget {
  final ProductionOrder order;
  final int workshopId;
  const _StatusActions({required this.order, required this.workshopId});

  @override
  Widget build(BuildContext context) {
    final transitions = order.status.allowedTransitions;
    if (transitions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Acciones', style: AppTypography.titleSmall),
        const SizedBox(height: 8),
        ...transitions.map((nextStatus) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: _buildButton(context, nextStatus),
              ),
            )),
      ],
    );
  }

  Widget _buildButton(BuildContext context, OrderStatus nextStatus) {
    final isDestructive = nextStatus == OrderStatus.cancelled;
    final isComplete = nextStatus == OrderStatus.completed;

    if (isDestructive) {
      return OutlinedButton.icon(
        onPressed: () => _confirmTransition(context, nextStatus),
        icon: const Icon(Icons.cancel_outlined),
        label: Text(nextStatus.label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: () => _confirmTransition(context, nextStatus),
      icon: Icon(isComplete ? Icons.check_circle_outline : Icons.play_arrow),
      label: Text(isComplete
          ? 'Completar orden'
          : 'Cambiar a ${nextStatus.label}'),
      style: isComplete
          ? FilledButton.styleFrom(backgroundColor: AppColors.success)
          : null,
    );
  }

  void _confirmTransition(BuildContext context, OrderStatus nextStatus) {
    final currencyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('¿Cambiar a "${nextStatus.label}"?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Orden: ${order.orderCode}'),
            const SizedBox(height: 4),
            Text('Progreso: ${order.completedUnits}/${order.totalUnits} unidades'),
            const SizedBox(height: 4),
            Text('Costo acumulado: ${currencyFormat.format(order.totalCost)}'),
            if (nextStatus == OrderStatus.completed &&
                order.completedUnits < order.totalUnits) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.warning, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Aún faltan ${order.pendingUnits} unidades por completar.',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<OrdersBloc>().add(
                    OrdersUpdateStatusEvent(
                      orderId: order.id,
                      newStatus: nextStatus.apiValue,
                      workshopId: workshopId,
                    ),
                  );
            },
            style: nextStatus == OrderStatus.cancelled
                ? FilledButton.styleFrom(backgroundColor: AppColors.error)
                : null,
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}
