import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:sysworks_talleres/core/sync/sync_manager.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_activities_usecase.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_operators_usecase.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/repositories/orders_repository.dart';
import 'package:sysworks_talleres/features/operation_registration/domain/entities/operation_submission.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_event.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_state.dart';

class OperationRegistrationBloc
    extends Bloc<OperationRegistrationEvent, OperationRegistrationState> {
  final GetActivitiesUseCase _getActivities;
  final OrdersRepository _ordersRepo;
  final SyncManager _syncManager;

  static const _uuid = Uuid();

  OperationRegistrationBloc({
    required GetActivitiesUseCase getActivities,
    required GetOperatorsUseCase getOperators,
    required OrdersRepository ordersRepo,
    required SyncManager syncManager,
  })  : _getActivities = getActivities,
        _ordersRepo = ordersRepo,
        _syncManager = syncManager,
        super(const OperationRegistrationInitial()) {
    on<LoadCatalogEvent>(_onLoadCatalog);
    on<SubmitOperationEvent>(_onSubmit);
  }

  Future<void> _onLoadCatalog(
    LoadCatalogEvent event,
    Emitter<OperationRegistrationState> emit,
  ) async {
    emit(const OperationRegistrationLoading());

    final activitiesResult = await _getActivities();
    final operatorsResult =
        await _ordersRepo.getWorkshopOperators(event.workshopId);
    final ordersResult =
        await _ordersRepo.getOrdersByWorkshop(event.workshopId);

    final requiresRevocation = ordersResult.fold(
      (failure) => failure is DeviceRevokedFailure,
      (_) => false,
    );
    if (requiresRevocation) {
      emit(OperationRegistrationDeviceRevoked(workshopId: event.workshopId));
      return;
    }

    final requiresEnrollment = ordersResult.fold(
      (failure) => failure is DeviceNotEnrolledFailure,
      (_) => false,
    );
    if (requiresEnrollment) {
      emit(OperationRegistrationEnrollmentRequired(workshopId: event.workshopId));
      return;
    }

    // Si falla catálogo (sin caché y sin conexión), mostrar error
    if (activitiesResult.isLeft() && operatorsResult.isLeft()) {
      emit(const OperationRegistrationError(
        'No se pudo cargar el catálogo. Verifica tu conexión e intenta de nuevo.',
      ));
      return;
    }

    final activities =
        activitiesResult.fold((_) => <Activity>[], (a) => a);
    final operators =
        operatorsResult.fold((_) => <WorkshopOperator>[], (o) => o);
    final rawOrders =
        ordersResult.fold((_) => <ProductionOrder>[], (o) => o);

    // Enriquecer órdenes con detalle (trae required_activities)
    final orders = <ProductionOrder>[];
    for (final order in rawOrders) {
      if (order.requiredActivities.isEmpty) {
        final detailResult = await _ordersRepo.getOrderDetail(order.id);
        detailResult.fold(
          (_) => orders.add(order),
          (detailed) => orders.add(detailed),
        );
      } else {
        orders.add(order);
      }
    }

    for (final order in orders) {
      debugPrint('[OpRegBloc] Orden ${order.orderCode} → '
          '${order.requiredActivities.length} actividades requeridas: '
          '${order.requiredActivities.map((a) => a.name).join(', ')}');
    }
    debugPrint('[OpRegBloc] Catálogo global: ${activities.length} actividades');
    debugPrint('[OpRegBloc] Operadores del taller ${event.workshopId}: '
        '${operators.length} → ${operators.map((o) => o.name).join(', ')}');

    // Intentar preseleccionar actividad desde el código escaneado
    int? preselectedActivity;
    if (event.scannedCode != null) {
      preselectedActivity = _resolveActivityFromCode(
        event.scannedCode!,
        activities,
      );
    }

    emit(OperationRegistrationReady(
      workshopId: event.workshopId,
      activities: activities,
      operators: operators,
      orders: orders,
      preselectedOrderId: event.preselectedOrderId,
      preselectedActivityId: preselectedActivity,
    ));
  }

  /// Resuelve el id de una actividad a partir de un código escaneado.
  /// Soporta:
  ///  - `swt://op/{id}` — código QR propio de SysWorks
  ///  - Número plano — id numérico directo
  int? _resolveActivityFromCode(String code, List<Activity> activities) {
    int? id;

    if (code.startsWith('swt://op/')) {
      id = int.tryParse(code.substring('swt://op/'.length));
    } else {
      id = int.tryParse(code);
    }

    if (id != null && activities.any((a) => a.id == id)) return id;
    return null;
  }

  Future<void> _onSubmit(
    SubmitOperationEvent event,
    Emitter<OperationRegistrationState> emit,
  ) async {
    if (state is! OperationRegistrationReady) return;
    final ready = state as OperationRegistrationReady;

    emit(ready.copyWith(isSubmitting: true));

    try {
      final localId = _uuid.v4();
      final submission = OperationSubmission(
        workshopId: ready.workshopId,
        orderId: event.orderId,
        activityId: event.activityId,
        operatorId: event.operatorId,
        quantity: event.quantity,
        registeredAt: DateTime.now(),
      );

      await _syncManager.enqueue(
        entityType: 'operation',
        entityLocalId: localId,
        action: 'create',
        payload: submission.toJson(),
      );

      // Intentar sincronizar de inmediato (offline-first: puede fallar)
      final result = await _syncManager.processQueue();

      if (result.deviceRevoked) {
        emit(OperationRegistrationDeviceRevoked(workshopId: ready.workshopId));
        return;
      }

      if (result.deviceNotEnrolled) {
        emit(OperationRegistrationEnrollmentRequired(workshopId: ready.workshopId));
        return;
      }

      emit(OperationRegistrationSuccess(
        wasOffline: result.wasOffline || result.allFailed,
      ));
    } catch (e) {
      emit(OperationRegistrationError('Error al guardar la operación: $e'));
    }
  }
}
