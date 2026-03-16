import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';

/// Modelo de datos para deserializar la respuesta del API.
class ProductionOrderModel extends ProductionOrder {
  const ProductionOrderModel({
    required super.id,
    required super.workshopId,
    required super.orderCode,
    required super.garmentType,
    super.garmentReference,
    super.color,
    required super.totalUnits,
    super.completedUnits,
    super.damagedUnits,
    required super.status,
    required super.costPerUnit,
    required super.startDate,
    super.deadline,
    super.completedAt,
    super.requiredActivities,
  });

  factory ProductionOrderModel.fromJson(Map<String, dynamic> json) {
    final activitiesJson = json['required_activities'] as List<dynamic>? ?? [];

    return ProductionOrderModel(
      id: json['id'] as int,
      workshopId: json['workshop_id'] as int,
      orderCode: json['order_code'] as String,
      garmentType: json['garment_type'] as String? ?? '',
      garmentReference: json['garment_reference'] as String? ?? '',
      color: json['color'] as String? ?? '',
      totalUnits: json['total_units'] as int,
      completedUnits: json['completed_units'] as int? ?? 0,
      damagedUnits: json['damaged_units'] as int? ?? 0,
      status: OrderStatus.fromString(json['status'] as String? ?? 'pending'),
      costPerUnit: (json['cost_per_unit'] as num).toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      deadline: json['deadline'] != null
          ? DateTime.tryParse(json['deadline'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      requiredActivities: activitiesJson
          .map((a) => ActivityProgress(
                activityId: a['activity_id'] as int,
                code: a['code'] as String? ?? '',
                name: a['name'] as String? ?? '',
                position: a['position'] as int? ?? 0,
                completedQty: a['completed_qty'] as int? ?? 0,
                totalQty: a['total_qty'] as int? ?? 0,
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'workshop_id': workshopId,
        'order_code': orderCode,
        'garment_type': garmentType,
        'garment_reference': garmentReference,
        'color': color,
        'total_units': totalUnits,
        'completed_units': completedUnits,
        'damaged_units': damagedUnits,
        'status': status.name,
        'cost_per_unit': costPerUnit,
        'start_date': startDate.toIso8601String(),
        'deadline': deadline?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
      };
}
