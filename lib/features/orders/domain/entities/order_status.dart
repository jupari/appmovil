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
}
