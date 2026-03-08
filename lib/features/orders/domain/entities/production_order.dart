import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';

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
  final OrderStatus status;
  final double costPerUnit;
  final DateTime startDate;
  final DateTime? deadline;
  final DateTime? completedAt;

  const ProductionOrder({
    required this.id,
    required this.workshopId,
    required this.orderCode,
    required this.garmentType,
    this.garmentReference = '',
    this.color = '',
    required this.totalUnits,
    this.completedUnits = 0,
    required this.status,
    required this.costPerUnit,
    required this.startDate,
    this.deadline,
    this.completedAt,
  });

  /// Porcentaje de avance (0.0 – 1.0)
  double get progressRatio =>
      totalUnits > 0 ? (completedUnits / totalUnits).clamp(0.0, 1.0) : 0.0;

  int get pendingUnits => (totalUnits - completedUnits).clamp(0, totalUnits);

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
        status,
        costPerUnit,
        startDate,
        deadline,
        completedAt,
      ];
}
