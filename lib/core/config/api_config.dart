/// UmmahAPI credentials.
///
/// Override at build time with `--dart-define=UMMAH_API_KEY=...`. The default
/// is the project key; note that any key shipped inside an app can be
/// extracted, so rotate it if the app is distributed publicly.
class ApiConfig {
  ApiConfig._();

  static const String apiKey = String.fromEnvironment(
    'UMMAH_API_KEY',
    defaultValue: 'umh_15c0e60dc97585c00af4502c974e9419b5805ebb',
  );

  static const String host = 'ummahapi.com';
}
