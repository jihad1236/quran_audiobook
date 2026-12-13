import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_interceptor.dart';
import '../../../core/storage/local_storage.dart';
import '../../config/app_config.dart';

dynamic _parseJson(String text) => jsonDecode(text);

Future<dynamic> _decodeJson(String text) =>
    text.length > 16384 ? compute(_parseJson, text) : Future.value(jsonDecode(text));

Future<void> registerCoreModule(GetIt sl) async {
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<LocalStorage>(() => SharedPrefsLocalStorage(sl()))
    ..registerLazySingleton<Dio>(
      () =>
          Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            )
            ..transformer = (BackgroundTransformer()
              ..jsonDecodeCallback = _decodeJson)
            ..interceptors.add(
              ApiKeyInterceptor(
                apiKey: AppConfig.apiKey,
                apiHost: AppConfig.apiHost,
              ),
            ),
    )
    ..registerLazySingleton<DioClient>(() => DioClient(sl()))
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl()));
}
