import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/app/router/app_router.dart';
import 'package:sysworks_talleres/app/theme/app_theme.dart';
import 'package:sysworks_talleres/core/config/app_config.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/permissions/permission_checker.dart';
import 'package:sysworks_talleres/core/router/go_router_refresh_stream.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_bloc.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';
import 'package:sysworks_talleres/features/auth/presentation/widgets/session_expired_dialog.dart';


/// Root de la aplicación como StatefulWidget para poder crear el
/// GoRouter con referencia al stream del AuthBloc (evita el
/// stub ChangeNotifier que no reaccionaba a cambios de estado).
class SysWorksApp extends StatefulWidget {
  const SysWorksApp({super.key});

  @override
  State<SysWorksApp> createState() => _SysWorksAppState();
}

class _SysWorksAppState extends State<SysWorksApp> {
  late final AuthBloc _authBloc;
  late final SyncBloc _syncBloc;
  late final GoRouterRefreshStream _routerRefreshStream;

  @override
  void initState() {
    super.initState();
    // AuthBloc es lazy singleton en DI — siempre la misma instancia
    _authBloc = sl<AuthBloc>()..add(const AuthCheckSessionEvent());
    _syncBloc = sl<SyncBloc>()..add(const SyncLoadStatsEvent());
    _routerRefreshStream = GoRouterRefreshStream(_authBloc.stream);
  }

  @override
  void dispose() {
    _routerRefreshStream.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SyncBloc>.value(value: _syncBloc),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        // Listener global: sincroniza PermissionChecker y maneja sesión expirada
        listener: (context, state) {
          final checker = sl<PermissionChecker>();

          if (state is AuthAuthenticated) {
            // Cargar permisos del usuario en memoria para verificaciones síncronas
            checker.setUser(state.user);
            // Refrescar estadísticas de sync al autenticar
            context.read<SyncBloc>().add(const SyncRefreshStatsEvent());
          } else if (state is AuthUnauthenticated ||
              state is AuthSessionExpired) {
            // Limpiar permisos al cerrar sesión o expirar
            checker.clear();
          }

          if (state is AuthSessionExpired) {
            SessionExpiredDialog.show(context);
          }
        },
        child: MaterialApp.router(
          title: AppConfig.appTitle,
          debugShowCheckedModeBanner: AppConfig.isDevelopment,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          routerConfig: AppRouter.createRouter(_routerRefreshStream),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es'),
            Locale('es', 'CO'),
            Locale('en'),
          ],
          locale: const Locale('es', 'CO'),
        ),
      ),
    );
  }
}
