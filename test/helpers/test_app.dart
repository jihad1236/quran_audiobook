import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/di/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fresh DI container + in-memory preferences for every widget test.
Future<void> setUpTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  SharedPreferences.setMockInitialValues({});
  await sl.reset();
  await configureDependencies();
}
