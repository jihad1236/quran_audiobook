import 'package:get_it/get_it.dart';

import '../../core/storage/document_store.dart';

import 'modules/audio_player_module.dart';
import 'modules/auth_module.dart';
import 'modules/bookmarks_module.dart';
import 'modules/core_module.dart';
import 'modules/downloads_module.dart';
import 'modules/explore_module.dart';
import 'modules/goals_module.dart';
import 'modules/home_module.dart';
import 'modules/islamic_content_module.dart';
import 'modules/memorization_module.dart';
import 'modules/onboarding_module.dart';
import 'modules/profile_module.dart';
import 'modules/progress_module.dart';
import 'modules/quran_module.dart';
import 'modules/search_module.dart';
import 'modules/settings_module.dart';
import 'modules/splash_module.dart';
import 'modules/surah_module.dart';

/// Service locator. Only the composition root (this folder) and `app/` may use
/// it - pages receive blocs through `BlocProvider`, blocs receive use cases
/// through their constructors.
final GetIt sl = GetIt.instance;

/// Registration order: external -> core -> data sources -> repositories ->
/// use cases -> blocs. Each module keeps that order internally.
Future<void> configureDependencies({DocumentStore? documentStore}) async {
  await registerCoreModule(sl, documentStore: documentStore);
  registerAuthModule(sl);
  registerQuranModule(sl);
  registerSettingsModule(sl);
  registerAudioPlayerModule(sl);
  registerDownloadsModule(sl);
  registerBookmarksModule(sl);
  registerGoalsModule(sl);
  registerMemorizationModule(sl);
  registerSearchModule(sl);
  registerSurahModule(sl);
  registerExploreModule(sl);
  registerIslamicContentModule(sl);
  registerHomeModule(sl);
  registerProfileModule(sl);
  registerProgressModule(sl);
  registerOnboardingModule(sl);
  registerSplashModule(sl);
}
