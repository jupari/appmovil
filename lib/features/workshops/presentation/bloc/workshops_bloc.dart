import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/usecases/get_workshops_usecase.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_event.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_state.dart';

class WorkshopsBloc extends Bloc<WorkshopsEvent, WorkshopsState> {
  final GetWorkshopsUseCase _getWorkshops;

  WorkshopsBloc({required GetWorkshopsUseCase getWorkshops})
      : _getWorkshops = getWorkshops,
        super(const WorkshopsInitial()) {
    on<WorkshopsLoadEvent>(_onLoad);
    on<WorkshopsRefreshEvent>(_onRefresh);
  }

  Future<void> _onLoad(
    WorkshopsLoadEvent event,
    Emitter<WorkshopsState> emit,
  ) async {
    emit(const WorkshopsLoading());

    final result = await _getWorkshops(
      GetWorkshopsParams(forceRefresh: event.forceRefresh),
    );

    result.fold(
      (failure) => emit(WorkshopsError(_mapFailure(failure))),
      (workshops) => emit(WorkshopsLoaded(workshops)),
    );
  }

  Future<void> _onRefresh(
    WorkshopsRefreshEvent event,
    Emitter<WorkshopsState> emit,
  ) async {
    final current = state is WorkshopsLoaded
        ? (state as WorkshopsLoaded).workshops
        : <Workshop>[];

    emit(WorkshopsRefreshing(current));

    final result = await _getWorkshops(
      const GetWorkshopsParams(forceRefresh: true),
    );

    result.fold(
      (failure) => emit(WorkshopsError(_mapFailure(failure), stale: current)),
      (workshops) => emit(WorkshopsLoaded(workshops)),
    );
  }

  String _mapFailure(Failure failure) => switch (failure) {
        NetworkFailure() => 'Sin conexión. Mostrando datos guardados.',
        SessionExpiredFailure() =>
          'Tu sesión ha expirado. Inicia sesión nuevamente.',
        UnauthorizedFailure() => 'No tienes permiso para ver los talleres.',
        ServerFailure(:final message) => message,
        _ => 'Error al cargar los talleres.',
      };
}
