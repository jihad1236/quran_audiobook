import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Thin wrapper around [Dio] that maps transport errors to the app's
/// infrastructure exceptions. Created once in DI.
class DioClient {
  DioClient(this._dio);

  final Dio _dio;

  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) => _guard(
    () => _dio.get<T>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) => _guard(
    () => _dio.post<T>(path, data: data, queryParameters: queryParameters),
  );

  Future<void> downloadFile(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) => _guard(
    () => _dio.download(
      urlPath,
      savePath,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
    ),
  );

  Future<R> _guard<R>(Future<R> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Exception _map(DioException error) {
    final status = error.response?.statusCode;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const NetworkException(
          'Connection timed out. Please check your internet.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'No internet connection. Using offline data.',
        );
      case DioExceptionType.badResponse:
        final data = error.response?.data;
        final msg = data is Map ? data['message']?.toString() : null;
        return ServerException(msg ?? 'Server error ($status).', status);
      case DioExceptionType.cancel:
        return const ServerException('Request cancelled.');
      default:
        return ServerException(error.message ?? 'Unexpected network error.');
    }
  }
}
