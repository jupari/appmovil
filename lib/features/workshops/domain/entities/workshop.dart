import 'package:equatable/equatable.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop_status.dart';

/// Entidad de dominio para un taller de producción textil.
class Workshop extends Equatable {
  final int id;
  final String name;
  final String code;
  final String address;
  final String coordinatorName;
  final String coordinatorPhone;
  final WorkshopStatus status;
  final int activeOrdersCount;
  final int totalOperatorsCount;
  final List<int> operatorIds;
  final DateTime? lastSyncAt;

  const Workshop({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.coordinatorName,
    this.coordinatorPhone = '',
    required this.status,
    this.activeOrdersCount = 0,
    this.totalOperatorsCount = 0,
    this.operatorIds = const [],
    this.lastSyncAt,
  });

  bool get isActive => status == WorkshopStatus.active;

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        address,
        coordinatorName,
        coordinatorPhone,
        status,
        activeOrdersCount,
        totalOperatorsCount,
        operatorIds,
        lastSyncAt,
      ];
}
