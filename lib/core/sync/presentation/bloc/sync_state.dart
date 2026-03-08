import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/core/sync/domain/entities/sync_stats.dart';

sealed class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial — aún no se cargaron estadísticas.
final class SyncInitial extends SyncState {
  const SyncInitial();
}

/// Estadísticas cargadas. [isSyncing] indica si hay un ciclo en curso.
final class SyncLoaded extends SyncState {
  final SyncStats stats;
  final bool isSyncing;

  const SyncLoaded({required this.stats, this.isSyncing = false});

  SyncLoaded copyWith({SyncStats? stats, bool? isSyncing}) => SyncLoaded(
        stats: stats ?? this.stats,
        isSyncing: isSyncing ?? this.isSyncing,
      );

  @override
  List<Object?> get props => [stats, isSyncing];
}

/// Error cargando estadísticas — improbable pero posible si SQLite falla.
final class SyncError extends SyncState {
  final String message;
  const SyncError(this.message);

  @override
  List<Object?> get props => [message];
}
