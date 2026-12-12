import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'api_endpoints.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class DioClient {
  DioClient({Dio? dio, bool useMockMode = false})
    : _useMockMode = useMockMode,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: const {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Only UmmahAPI gets the key; audio CDNs (downloads) never do.
          if (options.uri.host.endsWith(ApiConfig.host)) {
            options.headers['X-API-Key'] = ApiConfig.apiKey;
            options.headers['Authorization'] = 'Bearer ${ApiConfig.apiKey}';
            options.queryParameters['apikey'] = ApiConfig.apiKey;
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final bool _useMockMode;

  bool get isMockMode => _useMockMode;
  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> downloadFile(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException error) {
    final status = error.response?.statusCode;
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'Connection timed out. Please check your internet.',
      DioExceptionType.connectionError =>
        'No internet connection. Using offline data.',
      DioExceptionType.badResponse =>
        (error.response?.data is Map
                ? (error.response!.data as Map)['message']?.toString()
                : null) ??
            'Server error (${error.response?.statusCode}).',
      DioExceptionType.cancel => 'Request cancelled.',
      _ => error.message ?? 'Unexpected network error.',
    };
    return ApiException(message, statusCode: status);
  }
}
