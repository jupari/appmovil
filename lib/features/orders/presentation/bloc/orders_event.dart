import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

/// Carga órdenes de un taller específico.
class OrdersLoadEvent extends OrdersEvent {
  final int workshopId;
  final bool forceRefresh;
  const OrdersLoadEvent({required this.workshopId, this.forceRefresh = false});

  @override
  List<Object?> get props => [workshopId, forceRefresh];
}

/// Pull-to-refresh en la lista de órdenes.
class OrdersRefreshEvent extends OrdersEvent {
  final int workshopId;
  const OrdersRefreshEvent({required this.workshopId});

  @override
  List<Object?> get props => [workshopId];
}

/// Cambia el estado de una orden (pending → in_progress → completed).
class OrdersUpdateStatusEvent extends OrdersEvent {
  final int orderId;
  final String newStatus;
  final int workshopId;
  const OrdersUpdateStatusEvent({
    required this.orderId,
    required this.newStatus,
    required this.workshopId,
  });

  @override
  List<Object?> get props => [orderId, newStatus, workshopId];
}
