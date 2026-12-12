import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

/// 99 Names of Allah (list, search, daily names).
class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  String _query = '';
  bool _today = false;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SubmitSearch(
              hint: 'Search names (e.g. mercy)',
              onSubmit: (q) => setState(() {
                _query = q.trim();
                _today = false;
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All 99'),
                  selected: !_today && _query.isEmpty,
                  onSelected: (_) => setState(() {
                    _today = false;
                    _query = '';
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text("Today's names"),
                  selected: _today,
                  onSelected: (_) => setState(() {
                    _today = true;
                    _query = '';
                  }),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<Json>>(
              key: ValueKey('$_today|$_query'),
              load: () async {
                final Json d;
                if (_query.isNotEmpty) {
                  d = await repo.getJson(
                    ApiEndpoints.asmaSearch,
                    query: {'q': _query},
                  );
                  return ((d['results'] ?? d['names']) as List).cast<Json>();
                }
                if (_today) {
                  final day = DateTime.now().weekday; // 1 = Monday
                  d = await repo.getJson(ApiEndpoints.asmaDaily(day));
                } else {
                  d = await repo.getJson(ApiEndpoints.asma);
                }
                return (d['names'] as List).cast<Json>();
              },
              builder: (context, names) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: names.length,
                itemBuilder: (context, i) {
                  final n = names[i];
                  return ToolCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: QuranAppColors.mint,
                          child: Text(
                            '${n['number']}',
                            style: const TextStyle(
                              color: QuranAppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${n['transliteration']} — ${n['english']}',
                                style: QuranAppTextStyles.headingSmall(context),
                              ),
                              Text(
                                '${n['meaning'] ?? ''}',
                                style: QuranAppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${n['arabic']}',
                          textDirection: TextDirection.rtl,
                          style: arabicStyle(context, size: 26),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
