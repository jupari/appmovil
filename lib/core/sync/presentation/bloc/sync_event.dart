import 'package:equatable/equatable.dart';

abstract class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

/// Carga el estado inicial de la cola al arrancar la app.
class SyncLoadStatsEvent extends SyncEvent {
  const SyncLoadStatsEvent();
}

/// Lanza un ciclo de sincronización manual (pull-to-sync, app foreground).
class SyncTriggerEvent extends SyncEvent {
  const SyncTriggerEvent();
}

/// Reintentar todos los items fallidos.
class SyncRetryFailedEvent extends SyncEvent {
  const SyncRetryFailedEvent();
}

/// Recarga estadísticas desde la DB (post-sync, post-enqueue).
class SyncRefreshStatsEvent extends SyncEvent {
  const SyncRefreshStatsEvent();
}
