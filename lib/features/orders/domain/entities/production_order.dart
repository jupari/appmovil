import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';

/// Progreso de una actividad requerida dentro de una orden.
class ActivityProgress extends Equatable {
  final int activityId;
  final String code;
  final String name;
  final int position;
  final int completedQty;
  final int totalQty;

  const ActivityProgress({
    required this.activityId,
    required this.code,
    required this.name,
    required this.position,
    this.completedQty = 0,
    required this.totalQty,
  });

  double get ratio => totalQty > 0 ? (completedQty / totalQty).clamp(0.0, 1.0) : 0.0;

  @override
  List<Object?> get props => [activityId, code, name, position, completedQty, totalQty];
}

/// Entidad de dominio para una orden de producción textil.
class ProductionOrder extends Equatable {
  final int id;
  final int workshopId;
  final String orderCode;
  final String garmentType;
  final String garmentReference;
  final String color;
  final int totalUnits;
  final int completedUnits;
  final int damagedUnits;
  final OrderStatus status;
  final double costPerUnit;
  final DateTime startDate;
  final DateTime? deadline;
  final DateTime? completedAt;
  final List<ActivityProgress> requiredActivities;

  const ProductionOrder({
    required this.id,
    required this.workshopId,
    required this.orderCode,
    required this.garmentType,
    this.garmentReference = '',
    this.color = '',
    required this.totalUnits,
    this.completedUnits = 0,
    this.damagedUnits = 0,
    required this.status,
    required this.costPerUnit,
    required this.startDate,
    this.deadline,
    this.completedAt,
    this.requiredActivities = const [],
  });

  /// Porcentaje de avance (0.0 – 1.0). Incluye buenas + dañadas como procesadas.
  double get progressRatio =>
      totalUnits > 0
          ? ((completedUnits + damagedUnits) / totalUnits).clamp(0.0, 1.0)
          : 0.0;

  /// Unidades que aún no se procesan (ni buenas ni dañadas).
  int get pendingUnits =>
      (totalUnits - completedUnits - damagedUnits).clamp(0, totalUnits);

  double get totalCost => completedUnits * costPerUnit;

  bool get isOverdue =>
      deadline != null &&
      !status.isTerminal &&
      DateTime.now().isAfter(deadline!);

  @override
  List<Object?> get props => [
        id,
        workshopId,
        orderCode,
        garmentType,
        garmentReference,
        color,
        totalUnits,
        completedUnits,
        damagedUnits,
        status,
        costPerUnit,
        startDate,
        deadline,
        completedAt,
        requiredActivities,
      ];
}
