import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/core/config/app_config.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/shared/widgets/connectivity_banner.dart';

/// Shell principal con BottomNavigationBar persistente.
/// Envuelve todas las rutas del flujo autenticado.
///
/// Incluye:
/// - Banner de ambiente (dev/staging) en la parte superior.
/// - Banner de conectividad reactivo usando [NetworkInfo.onConnectivityChanged].
/// - FAB global para el scanner.
class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static final _items = <_NavItem>[
    const _NavItem(
      label: 'Inicio',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      route: AppRoutes.dashboard,
    ),
    const _NavItem(
      label: 'Talleres',
      icon: Icons.factory_outlined,
      activeIcon: Icons.factory,
      route: AppRoutes.workshops,
    ),
    const _NavItem(
      label: 'Perfil',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      route: AppRoutes.profile,
    ),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (int i = 0; i < _items.length; i++) {
      if (location.startsWith(_items[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);

    return Scaffold(
      body: Column(
        children: [
          // Banner de ambiente: solo visible en dev y staging
          if (!AppConfig.isProduction) const _EnvironmentBanner(),
          // Banner de conectividad reactivo
          StreamBuilder<bool>(
            stream: sl<NetworkInfo>().onConnectivityChanged,
            initialData: true,
            builder: (context, snapshot) {
              return ConnectivityBanner(isOnline: snapshot.data ?? true);
            },
          ),
          // Contenido principal
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          if (index != currentIndex) {
            context.go(_items[index].route);
          }
        },
        items: _items
            .map(
              (item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                activeIcon: Icon(item.activeIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
      // FAB global del scanner — accesible desde cualquier pantalla operacional
      floatingActionButton: _ScannerFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

// ─── Environment Banner ───────────────────────────────────────────────────────

class _EnvironmentBanner extends StatelessWidget {
  const _EnvironmentBanner();

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (AppConfig.environment) {
      AppEnvironment.development => ('▶ DESARROLLO', AppColors.secondary),
      AppEnvironment.staging => ('▶ STAGING', AppColors.info),
      AppEnvironment.production => ('', Colors.transparent),
    };

    if (label.isEmpty) return const SizedBox.shrink();

    return Material(
      color: color,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 16),
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// ─── Scanner FAB ─────────────────────────────────────────────────────────────

class _ScannerFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.push(AppRoutes.scanner),
      tooltip: 'Escanear QR / Código de barras',
      child: const Icon(Icons.qr_code_scanner),
    );
  }
}

// ─── Nav Item model ───────────────────────────────────────────────────────────

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}
