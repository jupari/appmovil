/// Resultado del chequeo del estado de enrolamiento del dispositivo.
class DeviceStatus {
  /// true si el dispositivo tiene algún registro en el servidor.
  final bool enrolled;

  /// true si el registro está activo (puede ver órdenes y registrar).
  final bool active;

  /// Valor crudo del campo status: 'active' | 'blocked' | 'revoked' | null.
  final String? status;

  const DeviceStatus({
    required this.enrolled,
    required this.active,
    this.status,
  });
}
