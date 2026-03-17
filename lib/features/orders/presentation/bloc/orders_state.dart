import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';

sealed class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

final class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

final class OrdersRefreshing extends OrdersState {
  final List<ProductionOrder> current;
  const OrdersRefreshing(this.current);

  @override
  List<Object?> get props => [current];
}

final class OrdersLoaded extends OrdersState {
  final List<ProductionOrder> orders;
  final int workshopId;
  const OrdersLoaded({required this.orders, required this.workshopId});

  @override
  List<Object?> get props => [orders, workshopId];
}

final class OrdersError extends OrdersState {
  final String message;
  final List<ProductionOrder>? stale;
  const OrdersError(this.message, {this.stale});

  @override
  List<Object?> get props => [message, stale];
}

final class OrdersEnrollmentRequired extends OrdersState {
  final int workshopId;
  final String message;

  const OrdersEnrollmentRequired({
    required this.workshopId,
    this.message =
        'Este dispositivo no está enrolado. Escanea el QR de vinculación para continuar.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}

final class OrdersDeviceRevoked extends OrdersState {
  final int workshopId;
  final String message;

  const OrdersDeviceRevoked({
    required this.workshopId,
    this.message =
        'Dispositivo revocado o inactivo. Contacta a tu administrador para reactivar el acceso.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}

/// Mientras se envía el PATCH de cambio de estado.
final class OrdersUpdatingStatus extends OrdersState {
  final List<ProductionOrder> current;
  const OrdersUpdatingStatus(this.current);

  @override
  List<Object?> get props => [current];
}

/// Transición de estado falló — estado efímero para mostrar SnackBar.
final class OrdersStatusUpdateFailed extends OrdersState {
  final String message;
  const OrdersStatusUpdateFailed(this.message);

  @override
  List<Object?> get props => [message];
}
