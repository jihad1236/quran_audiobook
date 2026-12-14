import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_audiobook/app/di/injection_container.dart';
import 'package:quran_audiobook/core/storage/document_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sembast/sembast_memory.dart';

/// Fresh DI container + in-memory preferences for every widget test.
Future<void> setUpTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  SharedPreferences.setMockInitialValues({});
  await sl.reset();
  final db = await databaseFactoryMemory.openDatabase(
    'test_${DateTime.now().microsecondsSinceEpoch}',
  );
  await configureDependencies(documentStore: SembastDocumentStore(db));
}
