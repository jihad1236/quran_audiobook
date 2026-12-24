import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';
import '../di/injection_container.dart';

/// Initialises everything that must exist before the first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initFirebase();
  await configureDependencies();
}

Future<void> _initFirebase() async {
  final FirebaseOptions options;
  try {
    options = DefaultFirebaseOptions.currentPlatform;
  } on UnsupportedError {
    return; // Web / desktop are not configured: the app runs without sign-in.
  }
  await Firebase.initializeApp(options: options);
}
