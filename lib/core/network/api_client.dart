import '../error/exceptions.dart';
import 'dio_client.dart';

typedef Json = Map<String, dynamic>;

/// UmmahAPI envelope handling (`{success, data, message}`) with a small
/// in-memory GET cache. Remote data sources of every feature use this instead
/// of talking to Dio directly.
class ApiClient {
  ApiClient(this._dio);

  final DioClient _dio;
  final Map<String, dynamic> _cache = {};

  Future<dynamic> getData(
    String path, {
    Map<String, dynamic>? query,
    bool cache = true,
  }) async {
    final key = '$path?${query ?? ''}';
    if (cache && _cache.containsKey(key)) return _cache[key];
    final res = await _dio.get<dynamic>(path, queryParameters: query);
    final data = _unwrap(res.data);
    if (cache) _cache[key] = data;
    return data;
  }

  Future<Json> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool cache = true,
  }) async => Json.from(await getData(path, query: query, cache: cache) as Map);

  Future<Json> postJson(String path, Json body) async {
    final res = await _dio.post<dynamic>(path, data: body);
    return Json.from(_unwrap(res.data) as Map);
  }

  dynamic _unwrap(dynamic body) {
    if (body is! Map || body['success'] != true) {
      throw ServerException(
        body is Map ? '${body['message'] ?? 'Request failed'}' : 'Bad response',
      );
    }
    return body['data'];
  }
}
