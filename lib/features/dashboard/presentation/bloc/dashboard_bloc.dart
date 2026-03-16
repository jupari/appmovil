import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/core/sync/domain/repositories/sync_queue_repository.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/repositories/orders_repository.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final OrdersRepository _ordersRepo;
  final SyncQueueRepository _syncQueueRepo;

  List<int> _workshopIds = [];

  DashboardBloc({
    required OrdersRepository ordersRepo,
    required SyncQueueRepository syncQueueRepo,
  })  : _ordersRepo = ordersRepo,
        _syncQueueRepo = syncQueueRepo,
        super(const DashboardInitial()) {
    on<DashboardLoadEvent>(_onLoad);
    on<DashboardRefreshEvent>(_onRefresh);
  }

  Future<void> _onLoad(
    DashboardLoadEvent event,
    Emitter<DashboardState> emit,
  ) async {
    _workshopIds = event.workshopIds;
    emit(const DashboardLoading());
    await _fetchStats(emit);
  }

  Future<void> _onRefresh(
    DashboardRefreshEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchStats(emit);
  }

  Future<void> _fetchStats(Emitter<DashboardState> emit) async {
    try {
      // Obtener órdenes de todos los talleres del usuario
      final allOrders = <ProductionOrder>[];
      for (final workshopId in _workshopIds) {
        final result = await _ordersRepo.getOrdersByWorkshop(workshopId);
        result.fold(
          (_) {},
          (orders) => allOrders.addAll(orders),
        );
      }

      // Contar operaciones registradas hoy desde la cola local
      final operationsToday =
          await _syncQueueRepo.countTodayByType('operation');

      // Prendas dañadas: sumar desde las órdenes del API (no la cola local)
      final damagesCount = allOrders.fold<int>(
        0,
        (sum, o) => sum + o.damagedUnits,
      );

      // Órdenes activas: todas las que no están terminadas ni canceladas
      final activeOrders = allOrders
          .where((o) => !o.status.isTerminal)
          .length;

      final accumulatedCost = allOrders.fold<double>(
        0,
        (sum, o) => sum + o.totalCost,
      );

      emit(DashboardLoaded(
        operationsToday: operationsToday,
        accumulatedCost: accumulatedCost,
        damagedGarments: damagesCount,
        activeOrders: activeOrders,
      ));
    } catch (e) {
      emit(DashboardError('Error cargando estadísticas: $e'));
    }
  }
}
