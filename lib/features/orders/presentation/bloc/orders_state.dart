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
