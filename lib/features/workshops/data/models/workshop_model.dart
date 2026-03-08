import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop_status.dart';

/// Modelo de datos para deserializar la respuesta del API y persistir en caché.
class WorkshopModel extends Workshop {
  const WorkshopModel({
    required super.id,
    required super.name,
    required super.code,
    required super.address,
    required super.coordinatorName,
    super.coordinatorPhone,
    required super.status,
    super.activeOrdersCount,
    super.totalOperatorsCount,
    super.operatorIds,
    super.lastSyncAt,
  });

  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String? ?? '',
      address: json['address'] as String? ?? '',
      coordinatorName: json['coordinator_name'] as String? ?? '',
      coordinatorPhone: json['coordinator_phone'] as String? ?? '',
      status: WorkshopStatus.fromString(json['status'] as String? ?? 'inactive'),
      activeOrdersCount: json['active_orders_count'] as int? ?? 0,
      totalOperatorsCount: json['total_operators_count'] as int? ?? 0,
      operatorIds: (json['operator_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      lastSyncAt: json['last_sync_at'] != null
          ? DateTime.tryParse(json['last_sync_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'address': address,
        'coordinator_name': coordinatorName,
        'coordinator_phone': coordinatorPhone,
        'status': status.name,
        'active_orders_count': activeOrdersCount,
        'total_operators_count': totalOperatorsCount,
        'operator_ids': operatorIds,
        'last_sync_at': lastSyncAt?.toIso8601String(),
      };

  factory WorkshopModel.fromEntity(Workshop w) => WorkshopModel(
        id: w.id,
        name: w.name,
        code: w.code,
        address: w.address,
        coordinatorName: w.coordinatorName,
        coordinatorPhone: w.coordinatorPhone,
        status: w.status,
        activeOrdersCount: w.activeOrdersCount,
        totalOperatorsCount: w.totalOperatorsCount,
        operatorIds: w.operatorIds,
        lastSyncAt: w.lastSyncAt,
      );
}
