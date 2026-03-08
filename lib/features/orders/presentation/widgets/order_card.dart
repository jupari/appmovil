import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';

/// Tarjeta de orden de producción para la lista dentro de WorkshopDetailPage.
class OrderCard extends StatelessWidget {
  final ProductionOrder order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.orderCode, style: AppTypography.titleMedium),
                        if (order.garmentType.isNotEmpty)
                          Text(
                            order.garmentType,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.neutral600),
                          ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              _ProgressBar(ratio: order.progressRatio, status: order.status),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: 'Completadas',
                      value: '${order.completedUnits}',
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'Pendientes',
                      value: '${order.pendingUnits}',
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'Total',
                      value: '${order.totalUnits}',
                    ),
                  ),
                ],
              ),
              if (order.deadline != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: order.isOverdue
                          ? AppColors.error
                          : AppColors.neutral500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Entrega: ${dateFormat.format(order.deadline!)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: order.isOverdue
                            ? AppColors.error
                            : AppColors.neutral600,
                        fontWeight:
                            order.isOverdue ? FontWeight.w600 : null,
                      ),
                    ),
                    if (order.isOverdue) ...[
                      const SizedBox(width: 4),
                      Text(
                        '• Vencida',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withOpacity(0.4)),
      ),
      child: Text(
        status.label,
        style: AppTypography.labelSmall.copyWith(
          color: status.color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Progress Bar ─────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final double ratio;
  final OrderStatus status;
  const _ProgressBar({required this.ratio, required this.status});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Avance',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.neutral600,
              ),
            ),
            Text(
              '${(ratio * 100).toStringAsFixed(0)}%',
              style: AppTypography.labelSmall.copyWith(
                color: status.color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppColors.neutral300,
            valueColor: AlwaysStoppedAnimation<Color>(status.color),
          ),
        ),
      ],
    );
  }
}

// ─── Metric Column ────────────────────────────────────────────────────────────

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.titleLarge.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.neutral500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
