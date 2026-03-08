import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Interceptor de reintento para errores de red transitorios.
/// Implementa backoff exponencial para no saturar el servidor.
class RetryInterceptor extends Interceptor {
  final Dio _dio;
  final Logger _logger;
  final int maxRetries;

  RetryInterceptor(this._dio, this._logger, {this.maxRetries = 2});

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final retriesLeft = requestOptions.extra['retriesLeft'] as int? ?? maxRetries;

    final shouldRetry = _isRetryableError(err) && retriesLeft > 0;

    if (!shouldRetry) {
      return handler.next(err);
    }

    final attempt = maxRetries - retriesLeft + 1;
    final delay = Duration(milliseconds: 500 * attempt); // backoff simple

    _logger.w(
      'Reintento $attempt/$maxRetries para ${requestOptions.path} '
      'en ${delay.inMilliseconds}ms',
    );

    await Future.delayed(delay);

    requestOptions.extra['retriesLeft'] = retriesLeft - 1;

    try {
      final response = await _dio.fetch(requestOptions);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  bool _isRetryableError(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response?.statusCode != null && err.response!.statusCode! >= 500);
  }
}
