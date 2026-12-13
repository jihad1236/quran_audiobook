# Quran Audiobook — Project Design

Status: living document. Reflects the current codebase (Flutter, BLoC, Dio, audioplayers) plus the planned scope.

---

## 1. Vision

A calm, beautiful, offline-capable Quran app where **listening is the primary experience**: choose a reciter, play any surah or ayah, follow along with text and translation, memorize, and build a daily habit.

**Target users**
- Daily listeners (commute, sleep, work) — need background audio, sleep timer, downloads.
- Readers/learners — need translation, transliteration, tafsir, word-by-word.
- Memorizers (hifz) — need ayah repeat, ranges, progress and revision tracking.
- Bengali/English-speaking users first (language-pack ready for more).

**Non-goals (v1)**: social feed, user-uploaded audio, live streaming, fatwa/Q&A, payments/ads.

---

## 2. Design Principles

### Product
1. **Audio first** — playback is reachable in one tap from anywhere; the mini-player is persistent.
2. **Reverent and calm** — no ads, no gamification that trivializes the Quran, no dark patterns. Streaks are gentle, never shaming.
3. **Respect for the text** — Arabic is never altered, truncated or auto-translated. Source (Uthmani script, reciter, translator) is always attributable.
4. **Works offline** — everything a user has downloaded or read works with no network; online features degrade gracefully.
5. **Accessible** — scalable text, screen-reader labels, sufficient contrast, RTL-correct layouts.
6. **Private by default** — no account needed, no tracking of reading content; local data stays on device.

### Engineering
1. **Feature-first structure**: `lib/features/<feature>/{screens,widgets,bloc}`; shared code in `core/` and `data/`.
2. **Layering**: UI → BLoC/Cubit → Repository → Datasource/Service. UI never touches Dio or file I/O.
3. **Single source of state**: BLoC/Cubit with immutable Equatable states; one-way data flow.
4. **Repository owns fallback logic** (network → cache → bundled data). Quran data falls back offline; "Islamic tools" surface errors.
5. **Design tokens, not magic numbers**: colors/typography/spacing live in `core/theme/quran_theme.dart`; reusable widgets in `core/widgets/` (see `lib/core/docs/component_inventory.md`).
6. **Small, testable units**: models are pure, repositories injectable (`DioClient` passed in), blocs tested with fakes.
7. **No secrets in source**: API keys via `--dart-define`; rotate any key that has been committed (see §10).
8. **Lint clean**: `flutter analyze` passes; `flutter_lints` enforced in CI.

---

## 3. Scope

### MVP (v1.0)
| Area | Included |
|---|---|
| Library | 114 surahs, Juz (30) browse, search by name/number/text |
| Reader | Arabic + translation + transliteration, adjustable font size, bismillah, active-ayah highlight |
| Audio | Surah and ayah playback, multiple reciters, mini + full player, seek, speed, repeat, sleep timer, queue |
| Offline | Download surah audio per reciter, manage storage |
| Personal | Bookmarks, last-read/continue, daily goal, listening stats |
| Settings | Theme (light/dark/system), reciter, translation, font size, language |
| Onboarding | Language, reciter, goal selection |

### v1.x
- Memorization mode (ayah ranges, loop N times, revision schedule, progress).
- Explore hub: prayer times, qibla, Hijri calendar, duas, Asma-ul-Husna, hadith, zakat calculator.
- Tafsir per ayah; word-by-word; mutashabihat (similar verses).
- Background audio with lock-screen / notification controls and headset/Bluetooth events.
- Home-screen widget (daily ayah / continue listening).

### v2 (later)
- Optional account + cloud sync of bookmarks/progress.
- Per-ayah timing for karaoke-style follow-along highlighting.
- Playlists, Ramadan plan (30-day khatm), notifications/reminders.
- Share ayah as image/audio clip; additional languages; tablet/desktop layouts.

---

## 4. Feature Specifications

### 4.1 Home
Greeting + Hijri date, Continue-reading/listening card, Daily Ayah, quick actions (Library, Downloads, Memorize, Explore), daily activity (minutes listened, ayahs read, goal ring), featured surahs.

### 4.2 Quran Library & Reader
- Tabs/filters: Surah · Juz · Page · Bookmarked; Meccan/Medinan badge, ayah count.
- Reader: ayah cards with Arabic, translation, transliteration toggles; tap ayah → actions sheet (play from here, bookmark, copy, share, tafsir, note); reading settings sheet (font size, line spacing, translation on/off).
- Remembers last position per surah.

### 4.3 Audio Player
- Mini-player (persistent over shell) and full-screen player with artwork, reciter, progress, controls.
- Modes: whole surah, single ayah, range, continuous next-surah.
- Repeat (off / one / all / ayah-N-times), speed 0.5–2×, sleep timer (minutes / end of surah), queue sheet, reciter switch mid-session.
- State persisted: last surah, position, reciter, speed.
- Uses downloaded file when present, else streams.

### 4.4 Downloads
Per-surah, per-reciter download with progress, pause/cancel/retry, "Download all", storage used, delete. Files in app documents dir via `path_provider` (`audio_storage.dart`).

### 4.5 Search
Search surah names, numbers, and ayah text/translation; recent searches; result tap deep-links to ayah.

### 4.6 Bookmarks
Ayah-level bookmarks with optional note, grouped by surah, quick play, swipe to remove.

### 4.7 Memorization
Pick surah + ayah range, loop count and gap, mark ayah memorized, status chips (learning / memorized / needs revision), revision reminders, progress per surah/juz.

### 4.8 Goals & Progress
Daily goal (minutes or ayahs), weekly view, pages progress, gentle streak. Local persistence.

### 4.9 Explore (Islamic tools)
Prayer times (method + location), qibla, Hijri/events, duas, 99 names, hadith collections/search, zakat nisab & calculator, Ramadan info.

### 4.10 Settings & Profile
Theme, language, translation, reciter, font size, audio quality, download over Wi-Fi only, notifications, about/credits (reciter & translator attributions), data reset.

### 4.11 Onboarding / Splash
3-step intro → pick language, reciter, daily goal → permission requests are contextual (notifications, location only when needed).

---

## 5. Architecture

```
lib/
├─ main.dart                  # DI, theme, BlocProviders, routing
├─ core/
│  ├─ config/                 # api_config (keys via --dart-define)
│  ├─ network/                # DioClient, endpoints, ApiException
│  ├─ theme/                  # QuranTheme: light/dark tokens
│  ├─ widgets/                # shared UI components
│  ├─ utils/                  # formatters
│  └─ constants/              # vectors/assets
├─ data/
│  ├─ models/                 # Surah, Ayat, Reciter, Bookmark, Goal, Download, Memorization
│  ├─ datasources/            # bundled fallback data
│  ├─ repositories/           # QuranRepository (API + cache + fallback)
│  └─ services/               # AudioStorage (files)
└─ features/<feature>/{screens,widgets,bloc}
   home · quran · surah · audio_player · downloads · search · bookmarks
   memorization · goals · progress · explore · settings · profile
   onboarding · splash · navigation
```

**State management**: `flutter_bloc` (Bloc for event-driven flows like player/search/downloads; Cubit for simple state like navigation/settings/goals).

**Data flow**: Widget → event → Bloc → Repository → (Dio | local file | bundled) → state → Widget.

**Navigation**: bottom-nav shell (`MainShellScreen` + `NavigationCubit`): Home · Quran · Explore · Library/Downloads · Profile. Player opens as full-screen route over the shell with the mini-player docked above the nav bar.

**Data source**: UmmahAPI (`/quran/surahs`, `/quran/surah/{n}`, `/quran/audio/{s}`, `/quran/reciters`, `/quran/search`, tafsir, hadith, duas, prayer, zakat). See `docs/API_DOCUMENTATION.md`.

### Recommended additions
| Need | Package |
|---|---|
| Local persistence (settings, bookmarks, progress) | `shared_preferences` for prefs; `drift` or `isar` for bookmarks/progress/downloads index |
| Background audio + lock screen | `just_audio` + `audio_service` (replacing `audioplayers`, which lacks media-session support) |
| Routing / deep links | `go_router` |
| DI | `get_it` |
| Localization | `flutter_localizations` + `intl` (ARB files; en, bn first) |
| Notifications | `flutter_local_notifications` |
| Location / prayer | `geolocator` |
| Connectivity | `connectivity_plus` |
| Testing | `bloc_test`, `mocktail` |
| Crash reporting | `sentry_flutter` or Firebase Crashlytics (opt-in) |

---

## 6. Data Model (summary)

| Model | Key fields |
|---|---|
| Surah | number, nameArabic, nameEnglish, translation, revelationType, ayahCount, juz |
| Ayat | surah, number, arabic, translation, transliteration, page, juz |
| Reciter | id, name, style (murattal/mujawwad), audio base URL |
| Bookmark | surah, ayah, note, createdAt |
| Download | surah, reciterId, path, sizeBytes, status, progress |
| Memorization | surah, fromAyah, toAyah, status, lastRevised, nextRevision |
| Goal | type (minutes/ayahs), target, dailyProgress, streak |
| PlayerState (persisted) | surah, ayah, positionMs, reciterId, speed, repeatMode |

---

## 7. UI / UX

- **Visual language**: deep green + gold accents, soft Islamic geometric pattern background (`IslamicPatternBackground`), rounded cards, generous spacing.
- **Typography**: Arabic — Uthmani/Amiri/Scheherazade (via `google_fonts`, bundle for offline); UI — a clean sans.
- **Themes**: light, dark, system; true-dark option for OLED/night listening.
- **States**: every async screen uses `AsyncView` (loading skeleton / error with retry / empty state).
- **Motion**: subtle; respect reduce-motion.
- **RTL**: Arabic text always RTL; UI mirrors if an RTL app language is added.

---

## 8. Offline & Performance

- Cache order: memory → disk → network; bundled data as last resort for Quran text.
- Stream with buffering; pre-buffer next surah; resume after interruptions (calls, headphones unplugged → pause).
- Lazy lists (`ListView.builder`) for 6,236 ayahs; cache page-wise.
- Target: cold start < 2s, 60fps scrolling, audio start < 1.5s on 4G.
- Downloads resumable; verify file size/checksum.

---

## 9. Quality, Testing, Release

- **Unit**: models, repository (mock Dio), blocs (`bloc_test`).
- **Widget**: key components & screens with golden tests for light/dark.
- **Integration**: play → pause → seek → download → offline replay.
- **CI**: `flutter analyze`, `flutter test`, build Android on every PR.
- **Release**: semantic versioning (`pubspec` version), Android first (iOS folder to be added/enabled), staged rollout, changelog.
- **Content correctness**: Arabic text and translation reviewed against the source; reciter/translator credits shown in-app.

---

## 10. Risks & Open Items

| Item | Action |
|---|---|
| **API key hardcoded** in `lib/core/config/api_config.dart` (default value is a real-looking key, committed to git) | Remove the default, inject via `--dart-define` or proxy through a small backend; rotate the key. Also the comment in `api_endpoints.dart` says "no key required" — reconcile. |
| `audioplayers` has no background/lock-screen controls | Migrate to `just_audio` + `audio_service` |
| No local DB yet (state likely in-memory / dummy data) | Add persistence layer before shipping bookmarks/goals/memorization |
| Third-party API availability / rate limits | Cache aggressively; consider own CDN for audio |
| Licensing of reciter audio & translations | Confirm redistribution terms; show attributions |
| Only Android folder tracked | Decide iOS timeline |
| Default README is Flutter boilerplate | Replace with this doc's summary and run instructions |

---

## 11. Roadmap

1. **Foundation (done/in progress)** — theme, shared widgets, repository, library, reader, basic player.
2. **Persistence & hardening** — local DB, settings, secure API config, tests, CI.
3. **Audio excellence** — background playback, notifications, sleep timer, repeat, downloads.
4. **Learning** — memorization, tafsir, word-by-word, goals.
5. **Explore tools** — prayer, qibla, duas, hadith, zakat.
6. **Polish & launch** — localization, accessibility pass, performance, store assets.
7. **v2** — sync, follow-along highlighting, Ramadan plan, sharing.
