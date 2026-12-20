import 'package:flutter/material.dart';

import '../di/injection_container.dart';

/// Initialises everything that must exist before the first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
}
