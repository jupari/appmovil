import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sysworks_talleres/core/error/failures.dart';

import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/usecases/get_orders_by_workshop_usecase.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_event.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrdersByWorkshopUseCase _getOrdersByWorkshop;

  OrdersBloc({required GetOrdersByWorkshopUseCase getOrdersByWorkshop})
      : _getOrdersByWorkshop = getOrdersByWorkshop,
        super(const OrdersInitial()) {
    on<OrdersLoadEvent>(_onLoad);
    on<OrdersRefreshEvent>(_onRefresh);
  }

  Future<void> _onLoad(
    OrdersLoadEvent event,
    Emitter<OrdersState> emit,
  ) async {
    emit(const OrdersLoading());

    final result = await _getOrdersByWorkshop(
      GetOrdersByWorkshopParams(
        workshopId: event.workshopId,
        forceRefresh: event.forceRefresh,
      ),
    );

    result.fold(
      (failure) => emit(OrdersError(_mapFailure(failure))),
      (orders) =>
          emit(OrdersLoaded(orders: orders, workshopId: event.workshopId)),
    );
  }

  Future<void> _onRefresh(
    OrdersRefreshEvent event,
    Emitter<OrdersState> emit,
  ) async {
    final current = state is OrdersLoaded
        ? (state as OrdersLoaded).orders
        : <ProductionOrder>[];

    emit(OrdersRefreshing(current));

    final result = await _getOrdersByWorkshop(
      GetOrdersByWorkshopParams(
        workshopId: event.workshopId,
        forceRefresh: true,
      ),
    );

    result.fold(
      (failure) =>
          emit(OrdersError(_mapFailure(failure), stale: current)),
      (orders) =>
          emit(OrdersLoaded(orders: orders, workshopId: event.workshopId)),
    );
  }

  String _mapFailure(Failure failure) => switch (failure) {
        NetworkFailure() => 'Sin conexión. Mostrando datos guardados.',
        SessionExpiredFailure() =>
          'Tu sesión ha expirado. Inicia sesión nuevamente.',
        ServerFailure(:final message) => message,
        _ => 'Error al cargar las órdenes.',
      };
}
