import '../../reminders/reminder_service.dart';

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_interceptor.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/database_opener.dart';
import '../../../core/storage/document_store.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/sync/cloud_store.dart';
import '../../../core/sync/cloud_sync_service.dart';
import '../../config/app_config.dart';

dynamic _parseJson(String text) => jsonDecode(text);

Future<dynamic> _decodeJson(String text) => text.length > 16384
    ? compute(_parseJson, text)
    : Future.value(jsonDecode(text));

/// [documentStore] lets tests inject an in-memory store (no file system).
Future<void> registerCoreModule(
  GetIt sl, {
  DocumentStore? documentStore,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final store = documentStore ?? SembastDocumentStore(await openAppDatabase());
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<DocumentStore>(store)
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(Connectivity()))
    // Feature data sources write through the sync service, which mirrors
    // the signed-in user's data to Firestore.
    ..registerLazySingleton(
      () => CloudSyncService(
        local: SharedPrefsLocalStorage(sl()),
        cloud: FirestoreCloudStore(() => FirebaseFirestore.instance),
      ),
      dispose: (s) => s.dispose(),
    )
    ..registerLazySingleton<LocalStorage>(() => sl<CloudSyncService>())
    ..registerLazySingleton(() => ReminderService(sl()))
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
