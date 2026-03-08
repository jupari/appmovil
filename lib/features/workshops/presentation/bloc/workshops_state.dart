import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';

sealed class WorkshopsState extends Equatable {
  const WorkshopsState();

  @override
  List<Object?> get props => [];
}

final class WorkshopsInitial extends WorkshopsState {
  const WorkshopsInitial();
}

final class WorkshopsLoading extends WorkshopsState {
  const WorkshopsLoading();
}

/// Cargando en background (pull-to-refresh): se muestran datos anteriores
/// mientras se actualiza.
final class WorkshopsRefreshing extends WorkshopsState {
  final List<Workshop> current;
  const WorkshopsRefreshing(this.current);

  @override
  List<Object?> get props => [current];
}

final class WorkshopsLoaded extends WorkshopsState {
  final List<Workshop> workshops;
  const WorkshopsLoaded(this.workshops);

  @override
  List<Object?> get props => [workshops];
}

final class WorkshopsError extends WorkshopsState {
  final String message;
  /// Si hay datos cacheados, se pueden mostrar aunque haya error de red.
  final List<Workshop>? stale;
  const WorkshopsError(this.message, {this.stale});

  @override
  List<Object?> get props => [message, stale];
}
