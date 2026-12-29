# Hadith API Documentation

A read-only REST API for Hadith collections in Arabic, English and Bangla.

- [Basics](#basics)
- [Endpoints](#endpoints)
  - [Health check](#1-health-check)
  - [List collections](#2-list-collections)
  - [Random hadith](#3-random-hadith)
  - [Search hadiths](#4-search-hadiths)
  - [List hadiths in a collection](#5-list-hadiths-in-a-collection)
  - [Get one hadith](#6-get-one-hadith)
- [Data models](#data-models)
- [Errors](#errors)
- [Rate limiting, caching and CORS](#rate-limiting-caching-and-cors)
- [Code examples](#code-examples)

---

## Basics

| Item | Value |
| --- | --- |
| Production base URL | `https://quran-audiobook-server.vercel.app` |
| Local base URL | `http://localhost:3000` |
| Authentication | None. The API is public. |
| Methods | `GET` only |
| Response format | JSON, UTF-8 |

### Response envelope

Successful response:

```json
{ "success": true, "data": { } }
```

Error response:

```json
{ "success": false, "message": "What went wrong" }
```

### General rules

- Unknown query parameters are rejected with `400`. For example, `?foo=1` fails on any endpoint that validates its query.
- Paths are exact. A trailing slash (`/health/`) returns `404`.
- URL-encode non-Latin search text (Arabic, Bangla).

---

## Endpoints

| # | Method | Path | Purpose |
| --- | --- | --- | --- |
| 1 | GET | `/health` | Check that the service is up |
| 2 | GET | `/api/hadith/collections` | List all collections |
| 3 | GET | `/api/hadith/random` | Get a random hadith |
| 4 | GET | `/api/hadith/search` | Search hadith text |
| 5 | GET | `/api/hadith/:key` | List a collection's hadiths, paginated |
| 6 | GET | `/api/hadith/:key/:number` | Get one hadith by number |

In the examples below, long text is shortened with `…`.

---

### 1. Health check

`GET /health`

No parameters.

```bash
curl https://quran-audiobook-server.vercel.app/health
```

```json
{ "success": true, "data": { "status": "ok" } }
```

---

### 2. List collections

`GET /api/hadith/collections`

No parameters. Returns every collection in display order.

```bash
curl https://quran-audiobook-server.vercel.app/api/hadith/collections
```

```json
{
  "success": true,
  "data": {
    "collections": [
      {
        "key": "bukhari",
        "name": "Sahih al-Bukhari",
        "arabic_name": "صحيح البخاري",
        "author": "Imam Bukhari",
        "reliability": "Sahih",
        "total_hadiths": 7580
      }
    ]
  }
}
```

**Available collections**

| Key | Name | Author | Reliability | Hadiths |
| --- | --- | --- | --- | --- |
| `bukhari` | Sahih al-Bukhari | Imam Bukhari | Sahih | 7580 |
| `muslim` | Sahih Muslim | Imam Muslim | Sahih | 7360 |
| `abudawud` | Sunan Abu Dawud | Abu Dawud | Hasan/Sahih | 5272 |
| `tirmidhi` | Jami at-Tirmidhi | Imam Tirmidhi | Hasan/Sahih | 3926 |
| `ibnmajah` | Sunan Ibn Majah | Ibn Majah | Hasan/Sahih | 4340 |
| `nasai` | Sunan an-Nasa'i | Imam an-Nasa'i | Sahih | 5679 |
| `malik` | Muwatta Malik | Imam Malik | Sahih | 1829 |
| `nawawi` | Nawawi's 40 Hadith | Imam an-Nawawi | Various | 42 |
| `qudsi` | 40 Hadith Qudsi | Various | Various | 40 |
| `dehlawi` | Shah Waliullah's 40 Hadith | Shah Waliullah Dehlawi | Various | 40 |

`reliability` describes the collection as a whole. For an individual hadith, use its `grade` field.

---

### 3. Random hadith

`GET /api/hadith/random`

| Query parameter | Type | Required | Description |
| --- | --- | --- | --- |
| `collection` | string | No | Collection key. If omitted, picks from all collections. |

```bash
curl "https://quran-audiobook-server.vercel.app/api/hadith/random?collection=muslim"
```

```json
{
  "success": true,
  "data": {
    "id": "muslim-5531",
    "collection": "muslim",
    "collection_name": "Sahih Muslim",
    "hadithnumber": 5531,
    "arabic": "حَدَّثَنَا أَبُو بَكْرِ بْنُ أَبِي شَيْبَةَ …",
    "english": "A'isha reported: …",
    "bangla": "আবূ বাকর ইবনু আবূ শাইবাহ (রহঃ) …",
    "bangla_source": "fawazahmed0/hadith-api",
    "grade": "Sahih"
  }
}
```

Errors: `400` invalid key format, `404` unknown collection.

---

### 4. Search hadiths

`GET /api/hadith/search`

| Query parameter | Type | Required | Default | Limits | Description |
| --- | --- | --- | --- | --- | --- |
| `q` | string | **Yes** | | 2–100 characters | Search text in Arabic, English or Bangla |
| `collection` | string | No | all | collection key | Search within one collection |
| `page` | integer | No | 1 | 1–100000 | Page number |
| `limit` | integer | No | 20 | 1–50 | Results per page |

```bash
curl "https://quran-audiobook-server.vercel.app/api/hadith/search?q=intention&limit=1"
```

```json
{
  "success": true,
  "data": {
    "hadiths": [
      {
        "id": "bukhari-1558",
        "collection": "bukhari",
        "collection_name": "Sahih al-Bukhari",
        "hadithnumber": 1558,
        "arabic": "حَدَّثَنَا الْحَسَنُ بْنُ عَلِيٍّ …",
        "english": "Narrated Anas bin Malik: …",
        "bangla": "আনাস ইবনু মালিক (রাঃ) হতে বর্ণিত। …",
        "bangla_source": "fawazahmed0/hadith-api",
        "grade": "Sahih"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 1,
      "total": 272,
      "totalPages": 272,
      "hasNext": true,
      "hasPrev": false
    }
  }
}
```

No matches is not an error: `hadiths` is `[]` and `total` is `0`.

**How matching works**

| Behavior | Example |
| --- | --- |
| All words must appear, in any order | `fasting ramadan` requires both |
| Word beginnings match | `intent` finds `intentions` |
| Middle or end of a word does not match | `tention` does not find `intention` |
| Not case sensitive | `Prayer` and `prayer` are the same |
| Arabic harakat are ignored | `النيات` matches `النِّيَّاتِ` |
| Arabic letter variants are unified | `أ إ آ` = `ا`, `ى` = `ي`, `ة` = `ه` |
| No typo correction | `ramadn` does not find `ramadan` |
| No synonyms or translation | `prayer` does not find `salah` |
| Only the first 8 words are used | Extra words are ignored |

Results are ordered by relevance, best match first.

Errors: `400` missing, too short or symbols-only `q`, or invalid paging; `404` unknown collection.

---

### 5. List hadiths in a collection

`GET /api/hadith/:key`

| Parameter | In | Type | Required | Default | Limits |
| --- | --- | --- | --- | --- | --- |
| `key` | path | string | Yes | | `a-z 0-9 _ -`, 1–32 characters |
| `page` | query | integer | No | 1 | 1–100000 |
| `limit` | query | integer | No | 15 | 1–50 |

```bash
curl "https://quran-audiobook-server.vercel.app/api/hadith/bukhari?page=1&limit=2"
```

```json
{
  "success": true,
  "data": {
    "collection": {
      "key": "bukhari",
      "name": "Sahih al-Bukhari",
      "arabic_name": "صحيح البخاري",
      "author": "Imam Bukhari",
      "reliability": "Sahih",
      "total_hadiths": 7580
    },
    "hadiths": [
      {
        "id": "bukhari-1",
        "collection": "bukhari",
        "collection_name": "Sahih al-Bukhari",
        "hadithnumber": 1,
        "arabic": "حَدَّثَنَا الْحُمَيْدِيُّ …",
        "english": "Narrated 'Umar bin Al-Khattab: …",
        "bangla": "…",
        "bangla_source": "fawazahmed0/hadith-api",
        "grade": "Sahih"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 2,
      "total": 7580,
      "totalPages": 3790,
      "hasNext": true,
      "hasPrev": false
    }
  }
}
```

(The second hadith is left out of this example.)

Hadiths are ordered by `hadithnumber`. A page past the end returns `200` with an empty `hadiths` array.

Errors: `400` invalid key or paging, `404` unknown collection.

---

### 6. Get one hadith

`GET /api/hadith/:key/:number`

| Path parameter | Type | Required | Description |
| --- | --- | --- | --- |
| `key` | string | Yes | Collection key |
| `number` | number | Yes | Hadith number, greater than 0. Can be a decimal such as `402.2`. |

```bash
curl https://quran-audiobook-server.vercel.app/api/hadith/bukhari/1
```

The response `data` is a single [Hadith](#hadith) object.

Hadith numbers are **not** always continuous. A collection may not start at 1 or may skip numbers, and the highest number can differ from `total_hadiths`. To walk through a collection, use [endpoint 5](#5-list-hadiths-in-a-collection) instead of counting up.

Errors: `400` invalid key or number, `404` unknown collection or hadith not found.

---

## Data models

### Collection

| Field | Type | Description |
| --- | --- | --- |
| `key` | string | ID used in URLs |
| `name` | string | English name |
| `arabic_name` | string | Arabic name |
| `author` | string | Compiler |
| `reliability` | string | `Sahih`, `Hasan/Sahih` or `Various` |
| `total_hadiths` | integer | Number of hadiths in the collection |

### Hadith

| Field | Type | Nullable | Description |
| --- | --- | --- | --- |
| `id` | string | No | Unique ID, for example `bukhari-1` |
| `collection` | string | No | Collection key |
| `collection_name` | string | No | Collection name |
| `hadithnumber` | number | No | May be a decimal |
| `arabic` | string | Yes | Arabic text (missing for a few hadiths) |
| `english` | string | Yes | English translation (missing for a few hadiths) |
| `bangla` | string | Yes | Bangla translation |
| `bangla_source` | string | Yes | Where the Bangla text came from |
| `grade` | string | Yes | Authenticity grade |

**`bangla_source` values:** `fawazahmed0/hadith-api`, or `machine` for a small number of machine translations. Consider labelling machine translations in your app.

**`grade` values:** free text. The most common are `Sahih`, `Daif`, `Hasan` and `Hasan Sahih`, but there are many variants such as `Mauquf Sahih`, `Sahih Isnaad` or `Mawdu`. Some are `-` or `null`. Do not treat this as a fixed list.

### Pagination

| Field | Type | Description |
| --- | --- | --- |
| `page` | integer | Current page |
| `limit` | integer | Page size |
| `total` | integer | Total matching hadiths |
| `totalPages` | integer | Total pages (`0` when there are no results) |
| `hasNext` | boolean | A next page exists |
| `hasPrev` | boolean | `page` is greater than 1 |

---

## Errors

| Status | Meaning |
| --- | --- |
| `200` | Success |
| `400` | Invalid input |
| `404` | Unknown route, collection or hadith |
| `429` | Too many requests |
| `500` | Server error |

Methods other than `GET` and `HEAD` return `404`. CORS preflight (`OPTIONS`) requests are handled separately.

**Common messages**

| Status | Message | Cause |
| --- | --- | --- |
| 400 | `querystring must have required property 'q'` | Search without `q` |
| 400 | `querystring/q must NOT have fewer than 2 characters` | `q` too short |
| 400 | `q must contain letters or numbers` | `q` is only symbols |
| 400 | `querystring/limit must be <= 50` | `limit` too high |
| 400 | `querystring/page must be >= 1` | `page` too low |
| 400 | `querystring must NOT have additional properties` | Unknown query parameter |
| 400 | `params/key must match pattern "^[a-z0-9_-]{1,32}$"` | Badly formed collection key |
| 400 | `params/number must be number` | Non-numeric hadith number |
| 400 | `params/number must be > 0` | Number is zero or negative |
| 404 | `Unknown collection: nope` | No such collection |
| 404 | `Hadith bukhari #999999 not found` | No such hadith |
| 404 | `Route not found` | No such path or method |
| 500 | `Internal server error` | Unexpected failure |

Use the status code in your app logic. Message text may change.

---

## Rate limiting, caching and CORS

### Rate limiting

The default is **120 requests per minute per IP address**. Responses from API routes include `x-ratelimit-limit`, `x-ratelimit-remaining` and `x-ratelimit-reset` headers. Above the limit you get `429`.

On Vercel, each server instance keeps its own count, so the limit is approximate.

### Caching

| Endpoint | `Cache-Control` |
| --- | --- |
| `/api/hadith/collections` | `public, max-age=3600` (1 hour) |
| `/api/hadith/:key` | `public, max-age=3600` (1 hour) |
| `/api/hadith/random` | `no-store` |
| Others | No caching set by the app |

### CORS

All origins are allowed by default. This can be restricted with the `CORS_ORIGIN` setting (comma-separated list).

---

## Code examples

### JavaScript

```js
const BASE = 'https://quran-audiobook-server.vercel.app';

async function api(path, params = {}) {
  const url = new URL(path, BASE);
  Object.entries(params).forEach(([key, value]) => url.searchParams.set(key, value));

  const res = await fetch(url);
  const body = await res.json();
  if (!body.success) throw new Error(`${res.status}: ${body.message}`);
  return body.data;
}

const { collections } = await api('/api/hadith/collections');
const results = await api('/api/hadith/search', { q: 'নিয়ত', limit: 10 });
const hadith = await api('/api/hadith/bukhari/1');
```

### Dart / Flutter

Requires the `http` package.

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> api(String path, [Map<String, String>? params]) async {
  final uri = Uri.https('quran-audiobook-server.vercel.app', path, params);
  final res = await http.get(uri);
  final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  if (body['success'] != true) {
    throw Exception('${res.statusCode}: ${body['message']}');
  }
  return body['data'] as Map<String, dynamic>;
}

// Usage
final page = await api('/api/hadith/bukhari', {'page': '1', 'limit': '15'});
```
