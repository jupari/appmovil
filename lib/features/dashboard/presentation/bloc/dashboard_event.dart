import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Carga las estadísticas del dashboard al entrar a la pantalla.
class DashboardLoadEvent extends DashboardEvent {
  final List<int> workshopIds;

  const DashboardLoadEvent({required this.workshopIds});

  @override
  List<Object?> get props => [workshopIds];
}

/// Refresca las estadísticas (pull-to-refresh o después de registrar operación).
class DashboardRefreshEvent extends DashboardEvent {
  const DashboardRefreshEvent();
}
