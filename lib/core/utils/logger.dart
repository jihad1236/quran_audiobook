import 'package:flutter/foundation.dart';

/// Debug-only logging. Never log tokens, API keys or user content.
void logDebug(String message) {
  if (kDebugMode) debugPrint(message);
}
