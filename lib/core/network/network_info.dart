import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Abstracción para verificar conectividad real a internet.
/// No depende del Wi-Fi o datos del dispositivo, sino de conectividad real.
abstract interface class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

final class NetworkInfoImpl implements NetworkInfo {
  final InternetConnection _checker;

  const NetworkInfoImpl(this._checker);

  @override
  Future<bool> get isConnected => _checker.hasInternetAccess;

  @override
  Stream<bool> get onConnectivityChanged =>
      _checker.onStatusChange.map(
        (status) => status == InternetStatus.connected,
      );
}
