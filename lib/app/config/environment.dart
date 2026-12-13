import 'package:flutter/foundation.dart';

enum Environment { development, production }

abstract final class AppEnvironment {
  static const String _name = String.fromEnvironment('APP_ENV');

  static Environment get current => _name == 'production'
      ? Environment.production
      : (kReleaseMode ? Environment.production : Environment.development);

  static bool get isProduction => current == Environment.production;
}
