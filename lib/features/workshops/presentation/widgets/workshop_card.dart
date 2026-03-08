import 'package:flutter/material.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop_status.dart';

/// Tarjeta de taller para la lista de talleres accesibles.
class WorkshopCard extends StatelessWidget {
  final Workshop workshop;
  final VoidCallback onTap;

  const WorkshopCard({
    super.key,
    required this.workshop,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _StatusDot(status: workshop.status),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      workshop.name,
                      style: AppTypography.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.neutral400,
                    size: 20,
                  ),
                ],
              ),
              if (workshop.code.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  workshop.code,
                  style: AppTypography.codeLabel.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _MetricChip(
                    icon: Icons.assignment_outlined,
                    value: '${workshop.activeOrdersCount}',
                    label: 'órdenes activas',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _MetricChip(
                    icon: Icons.group_outlined,
                    value: '${workshop.totalOperatorsCount}',
                    label: 'operarios',
                    color: AppColors.info,
                  ),
                ],
              ),
              if (workshop.address.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.neutral500,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        workshop.address,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.neutral600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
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

class _StatusDot extends StatelessWidget {
  final WorkshopStatus status;
  const _StatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      WorkshopStatus.active => AppColors.success,
      WorkshopStatus.inactive => AppColors.neutral400,
      WorkshopStatus.suspended => AppColors.error,
    };
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _MetricChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          '$value $label',
          style: AppTypography.bodySmall.copyWith(color: color),
        ),
      ],
    );
  }
}
