import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/core/sync/sync_manager.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_event.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final SyncManager _syncManager;

  SyncBloc({required SyncManager syncManager})
      : _syncManager = syncManager,
        super(const SyncInitial()) {
    on<SyncLoadStatsEvent>(_onLoadStats);
    on<SyncTriggerEvent>(_onTrigger);
    on<SyncRetryFailedEvent>(_onRetryFailed);
    on<SyncRefreshStatsEvent>(_onRefreshStats);
  }

  Future<void> _onLoadStats(
    SyncLoadStatsEvent event,
    Emitter<SyncState> emit,
  ) async {
    try {
      final stats = await _syncManager.getStats();
      emit(SyncLoaded(stats: stats));
    } catch (e) {
      emit(SyncError('No se pudo cargar el estado de sync: $e'));
    }
  }

  Future<void> _onTrigger(
    SyncTriggerEvent event,
    Emitter<SyncState> emit,
  ) async {
    final currentStats = state is SyncLoaded
        ? (state as SyncLoaded).stats
        : await _syncManager.getStats();

    emit(SyncLoaded(stats: currentStats, isSyncing: true));

    try {
      await _syncManager.processQueue();
      final updated = await _syncManager.getStats();
      emit(SyncLoaded(stats: updated));
    } catch (e) {
      // Mantenemos los stats anteriores al fallar
      emit(SyncLoaded(stats: currentStats));
    }
  }

  Future<void> _onRetryFailed(
    SyncRetryFailedEvent event,
    Emitter<SyncState> emit,
  ) async {
    await _syncManager.retryFailed();
    final updated = await _syncManager.getStats();
    emit(SyncLoaded(stats: updated));
    // Lanzar sync inmediatamente después de resetear
    add(const SyncTriggerEvent());
  }

  Future<void> _onRefreshStats(
    SyncRefreshStatsEvent event,
    Emitter<SyncState> emit,
  ) async {
    try {
      final stats = await _syncManager.getStats();
      final isSyncing =
          state is SyncLoaded ? (state as SyncLoaded).isSyncing : false;
      emit(SyncLoaded(stats: stats, isSyncing: isSyncing));
    } catch (_) {
      // Silencioso — el estado anterior se mantiene
    }
  }
}
