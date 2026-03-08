import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';
import 'package:sysworks_talleres/features/auth/presentation/pages/login_page.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/pages/damage_registration_page.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/pages/register_operation_page.dart';
import 'package:sysworks_talleres/features/orders/presentation/pages/order_detail_page.dart';
import 'package:sysworks_talleres/features/profile/presentation/pages/profile_page.dart';
import 'package:sysworks_talleres/features/scanner/presentation/pages/scanner_page.dart';
import 'package:sysworks_talleres/features/workshops/presentation/pages/workshop_detail_page.dart';
import 'package:sysworks_talleres/features/workshops/presentation/pages/workshops_page.dart';
import 'package:sysworks_talleres/shared/widgets/main_shell.dart';
import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';

abstract final class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  /// Factory: recibe el [refreshListenable] que proviene del stream
  /// del [AuthBloc], garantizando que el router reaccione a cada cambio
  /// de estado de autenticación.
  static GoRouter createRouter(ChangeNotifier refreshListenable) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: false,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        final authState = context.read<AuthBloc>().state;
        final location = state.matchedLocation;

        // Mientras se verifica la sesión, mostrar splash
        if (authState is AuthInitial || authState is AuthCheckingSession) {
          return location == AppRoutes.splash ? null : AppRoutes.splash;
        }

        return AuthRouteGuard.redirect(context, state);
      },
      routes: [
        // ─── Splash ──────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, __) => const _SplashScreen(),
        ),

        // ─── Login ───────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const LoginPage(),
        ),

        // ─── Shell principal con BottomNavigationBar ───────────────────
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            // Dashboard
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (_, __) => const DashboardPage(),
            ),

            // Talleres
            GoRoute(
              path: AppRoutes.workshops,
              builder: (_, __) => const WorkshopsPage(),
              routes: [
                // Detalle de taller (protegido por acceso al workshop)
                GoRoute(
                  path: ':id',
                  redirect: WorkshopAccessGuard.redirect,
                  builder: (_, state) => WorkshopDetailPage(
                    workshopId: int.parse(state.pathParameters['id']!),
                  ),
                  routes: [
                    // Detalle de orden
                    GoRoute(
                      path: 'orders/:orderId',
                      redirect: WorkshopAccessGuard.redirect,
                      builder: (_, state) => OrderDetailPage(
                        workshopId:
                            int.parse(state.pathParameters['id']!),
                        orderId:
                            int.parse(state.pathParameters['orderId']!),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Perfil
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => const ProfilePage(),
            ),
          ],
        ),

        // ─── Scanner — modal sobre el Shell ──────────────────────────────
        GoRoute(
          path: AppRoutes.scanner,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, state) => ScannerPage(
            scannerContext: state.extra as ScannerContext?,
          ),
        ),

        // ─── Registro de operación — modal sobre el Shell ─────────────────
        GoRoute(
          path: AppRoutes.registerOperation,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, state) => RegisterOperationPage(
            args: state.extra as RegisterOperationArgs,
          ),
        ),

        // ─── Reporte de daño — modal sobre el Shell ───────────────────────
        GoRoute(
          path: AppRoutes.damageReport,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, state) => DamageRegistrationPage(
            args: state.extra as DamageRegistrationArgs,
          ),
        ),
      ],
      errorBuilder: (_, state) => _ErrorPage(error: state.error),
    );
  }
}

// ─── Splash: aguarda al AuthBloc; el redirect se encarga de navegar ──────────

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 3,
        ),
      ),
    );
  }
}

class _ErrorPage extends StatelessWidget {
  final Exception? error;
  const _ErrorPage({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Página no encontrada.\n${error?.toString() ?? ''}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
