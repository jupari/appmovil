import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';

/// Interceptor de autenticación JWT con:
/// 1. Inyección del Bearer token en cada petición.
/// 2. Refresh automático al recibir 401, con reintentos encolados.
/// 3. Resolución de race condition: si varias peticiones reciben 401
///    simultáneamente, solo una dispara el refresh; las demás esperan.
/// 4. Callback [onSessionExpired] para notificar al AuthBloc sin
///    crear dependencia directa de flutter_bloc en la capa de red.
class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Logger _logger;

  /// Llamado cuando el refresh falla — el AuthBloc emite
  /// [AuthSessionExpired] desde DI sin que la red conozca BLoC.
  final VoidCallback? onSessionExpired;

  // ─── Control de concurrencia para refresh ────────────────────────────
  bool _isRefreshing = false;

  /// Completer compartido: todos los callers concurrentes esperan el
  /// mismo Future y reciben el nuevo token cuando el refresh termina.
  Completer<String>? _refreshCompleter;

  AuthInterceptor(
    this._secureStorage,
    this._logger, {
    this.onSessionExpired,
  });

  // ─── Request ─────────────────────────────────────────────────────────

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthEndpoint(options.path)) {
      return handler.next(options);
    }

    final token = await _secureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    final deviceUuid = await _secureStorage.getDeviceUuid();
    if (deviceUuid != null && deviceUuid.trim().isNotEmpty) {
      options.headers['X-Device-UUID'] = deviceUuid.trim();
    }

    handler.next(options);
  }

  // ─── Error ───────────────────────────────────────────────────────────

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final is401 = err.response?.statusCode == 401;
    final isAuthPath = _isAuthEndpoint(err.requestOptions.path);

    if (!is401 || isAuthPath) {
      return handler.next(err);
    }

    try {
      final newToken = await _getOrRefreshToken();
      final response = await _retryWithToken(err.requestOptions, newToken);
      return handler.resolve(response);
    } on SessionExpiredException {
      _logger.w('Sesión expirada — no fue posible renovar el token.');
      onSessionExpired?.call();
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: const SessionExpiredException(),
          type: DioExceptionType.unknown,
          response: err.response,
        ),
      );
    } catch (e) {
      return handler.next(err);
    }
  }

  // ─── Cola de refresh con Completer ────────────────────────────────────

  /// Garantiza que solo haya un refresh en curso aunque lleguen múltiples
  /// peticiones simultáneas con 401.
  Future<String> _getOrRefreshToken() async {
    if (_isRefreshing) {
      _logger.d('[Auth] Refresh ya en curso — esperando resultado...');
      return _refreshCompleter!.future;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<String>();
    _logger.d('[Auth] Iniciando refresh de token...');

    try {
      final newToken = await _doRefresh();
      await _secureStorage.updateAccessToken(newToken);
      _refreshCompleter!.complete(newToken);
      _logger.d('[Auth] Token renovado correctamente.');
      return newToken;
    } catch (e) {
      _refreshCompleter!.completeError(const SessionExpiredException());
      throw const SessionExpiredException();
    } finally {
      _isRefreshing = false;
      _refreshCompleter = null;
    }
  }

  Future<String> _doRefresh() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) throw const SessionExpiredException();

    // Instancia Dio sin interceptores para evitar bucle infinito
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    try {
      final response = await dio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      final token = response.data['access_token'] as String?;
      if (token == null || token.isEmpty) throw const SessionExpiredException();
      return token;
    } catch (_) {
      throw const SessionExpiredException();
    }
  }

  Future<Response<dynamic>> _retryWithToken(
    RequestOptions options,
    String token,
  ) {
    final retryOptions = options.copyWith(
      headers: {
        ...Map<String, dynamic>.from(options.headers),
        'Authorization': 'Bearer $token',
      },
    );
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
    return dio.fetch(retryOptions);
  }

  bool _isAuthEndpoint(String path) =>
      path.contains(ApiEndpoints.login) ||
      path.contains(ApiEndpoints.refreshToken);
}
