import 'package:equatable/equatable.dart';

abstract class WorkshopsEvent extends Equatable {
  const WorkshopsEvent();

  @override
  List<Object?> get props => [];
}

/// Carga la lista de talleres accesibles.
class WorkshopsLoadEvent extends WorkshopsEvent {
  final bool forceRefresh;
  const WorkshopsLoadEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Pull-to-refresh en la lista de talleres.
class WorkshopsRefreshEvent extends WorkshopsEvent {
  const WorkshopsRefreshEvent();
}
