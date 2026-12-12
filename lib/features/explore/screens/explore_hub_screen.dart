import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import '../../downloads/screens/downloads_screen.dart';
import 'duas_screen.dart';
import 'explore_common.dart';
import 'hadith_screen.dart';
import 'juz_screen.dart';
import 'names_screen.dart';
import 'prayer_screen.dart';
import 'zakat_screen.dart';

/// Hub for every UmmahAPI feature beyond the core Quran reader.
class ExploreHubScreen extends StatelessWidget {
  const ExploreHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = <(IconData, String, String, Widget)>[
      (
        Icons.access_time_filled_rounded,
        'Prayer & Qibla',
        'Times, Hijri, moon, Ramadan',
        const PrayerScreen(),
      ),
      (
        Icons.menu_book_rounded,
        'Juz & Pages',
        '30 Juz • 604 Mushaf pages',
        const JuzScreen(),
      ),
      (
        Icons.format_quote_rounded,
        'Hadith',
        '10 collections, search',
        const HadithScreen(),
      ),
      (
        Icons.front_hand_rounded,
        'Duas & Adhkar',
        '27 categories',
        const DuasScreen(),
      ),
      (
        Icons.auto_awesome_rounded,
        '99 Names',
        'Asma ul Husna',
        const NamesScreen(),
      ),
      (
        Icons.savings_rounded,
        'Zakat',
        'Nisab & calculator',
        const ZakatScreen(),
      ),
      (
        Icons.download_for_offline_rounded,
        'Downloads',
        'Offline audio',
        const DownloadsScreen(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Islamic Tools')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const _RandomAyahCard(),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              for (final t in tools)
                ToolCard(
                  margin: EdgeInsets.zero,
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => t.$4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: QuranAppColors.mint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(t.$1, color: QuranAppColors.primary),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.$2,
                            style: QuranAppTextStyles.headingSmall(context),
                          ),
                          Text(
                            t.$3,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: QuranAppTextStyles.caption(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RandomAyahCard extends StatefulWidget {
  const _RandomAyahCard();

  @override
  State<_RandomAyahCard> createState() => _RandomAyahCardState();
}

class _RandomAyahCardState extends State<_RandomAyahCard> {
  int _n = 0;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ayah of the moment',
                  style: QuranAppTextStyles.headingSmall(context),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => setState(() => _n++),
              ),
            ],
          ),
          SizedBox(
            height: 190,
            child: AsyncView<Json>(
              key: ValueKey(_n),
              load: () => repo.getJson(ApiEndpoints.randomAyah, cache: false),
              builder: (context, d) {
                final v = (d['verse'] as Map).cast<String, dynamic>();
                final s = (d['surah'] as Map).cast<String, dynamic>();
                final tr = (v['translations'] as Map)['sahih_international'];
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${v['arabic']}',
                        textDirection: TextDirection.rtl,
                        style: arabicStyle(context, size: 22),
                      ),
                      Text('$tr', style: QuranAppTextStyles.body(context)),
                      const SizedBox(height: 4),
                      Text(
                        '${s['name_english']} • ${v['verse_key']}',
                        style: const TextStyle(
                          color: QuranAppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
