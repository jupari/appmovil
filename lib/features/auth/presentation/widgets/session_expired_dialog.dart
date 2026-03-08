import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';

/// Diálogo modal que aparece cuando la sesión expira durante el uso de la app.
/// Se muestra desde el [BlocListener] global en [SysWorksApp] y lleva
/// al usuario a Login de forma no intrusiva, explicando que sus
/// operaciones offline están a salvo.
class SessionExpiredDialog {
  SessionExpiredDialog._();

  static Future<void> show(BuildContext context) async {
    // Evitar mostrar múltiples diálogos superpuestos
    if (!context.mounted) return;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.lock_clock_outlined,
          color: AppColors.warning,
          size: 40,
        ),
        title: const Text('Sesión expirada'),
        content: const Text(
          'Tu sesión ha expirado por seguridad.\n\n'
          'No te preocupes — todas las operaciones que registraste '
          'sin conexión están guardadas y se sincronizarán automáticamente '
          'cuando inicies sesión de nuevo.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // El AuthBloc ya emitió AuthSessionExpired,
              // GoRouter redirigirá automáticamente via refreshListenable.
              // Forzamos el logout para limpiar datos en memoria.
              context.read<AuthBloc>().add(const AuthLogoutEvent());
            },
            icon: const Icon(Icons.login),
            label: const Text('Iniciar sesión'),
          ),
        ],
      ),
    );
  }
}
