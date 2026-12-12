import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

class _City {
  const _City(this.name, this.lat, this.lng, this.tz);
  final String name;
  final double lat;
  final double lng;
  final String tz;
}

const _cities = [
  _City('Dhaka', 23.8103, 90.4125, 'Asia/Dhaka'),
  _City('Makkah', 21.4225, 39.8262, 'Asia/Riyadh'),
  _City('Madinah', 24.4672, 39.6111, 'Asia/Riyadh'),
  _City('Istanbul', 41.0082, 28.9784, 'Europe/Istanbul'),
  _City('Cairo', 30.0444, 31.2357, 'Africa/Cairo'),
  _City('Karachi', 24.8607, 67.0011, 'Asia/Karachi'),
  _City('Jakarta', -6.2088, 106.8456, 'Asia/Jakarta'),
  _City('Kuala Lumpur', 3.139, 101.6869, 'Asia/Kuala_Lumpur'),
  _City('London', 51.5072, -0.1276, 'Europe/London'),
  _City('New York', 40.7128, -74.006, 'America/New_York'),
  _City('Toronto', 43.6532, -79.3832, 'America/Toronto'),
];

/// Prayer times, Qibla, Hijri date, moon and Ramadan timetable.
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  _City _city = _cities.first;
  String _method = 'Karachi';
  String _madhab = 'Hanafi';

  static const _methods = [
    'MuslimWorldLeague',
    'Egyptian',
    'Karachi',
    'UmmAlQura',
    'Dubai',
    'Kuwait',
    'Qatar',
    'Singapore',
    'Turkey',
    'ISNA',
    'Tehran',
    'JAKIM',
  ];

  Future<Map<String, Json>> _load(QuranRepository repo) async {
    final tz = _city.tz;
    final results = await Future.wait([
      repo.getJson(
        ApiEndpoints.prayerTimes,
        query: {
          'lat': _city.lat,
          'lng': _city.lng,
          'timezone': tz,
          'method': _method,
          'madhab': _madhab,
        },
        cache: false,
      ),
      repo.getJson(
        ApiEndpoints.qibla,
        query: {'lat': _city.lat, 'lng': _city.lng},
      ),
      repo.getJson(
        ApiEndpoints.todayHijri,
        query: {'timezone': tz},
        cache: false,
      ),
      repo.getJson(ApiEndpoints.moon, query: {'timezone': tz}, cache: false),
      repo.getJson(
        ApiEndpoints.islamicEvents,
        query: {'timezone': tz},
        cache: false,
      ),
    ]);
    return {
      'prayer': results[0],
      'qibla': results[1],
      'hijri': results[2],
      'moon': results[3],
      'events': results[4],
    };
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Times & Qibla')),
      body: AsyncView<Map<String, Json>>(
        key: ValueKey('${_city.name}|$_method|$_madhab'),
        load: () => _load(repo),
        builder: (context, d) {
          final p = d['prayer']!;
          final times = (p['prayer_times'] as Map).cast<String, dynamic>();
          final status = (p['current_status'] as Map?)?.cast<String, dynamic>();
          final next = status?['next_prayer'] as String?;
          final qibla = d['qibla']!;
          final hijri = (d['hijri']!['hijri'] as Map).cast<String, dynamic>();
          final greg = (d['hijri']!['gregorian'] as Map)
              .cast<String, dynamic>();
          final moon = d['moon']!;
          final m = (moon['moon'] as Map).cast<String, dynamic>();
          final nextEvent = d['events']!['next_event'] as Map?;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _Drop<_City>(
                    value: _city,
                    items: _cities,
                    label: (c) => c.name,
                    onChanged: (c) => setState(() => _city = c),
                  ),
                  _Drop<String>(
                    value: _method,
                    items: _methods,
                    label: (c) => c,
                    onChanged: (c) => setState(() => _method = c),
                  ),
                  _Drop<String>(
                    value: _madhab,
                    items: const ['Hanafi', 'Shafi'],
                    label: (c) => c,
                    onChanged: (c) => setState(() => _madhab = c),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${hijri['formatted']}',
                      style: QuranAppTextStyles.headingMedium(context),
                    ),
                    Text(
                      '${greg['formatted']}',
                      style: QuranAppTextStyles.caption(context),
                    ),
                    if (status != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Next: ${_title(next)} in ${status['time_until_next']}',
                        style: const TextStyle(
                          color: QuranAppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ToolCard(
                child: Column(
                  children: [
                    for (final k in const [
                      'fajr',
                      'sunrise',
                      'dhuhr',
                      'asr',
                      'maghrib',
                      'isha',
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: k == next
                              ? QuranAppColors.mint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _title(k),
                                style: QuranAppTextStyles.headingSmall(context),
                              ),
                            ),
                            Text(
                              '${times[k]}',
                              style: QuranAppTextStyles.headingSmall(context),
                            ),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              ToolCard(
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: QuranAppColors.mint,
                                width: 4,
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle:
                                ((qibla['qibla_direction'] as num).toDouble()) *
                                math.pi /
                                180,
                            child: const Icon(
                              Icons.navigation_rounded,
                              size: 54,
                              color: QuranAppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Qibla ${qibla['qibla_direction']}° (${qibla['compass_bearing']})',
                            style: QuranAppTextStyles.headingSmall(context),
                          ),
                          Text(
                            '${qibla['distance_km']} km to the Kaaba\n'
                            'Measured from true north.',
                            style: QuranAppTextStyles.caption(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🌙 ${m['phase']} • ${m['illumination_pct']}% lit',
                      style: QuranAppTextStyles.headingSmall(context),
                    ),
                    Text(
                      'Moon age ${m['age_days']} days • next new moon ${m['next_new_moon']}',
                      style: QuranAppTextStyles.caption(context),
                    ),
                    if (nextEvent != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Next event: ${nextEvent['name']} — ${nextEvent['hijri_date']}',
                        style: QuranAppTextStyles.body(context),
                      ),
                    ],
                  ],
                ),
              ),
              ToolCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        _RamadanScreen(city: _city, method: _method),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.nights_stay_rounded,
                      color: QuranAppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ramadan timetable (Suhoor & Iftar)',
                        style: QuranAppTextStyles.headingSmall(context),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _title(String? k) => switch (k) {
    'fajr' => 'Fajr',
    'sunrise' => 'Sunrise',
    'dhuhr' => 'Dhuhr',
    'asr' => 'Asr',
    'maghrib' => 'Maghrib',
    'isha' => 'Isha',
    _ => k ?? '',
  };
}

class _Drop<T> extends StatelessWidget {
  const _Drop({
    required this.value,
    required this.items,
    required this.label,
    required this.onChanged,
  });
  final T value;
  final List<T> items;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: QuranAppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<T>(
        value: value,
        underline: const SizedBox.shrink(),
        isDense: true,
        items: [
          for (final i in items)
            DropdownMenuItem(value: i, child: Text(label(i))),
        ],
        onChanged: (v) => v == null ? null : onChanged(v),
      ),
    );
  }
}

class _RamadanScreen extends StatelessWidget {
  const _RamadanScreen({required this.city, required this.method});
  final _City city;
  final String method;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    final year = DateTime.now().year;
    return Scaffold(
      appBar: AppBar(title: Text('Ramadan • ${city.name}')),
      body: AsyncView<Json>(
        load: () => repo.getJson(
          ApiEndpoints.ramadan(year),
          query: {
            'lat': city.lat,
            'lng': city.lng,
            'timezone': city.tz,
            'method': method,
          },
        ),
        builder: (context, d) {
          final days = (d['days'] as List).cast<Json>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ToolCard(
                child: Text(
                  'Ramadan ${d['hijri_year']} AH\n'
                  '${d['ramadan_start']} → ${d['ramadan_end']} (${d['total_days']} days)',
                  style: QuranAppTextStyles.headingSmall(context),
                ),
              ),
              for (final day in days)
                ToolCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: QuranAppColors.mint,
                        child: Text('${day['day']}'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${day['date']}  •  ${day['third']}'.split('•').first,
                        ),
                      ),
                      Text(
                        'Suhoor ${day['suhoor_ends']}  Iftar ${day['iftar']}',
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
