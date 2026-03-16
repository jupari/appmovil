import 'package:flutter/material.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';

/// Estado de una orden de producción.
enum OrderStatus {
  pending,
  inProgress,
  paused,
  completed,
  cancelled;

  static OrderStatus fromString(String value) => switch (value) {
        'pending' => OrderStatus.pending,
        'in_progress' => OrderStatus.inProgress,
        'paused' => OrderStatus.paused,
        'completed' => OrderStatus.completed,
        'cancelled' => OrderStatus.cancelled,
        _ => OrderStatus.pending,
      };

  String get label => switch (this) {
        OrderStatus.pending => 'Pendiente',
        OrderStatus.inProgress => 'En progreso',
        OrderStatus.paused => 'Pausado',
        OrderStatus.completed => 'Completado',
        OrderStatus.cancelled => 'Cancelado',
      };

  Color get color => switch (this) {
        OrderStatus.pending => AppColors.orderPending,
        OrderStatus.inProgress => AppColors.orderInProgress,
        OrderStatus.paused => AppColors.orderPaused,
        OrderStatus.completed => AppColors.orderCompleted,
        OrderStatus.cancelled => AppColors.orderCancelled,
      };

  bool get isActive =>
      this == OrderStatus.inProgress || this == OrderStatus.paused;

  bool get isTerminal =>
      this == OrderStatus.completed || this == OrderStatus.cancelled;

  /// Valor que se envía al API (snake_case).
  String get apiValue => switch (this) {
        OrderStatus.pending => 'pending',
        OrderStatus.inProgress => 'in_progress',
        OrderStatus.paused => 'paused',
        OrderStatus.completed => 'completed',
        OrderStatus.cancelled => 'cancelled',
      };

  /// Transiciones de estado permitidas desde este estado.
  List<OrderStatus> get allowedTransitions => switch (this) {
        OrderStatus.pending => [OrderStatus.inProgress, OrderStatus.cancelled],
        OrderStatus.inProgress => [OrderStatus.completed, OrderStatus.cancelled],
        OrderStatus.paused => [OrderStatus.inProgress, OrderStatus.cancelled],
        OrderStatus.completed => [],
        OrderStatus.cancelled => [],
      };
}
