import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Datos de una operación de producción lista para enviar al servidor.
class OperationSubmission extends Equatable {
  final int workshopId;
  final int orderId;
  final int activityId;
  final int operatorId;
  final int quantity;
  final DateTime registeredAt;

  const OperationSubmission({
    required this.workshopId,
    required this.orderId,
    required this.activityId,
    required this.operatorId,
    required this.quantity,
    required this.registeredAt,
  });

  Map<String, dynamic> toJson() => {
        'workshop_id': workshopId,
        'order_id': orderId,
        'activity_id': activityId,
        'operator_id': operatorId,
        'quantity': quantity,
        'registered_at': registeredAt.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  @override
  List<Object?> get props => [
        workshopId,
        orderId,
        activityId,
        operatorId,
        quantity,
        registeredAt,
      ];
}
