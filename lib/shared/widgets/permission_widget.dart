import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';

/// Renderiza [child] solo si el usuario autenticado tiene [permission].
///
/// Si no tiene el permiso y se provee [fallback], se muestra ese widget en su
/// lugar. Si [fallback] es null, no se renderiza nada.
///
/// Uso:
/// ```dart
/// PermissionWidget(
///   permission: AppPermissions.operationsCreate,
///   child: ElevatedButton(onPressed: _register, child: Text('Registrar')),
/// )
/// ```
class PermissionWidget extends StatelessWidget {
  final String permission;
  final Widget child;
  final Widget? fallback;

  const PermissionWidget({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) =>
          prev.runtimeType != curr.runtimeType ||
          (curr is AuthAuthenticated && prev is AuthAuthenticated &&
              curr.user != prev.user),
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        if (user != null && user.hasPermission(permission)) {
          return child;
        }
        return fallback ?? const SizedBox.shrink();
      },
    );
  }
}

/// Renderiza [child] solo si el usuario tiene AL MENOS UNO de los [permissions].
class AnyPermissionWidget extends StatelessWidget {
  final List<String> permissions;
  final Widget child;
  final Widget? fallback;

  const AnyPermissionWidget({
    super.key,
    required this.permissions,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) =>
          prev.runtimeType != curr.runtimeType ||
          (curr is AuthAuthenticated && prev is AuthAuthenticated &&
              curr.user != prev.user),
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        if (user != null && permissions.any(user.hasPermission)) {
          return child;
        }
        return fallback ?? const SizedBox.shrink();
      },
    );
  }
}

/// Renderiza [child] solo si el usuario tiene TODOS los [permissions].
class AllPermissionsWidget extends StatelessWidget {
  final List<String> permissions;
  final Widget child;
  final Widget? fallback;

  const AllPermissionsWidget({
    super.key,
    required this.permissions,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) =>
          prev.runtimeType != curr.runtimeType ||
          (curr is AuthAuthenticated && prev is AuthAuthenticated &&
              curr.user != prev.user),
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        if (user != null && permissions.every(user.hasPermission)) {
          return child;
        }
        return fallback ?? const SizedBox.shrink();
      },
    );
  }
}

/// Renderiza [child] solo si el usuario tiene acceso al [workshopId].
class WorkshopAccessWidget extends StatelessWidget {
  final int workshopId;
  final Widget child;
  final Widget? fallback;

  const WorkshopAccessWidget({
    super.key,
    required this.workshopId,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) =>
          prev.runtimeType != curr.runtimeType ||
          (curr is AuthAuthenticated && prev is AuthAuthenticated),
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        if (user != null && user.hasWorkshopAccess(workshopId)) {
          return child;
        }
        return fallback ?? const SizedBox.shrink();
      },
    );
  }
}
