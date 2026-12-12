import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  String? _category;
  String _query = '';

  QuranRepository get _repo => context.read<QuranRepository>();

  Future<List<Json>> _load() async {
    if (_query.isNotEmpty) {
      final d = await _repo.getJson(
        ApiEndpoints.duaSearch,
        query: {'q': _query},
      );
      return (d['results'] as List).cast<Json>();
    }
    if (_category == null) {
      return [await _repo.getJson(ApiEndpoints.duaRandom, cache: false)];
    }
    final d = await _repo.getJson(ApiEndpoints.duaCategory(_category!));
    return (d['duas'] as List).cast<Json>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Duas & Adhkar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SubmitSearch(
              hint: 'Search duas',
              onSubmit: (q) => setState(() => _query = q.trim()),
            ),
          ),
          SizedBox(
            height: 48,
            child: AsyncView<List<Json>>(
              load: () async =>
                  ((await _repo.getJson(
                            ApiEndpoints.duaCategories,
                          ))['categories']
                          as List)
                      .cast<Json>(),
              builder: (context, cats) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final c in [null, ...cats])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          c == null ? 'Random' : '${c['name']} (${c['count']})',
                        ),
                        selected: _category == c?['id'] && _query.isEmpty,
                        onSelected: (_) => setState(() {
                          _category = c?['id'] as String?;
                          _query = '';
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AsyncView<List<Json>>(
              key: UniqueKey(),
              load: _load,
              builder: (context, duas) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (duas.isEmpty) const Center(child: Text('No duas found.')),
                  for (final d in duas)
                    ToolCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${d['title']}',
                            style: QuranAppTextStyles.headingSmall(context),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${d['arabic']}',
                            textDirection: TextDirection.rtl,
                            style: arabicStyle(context, size: 22),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${d['transliteration'] ?? ''}',
                            style: QuranAppTextStyles.body(context).copyWith(
                              fontStyle: FontStyle.italic,
                              color: QuranAppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${d['translation'] ?? ''}',
                            style: QuranAppTextStyles.body(context),
                          ),
                          if (d['source'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'Source: ${d['source']}',
                                style: QuranAppTextStyles.caption(context),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
