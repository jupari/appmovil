/// Objetos de navegación pasados via [GoRouterState.extra].
///
/// Definidos aquí (fuera de app_router.dart) para evitar
/// importaciones circulares con las páginas destino.
library;

/// Contexto que se pasa al lanzar el escáner desde una página.
class ScannerContext {
  final int workshopId;
  final int? orderId;

  const ScannerContext({required this.workshopId, this.orderId});
}

/// Argumentos para [RegisterOperationPage].
class RegisterOperationArgs {
  final int workshopId;
  final int? orderId;
  final String? scannedCode;

  const RegisterOperationArgs({
    required this.workshopId,
    this.orderId,
    this.scannedCode,
  });
}

/// Argumentos para [DamageRegistrationPage].
class DamageRegistrationArgs {
  final int workshopId;
  final int orderId;
  final String orderCode;

  const DamageRegistrationArgs({
    required this.workshopId,
    required this.orderId,
    required this.orderCode,
  });
}
