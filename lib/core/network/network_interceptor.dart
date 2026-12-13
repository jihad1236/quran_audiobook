import 'package:dio/dio.dart';

/// Attaches credentials to requests for [apiHost] only (audio CDNs used for
/// downloads must never receive the key).
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor({required this.apiKey, required this.apiHost});

  final String apiKey;
  final String apiHost;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.uri.host.endsWith(apiHost)) {
      options.headers['X-API-Key'] = apiKey;
      options.headers['Authorization'] = 'Bearer $apiKey';
      options.queryParameters['apikey'] = apiKey;
    }
    handler.next(options);
  }
}
