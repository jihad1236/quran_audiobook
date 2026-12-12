# Al-Quran AudioBook — API Documentation (v1)

Proposed backend contract. These are **not** existing provider endpoints. The app currently runs in
**mock mode** (`DioClient(useMockMode: true)`) and serves `QuranDummyData`; set `useMockMode: false`
to call the endpoints below via Dio (`lib/core/network/`).

- **Base URL:** `https://api.alquran-audiobook.example/api/v1` (HTTPS only)
- **Format:** JSON, UTF-8. Arabic text is returned verbatim and is never normalised server-side.
- **Auth:** public content endpoints need no token. User-data endpoints require
  `Authorization: Bearer <access_token>`; guests keep data locally.
- **Errors:** `{ "error": { "code": "NOT_FOUND", "message": "..." } }` with HTTP 400/401/403/404/429/5xx.
- **Pagination:** `?page=1&limit=50` → `{ "data": [...], "meta": { "page": 1, "limit": 50, "total": 6236 } }`

## Content (public)

### GET /surahs
All 114 Surahs.
```json
[{ "id": 1, "nameArabic": "الفاتحة", "nameEnglish": "Al-Fatihah", "nameBangla": "আল-ফাতিহা",
   "revelationType": "Makki", "totalAyat": 7, "description": "The Opening", "isFeatured": true }]
```

### GET /surahs/{id}
Single Surah (same shape as above). `404` if id is outside 1–114.

### GET /surahs/{id}/ayats
Query: `translations=en,bn`, `transliteration=true`.
```json
[{ "id": 1, "surahId": 1, "ayatNumber": 1, "arabicText": "بِسْمِ ٱللَّهِ ...",
   "transliteration": "Bismillahir Rahmanir Rahim",
   "translations": [
     { "lang": "en", "text": "...", "translator": "Name", "source": "Provider" },
     { "lang": "bn", "text": "...", "translator": "Name", "source": "Provider" }],
   "juzNumber": 1, "pageNumber": 1, "sajdahInfo": null }]
```
Bismillah is **not** returned as a numbered Ayat (except Al-Fatihah, where it is verse 1).

### GET /ayats/{id}
One Ayat (shape above).

### GET /translations
Available translations: `[{ "id": "en_sahih", "lang": "en", "translator": "...", "source": "...", "license": "..." }]`

### GET /tafsir/{ayatId}
Query: `lang=en`. Only verified, licensed sources.
```json
{ "ayatId": 1, "lang": "en", "text": "...", "source": "Tafsir Ibn Kathir (Abridged)" }
```

## Reciters & audio

### GET /reciters
```json
[{ "id": "alafasy", "name": "Mishary Rashid Alafasy", "image": "https://...",
   "description": "...", "availableAudioFormats": ["mp3_192", "mp3_64"],
   "supportedSurahs": [1, 2, 3] }]
```
`supportedSurahs` lists only Surahs whose audio truly exists; the app must not offer others.

### GET /reciters/{id}/audio
Query: `surahId` (required), `type=ayat|surah`.
```json
[{ "id": "alafasy_1_1", "surahId": 1, "ayatNumber": 1, "reciterId": "alafasy",
   "audioUrl": "https://cdn.../001001.mp3", "duration": 6, "fileSize": 48213,
   "audioFormat": "mp3", "startTime": null, "endTime": null, "audioType": "ayat" }]
```
For `audioType: "surah"`, `ayatNumber` is `null` and per-Ayat `startTime`/`endTime` (seconds) come from
**verified alignment data** — boundaries are never derived by dividing duration equally.

### GET /ayats/{id}/audio
Query: `reciterId`. Returns one Audio object. URLs may expire; refetch on `403`.

## User data (auth required)

| Method | Path | Body / Notes |
|---|---|---|
| POST | /bookmarks | `{ "surahId": 2, "ayatNumber": 255, "note": "", "collectionId": "c1" }` → 201 Bookmark |
| GET | /bookmarks | Query `collectionId`, `q` → list |
| DELETE | /bookmarks/{id} | → 204 |
| POST | /reading-progress | `{ "surahId": 18, "lastAyatNumber": 10, "lastAudioPosition": 42 }` |
| GET | /reading-progress | → list of progress records |
| POST | /memorization | `{ "surahId": 67, "startAyat": 1, "endAyat": 5, "status": "learning", "repeatCount": 3 }` |
| GET | /memorization | → list |
| POST | /reading-goals | `{ "type": "ayat_per_day", "target": 10 }` |

Bookmark: `{ "id", "surahId", "ayatNumber", "note", "collectionId", "createdAt" }`
Memorization status: `not_started | learning | practicing | memorized`.

## Auth (optional)

| Method | Path | Notes |
|---|---|---|
| POST | /auth/register | email + password |
| POST | /auth/login | → `{ accessToken, refreshToken }` |
| POST | /auth/google | Firebase/Google ID token |
| POST | /auth/password-reset | email |
| DELETE | /auth/account | permanently deletes account and synced data |

## Data providers to evaluate
Tanzil (text), Quran Foundation API, EveryAyah (audio). Review each provider's license, attribution
and usage terms before integrating; identify translations by translator and source in the UI.
