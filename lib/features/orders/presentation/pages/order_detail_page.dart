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
        actions: [
          BlocBuilder<OrdersBloc, OrdersState>(
            builder: (context, state) {
              final order = _findOrder(state);
              if (order == null) return const SizedBox.shrink();
              return PermissionWidget(
                permission: AppPermissions.operationsCreate,
                child: IconButton(
                  icon: const Icon(Icons.report_problem_outlined),
                  tooltip: 'Reportar daño',
                  onPressed: () => context.push(
                    AppRoutes.damageReport,
                    extra: DamageRegistrationArgs(
                      workshopId: workshopId,
                      orderId: orderId,
                      orderCode: order.orderCode,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          final order = _findOrder(state);

          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return _OrderDetailBody(order: order);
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
    if (state is OrdersLoaded) {
      try {
        return state.orders.firstWhere((o) => o.id == orderId);
      } catch (_) {
        return null;
      }
    }
    if (state is OrdersRefreshing) {
      try {
        return state.current.firstWhere((o) => o.id == orderId);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

class _OrderDetailBody extends StatelessWidget {
  final ProductionOrder order;
  const _OrderDetailBody({required this.order});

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
          // Placeholder para Fase 7
          _Phase7Placeholder(),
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
              '${order.completedUnits} de ${order.totalUnits} unidades completadas',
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

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.0,
      children: [
        _MetricCard(
          label: 'Costo/unidad',
          value: currencyFormat.format(order.costPerUnit),
          icon: Icons.attach_money,
          color: AppColors.success,
        ),
        _MetricCard(
          label: 'Costo acumulado',
          value: currencyFormat.format(order.totalCost),
          icon: Icons.payments_outlined,
          color: AppColors.primary,
        ),
        _MetricCard(
          label: 'Pendientes',
          value: '${order.pendingUnits}',
          icon: Icons.pending_outlined,
          color: AppColors.warning,
        ),
        _MetricCard(
          label: 'Color · Ref.',
          value: order.color.isNotEmpty ? order.color : '—',
          icon: Icons.palette_outlined,
          color: AppColors.info,
        ),
      ],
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

class _Phase7Placeholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.info, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'El historial de operaciones y prendas dañadas estará disponible en la Fase 7 (Sync Manager).',
              style: AppTypography.bodySmall.copyWith(color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}
