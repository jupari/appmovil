import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/core/network/interceptors/auth_interceptor.dart';
import 'package:sysworks_talleres/core/network/interceptors/retry_interceptor.dart';

/// Cliente HTTP centralizado basado en Dio.
/// Todos los datasources remotos usan esta instancia.
class ApiClient {
  late final Dio _dio;

  ApiClient({
    required SecureStorageService secureStorage,
    required Logger logger,
    required AuthInterceptor authInterceptor,
    bool enableLogging = false,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Orden de interceptores importa: auth → retry → logger
    _dio.interceptors.addAll([
      authInterceptor,
      RetryInterceptor(_dio, logger),
      if (enableLogging)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
        ),
    ]);
  }

  Dio get dio => _dio;

  // ─── Métodos de conveniencia ──────────────────────────────────────────────

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _execute(() => _dio.get<T>(
            path,
            queryParameters: queryParameters,
            options: options,
          ));

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _execute(() => _dio.post<T>(
            path,
            data: data,
            queryParameters: queryParameters,
            options: options,
          ));

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _execute(() => _dio.put<T>(path, data: data, options: options));

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _execute(() => _dio.patch<T>(path, data: data, options: options));

  Future<Response<T>> delete<T>(String path) =>
      _execute(() => _dio.delete<T>(path));

  Future<Response<T>> uploadFile<T>(
    String path, {
    required FormData formData,
    void Function(int, int)? onSendProgress,
  }) =>
      _execute(() => _dio.post<T>(
            path,
            data: formData,
            onSendProgress: onSendProgress,
            options: Options(
              headers: {'Content-Type': 'multipart/form-data'},
            ),
          ));

  // ─── Manejo centralizado de errores Dio → AppException ───────────────────

  Future<Response<T>> _execute<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  AppException _handleDioError(DioException e) {
    if (e.error is SessionExpiredException) {
      return const SessionExpiredException();
    }

    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown when e.message?.contains('SocketException') == true:
        return const NetworkException();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const TimeoutException();
      case DioExceptionType.badResponse:
        return _handleHttpError(e.response!);
      default:
        return ServerException(e.message ?? 'Error desconocido');
    }
  }

  AppException _handleHttpError(Response response) {
    final data = response.data;
    final errorCode = data is Map<String, dynamic>
        ? data['code'] as String?
        : null;

    switch (response.statusCode ?? 0) {
      case 401:
        return const SessionExpiredException();
      case 403:
        if (errorCode == 'DEVICE_NOT_ENROLLED' ||
            errorCode == 'DEVICE_UUID_REQUIRED') {
          return const DeviceNotEnrolledException();
        }
        if (errorCode == 'DEVICE_REVOKED') {
          return const DeviceRevokedException();
        }
        return const UnauthorizedException();
      case 422:
        final errors = _parseValidationErrors(response.data);
        return ValidationException(
          errors?['message'] as String? ?? 'Datos inválidos.',
          errors: errors?['errors'] as Map<String, List<String>>?,
        );
      case >= 500:
        return ServerException(
          'Error del servidor (${response.statusCode}).',
          response.statusCode,
        );
      default:
        return ServerException(
          response.data?['message'] as String? ?? 'Error inesperado.',
          response.statusCode,
        );
    }
  }

  Map<String, dynamic>? _parseValidationErrors(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    return null;
  }
}
