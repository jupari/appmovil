import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';

sealed class OperationRegistrationState extends Equatable {
  const OperationRegistrationState();

  @override
  List<Object?> get props => [];
}

final class OperationRegistrationInitial extends OperationRegistrationState {
  const OperationRegistrationInitial();
}

final class OperationRegistrationLoading extends OperationRegistrationState {
  const OperationRegistrationLoading();
}

/// Catálogo cargado y listo para mostrar el formulario.
///
/// [preselectedOrderId]    orden preseleccionada (desde OrderDetailPage).
/// [preselectedActivityId] actividad preseleccionada (desde escáner QR).
/// [isSubmitting]          true mientras se encola la operación.
final class OperationRegistrationReady extends OperationRegistrationState {
  final int workshopId;
  final List<Activity> activities;
  final List<WorkshopOperator> operators;
  final List<ProductionOrder> orders;
  final int? preselectedOrderId;
  final int? preselectedActivityId;
  final bool isSubmitting;

  const OperationRegistrationReady({
    required this.workshopId,
    required this.activities,
    required this.operators,
    required this.orders,
    this.preselectedOrderId,
    this.preselectedActivityId,
    this.isSubmitting = false,
  });

  OperationRegistrationReady copyWith({bool? isSubmitting}) =>
      OperationRegistrationReady(
        workshopId: workshopId,
        activities: activities,
        operators: operators,
        orders: orders,
        preselectedOrderId: preselectedOrderId,
        preselectedActivityId: preselectedActivityId,
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );

  @override
  List<Object?> get props => [
        workshopId,
        activities,
        operators,
        orders,
        preselectedOrderId,
        preselectedActivityId,
        isSubmitting,
      ];
}

/// Operación encolada con éxito.
/// [wasOffline] = true si no había conexión (quedó en cola de sync).
final class OperationRegistrationSuccess extends OperationRegistrationState {
  final bool wasOffline;

  const OperationRegistrationSuccess({this.wasOffline = false});

  @override
  List<Object?> get props => [wasOffline];
}

final class OperationRegistrationError extends OperationRegistrationState {
  final String message;

  const OperationRegistrationError(this.message);

  @override
  List<Object?> get props => [message];
}

final class OperationRegistrationEnrollmentRequired
    extends OperationRegistrationState {
  final int workshopId;
  final String message;

  const OperationRegistrationEnrollmentRequired({
    required this.workshopId,
    this.message =
        'Este dispositivo no está enrolado. Escanea el QR de vinculación para continuar.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}

final class OperationRegistrationDeviceRevoked
    extends OperationRegistrationState {
  final int workshopId;
  final String message;

  const OperationRegistrationDeviceRevoked({
    required this.workshopId,
    this.message =
        'Dispositivo revocado o inactivo. Contacta a tu administrador para reactivar el acceso.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}
