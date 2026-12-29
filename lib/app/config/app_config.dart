/// Deployment configuration. Override at build time:
/// `--dart-define=UMMAH_API_KEY=...`, `--dart-define=API_BASE_URL=...`.
///
/// NOTE: any key shipped inside an app can be extracted - rotate it before a
/// public release and prefer proxying through your own backend.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ummahapi.com/api',
  );

  /// Hadith server (see API.md). Public, no key.
  static const String hadithBaseUrl = String.fromEnvironment(
    'HADITH_BASE_URL',
    defaultValue: 'https://quran-audiobook-server.vercel.app',
  );

  static const String apiKey = String.fromEnvironment(
    'UMMAH_API_KEY',
    defaultValue: 'umh_15c0e60dc97585c00af4502c974e9419b5805ebb',
  );

  static const String apiHost = 'ummahapi.com';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
