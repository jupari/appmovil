import 'dart:async';
import 'package:flutter/widgets.dart';

/// Adapta cualquier [Stream] a un [ChangeNotifier] que GoRouter
/// usa como [refreshListenable] para re-evaluar redirects cuando
/// el estado de autenticación cambia.
///
/// Ejemplo de uso en AppRouter:
/// ```dart
/// GoRouter(
///   refreshListenable: GoRouterRefreshStream(authBloc.stream),
///   ...
/// )
/// ```
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    // Notificar inmediatamente para que GoRouter evalúe el estado inicial
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
