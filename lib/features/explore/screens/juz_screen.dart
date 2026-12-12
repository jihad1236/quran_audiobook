import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

/// Browse the Quran by Juz (1-30) and by Mushaf page (1-604).
class JuzScreen extends StatelessWidget {
  const JuzScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Juz & Pages'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Juz (30)'),
              Tab(text: 'Mushaf pages'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (var i = 1; i <= 30; i++)
                  ToolCard(
                    margin: EdgeInsets.zero,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => _JuzDetail(i)),
                    ),
                    child: Center(
                      child: Text(
                        'Juz $i',
                        style: QuranAppTextStyles.headingSmall(context),
                      ),
                    ),
                  ),
              ],
            ),
            const _PagesTab(),
          ],
        ),
      ),
    );
  }
}

class _JuzDetail extends StatelessWidget {
  const _JuzDetail(this.juz);
  final int juz;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    return Scaffold(
      appBar: AppBar(title: Text('Juz $juz')),
      body: AsyncView<Json>(
        load: () => repo.fetchJuz(juz),
        builder: (context, d) {
          final verses = (d['verses'] as List).cast<Json>();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: verses.length,
            itemBuilder: (context, i) {
              final v = verses[i];
              final tr = (v['translations'] as Map)['sahih_international'];
              return ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${v['surah_name']} • ${v['verse_key']}',
                      style: const TextStyle(
                        color: QuranAppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${v['arabic']}',
                      textDirection: TextDirection.rtl,
                      style: arabicStyle(context),
                    ),
                    Text('$tr', style: QuranAppTextStyles.body(context)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PagesTab extends StatefulWidget {
  const _PagesTab();

  @override
  State<_PagesTab> createState() => _PagesTabState();
}

class _PagesTabState extends State<_PagesTab> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _page > 1 ? () => setState(() => _page--) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              'Page $_page / 604',
              style: QuranAppTextStyles.headingSmall(context),
            ),
            IconButton(
              onPressed: _page < 604 ? () => setState(() => _page++) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Expanded(
          child: AsyncView<Json>(
            key: ValueKey(_page),
            load: () => repo.getJson(ApiEndpoints.page(_page)),
            builder: (context, d) {
              // Group words by Mushaf line for a faithful page layout.
              final lines = <int, List<String>>{};
              for (final w in (d['words'] as List).cast<Json>()) {
                if (w['char_type_name'] != 'word') continue;
                lines
                    .putIfAbsent(w['line_number'] as int, () => [])
                    .add(w['text_uthmani'] as String);
              }
              final keys = lines.keys.toList()..sort();
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final k in keys)
                    Text(
                      lines[k]!.join(' '),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: arabicStyle(
                        context,
                        size: 24,
                      ).copyWith(height: 1.7),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
