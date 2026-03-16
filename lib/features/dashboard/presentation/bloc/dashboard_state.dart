import 'package:equatable/equatable.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardLoaded extends DashboardState {
  final int operationsToday;
  final double accumulatedCost;
  final int damagedGarments;
  final int activeOrders;

  const DashboardLoaded({
    required this.operationsToday,
    required this.accumulatedCost,
    required this.damagedGarments,
    required this.activeOrders,
  });

  @override
  List<Object?> get props => [
        operationsToday,
        accumulatedCost,
        damagedGarments,
        activeOrders,
      ];
}

final class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
