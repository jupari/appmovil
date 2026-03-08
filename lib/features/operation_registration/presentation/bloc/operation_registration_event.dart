import 'package:equatable/equatable.dart';

abstract class OperationRegistrationEvent extends Equatable {
  const OperationRegistrationEvent();

  @override
  List<Object?> get props => [];
}

/// Carga actividades, operarios y órdenes del taller.
/// [preselectedOrderId] viene de la navegación desde OrderDetailPage.
/// [scannedCode]        viene del escáner QR para preseleccionar actividad.
class LoadCatalogEvent extends OperationRegistrationEvent {
  final int workshopId;
  final int? preselectedOrderId;
  final String? scannedCode;

  const LoadCatalogEvent({
    required this.workshopId,
    this.preselectedOrderId,
    this.scannedCode,
  });

  @override
  List<Object?> get props => [workshopId, preselectedOrderId, scannedCode];
}

/// Envía la operación (encolada para sync offline-first).
class SubmitOperationEvent extends OperationRegistrationEvent {
  final int orderId;
  final int activityId;
  final int operatorId;
  final int quantity;

  const SubmitOperationEvent({
    required this.orderId,
    required this.activityId,
    required this.operatorId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [orderId, activityId, operatorId, quantity];
}
