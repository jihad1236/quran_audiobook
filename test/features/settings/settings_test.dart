import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/storage/local_storage.dart';
import 'package:quran_audiobook/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:quran_audiobook/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:quran_audiobook/features/settings/domain/entities/app_settings_entity.dart';
import 'package:quran_audiobook/features/settings/domain/repositories/settings_repository.dart';
import 'package:quran_audiobook/features/settings/domain/usecases/get_settings.dart';
import 'package:quran_audiobook/features/settings/domain/usecases/save_settings.dart';
import 'package:quran_audiobook/features/settings/presentation/bloc/settings_cubit.dart';

class _MemStorage implements LocalStorage {
  final map = <String, String>{};
  @override
  String? getString(String key) => map[key];
  @override
  Future<void> setString(String key, String value) async => map[key] = value;
  @override
  Future<void> remove(String key) async => map.remove(key);
}

class _MockRepo extends Mock implements SettingsRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const AppSettingsEntity()));

  group('repository', () {
    test('defaults when nothing stored', () {
      final repo = SettingsRepositoryImpl(
        SettingsLocalDataSourceImpl(_MemStorage()),
      );
      expect(repo.getSettings(), const Right(AppSettingsEntity()));
    });

    test('save then get round-trips', () async {
      final repo = SettingsRepositoryImpl(
        SettingsLocalDataSourceImpl(_MemStorage()),
      );
      const s = AppSettingsEntity(
        themeMode: AppThemeMode.dark,
        arabicFontSize: 32,
        translationMode: TranslationLanguageMode.bangla,
        downloadOverWifiOnly: false,
      );
      expect(await repo.saveSettings(s), const Right(unit));
      expect(repo.getSettings(), const Right(s));
    });

    test('corrupted json maps to CacheFailure', () {
      final storage = _MemStorage()..map['settings_v1'] = '{not json';
      final repo = SettingsRepositoryImpl(SettingsLocalDataSourceImpl(storage));
      expect(
        repo.getSettings().fold((f) => f, (_) => null),
        isA<CacheFailure>(),
      );
    });
  });

  group('SettingsCubit', () {
    late _MockRepo repo;
    SettingsCubit build({AppSettingsEntity? initial}) {
      when(() => repo.getSettings())
          .thenReturn(Right(initial ?? const AppSettingsEntity()));
      when(() => repo.saveSettings(any()))
          .thenAnswer((_) async => const Right(unit));
      return SettingsCubit(
        getSettings: GetSettings(repo),
        saveSettings: SaveSettings(repo),
        debounce: const Duration(milliseconds: 10),
      );
    }

    setUp(() => repo = _MockRepo());

    test('starts from saved settings synchronously', () {
      final c = build(
        initial: const AppSettingsEntity(themeMode: AppThemeMode.dark),
      );
      expect(c.state.themeMode, ThemeMode.dark);
    });

    test('falls back to defaults on failure', () {
      when(() => repo.getSettings()).thenReturn(const Left(CacheFailure()));
      final c = SettingsCubit(
        getSettings: GetSettings(repo),
        saveSettings: SaveSettings(repo),
      );
      expect(c.state, const SettingsState());
    });

    blocTest<SettingsCubit, SettingsState>(
      'toggleTheme emits and persists immediately',
      build: build,
      act: (c) => c.toggleTheme(true),
      expect: () => [const SettingsState(themeMode: ThemeMode.dark)],
      verify: (_) => verify(
        () => repo.saveSettings(
          const AppSettingsEntity(themeMode: AppThemeMode.dark),
        ),
      ).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'slider changes are debounced into one save',
      build: build,
      act: (c) {
        c
          ..setArabicFontSize(30)
          ..setArabicFontSize(32)
          ..setArabicFontSize(34);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const SettingsState(arabicFontSize: 30),
        const SettingsState(arabicFontSize: 32),
        const SettingsState(arabicFontSize: 34),
      ],
      verify: (_) => verify(() => repo.saveSettings(any())).called(1),
    );

    test('close flushes pending debounced change', () async {
      final c = build();
      c.setCardSpacing(20);
      await c.close();
      verify(() => repo.saveSettings(const AppSettingsEntity(cardSpacing: 20)))
          .called(1);
    });

    test('translation mode getters', () {
      final c = build();
      c.setTranslationMode(TranslationLanguageMode.english);
      expect(c.state.showEnglish, isTrue);
      expect(c.state.showBangla, isFalse);
    });
  });
}
