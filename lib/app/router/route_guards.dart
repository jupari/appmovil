import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/permissions/permission_checker.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';

/// Guard que redirige basándose en el estado de autenticación.
class AuthRouteGuard {
  static String? redirect(BuildContext context, GoRouterState state) {
    final authState = context.read<AuthBloc>().state;
    final location = state.matchedLocation;
    final isOnLoginPage = location == AppRoutes.login;

    if (authState is AuthUnauthenticated ||
        authState is AuthSessionExpired ||
        authState is AuthInitial) {
      return isOnLoginPage ? null : AppRoutes.login;
    }

    if (authState is AuthAuthenticated && isOnLoginPage) {
      return AppRoutes.dashboard;
    }

    return null;
  }
}

/// Guard que verifica acceso a un taller específico.
/// Acepta el parámetro de ruta como `id` o `workshopId` (ambos son válidos
/// dependiendo del nivel de anidación en el router).
class WorkshopAccessGuard {
  static String? redirect(BuildContext context, GoRouterState state) {
    // El parámetro puede llamarse 'id' (nivel de detalle de taller)
    // o 'workshopId' (nivel de órdenes)
    final workshopIdStr =
        state.pathParameters['id'] ?? state.pathParameters['workshopId'];
    if (workshopIdStr == null) return AppRoutes.workshops;

    final workshopId = int.tryParse(workshopIdStr);
    if (workshopId == null) return AppRoutes.workshops;

    if (!sl<PermissionChecker>().hasWorkshopAccess(workshopId)) {
      return AppRoutes.workshops;
    }

    return null;
  }
}

/// Guard genérico para rutas que requieren un permiso específico.
/// [fallback] es la ruta a la que se redirige si no se tiene el permiso.
class PermissionGuard {
  static String? redirect(
    BuildContext context,
    GoRouterState state,
    String requiredPermission, {
    String fallback = AppRoutes.dashboard,
  }) {
    if (!sl<PermissionChecker>().hasPermission(requiredPermission)) {
      return fallback;
    }
    return null;
  }
}

/// Rutas nombradas de la aplicación.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String workshops = '/workshops';
  static const String workshopDetail = '/workshops/:id';
  static const String orders = '/workshops/:id/orders/:orderId';
  static const String profile = '/profile';
  static const String scanner = '/scanner';
  static const String registerOperation = '/register-operation';
  static const String damageReport = '/damage-report';

  static String workshopDetailPath(int id) => '/workshops/$id';
  static String orderDetailPath(int workshopId, int orderId) =>
      '/workshops/$workshopId/orders/$orderId';
}
