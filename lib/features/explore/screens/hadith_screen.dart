import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  String? _collection; // null = all (search only)
  String _query = '';
  int _page = 1;
  final _controller = TextEditingController();

  QuranRepository get _repo => context.read<QuranRepository>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<List<Json>> _loadList() async {
    if (_query.isNotEmpty) {
      final d = await _repo.getJson(
        ApiEndpoints.hadithSearch,
        query: {
          'q': _query,
          'limit': 30,
          if (_collection != null) 'collection': _collection,
        },
      );
      return (d['hadiths'] as List).cast<Json>();
    }
    if (_collection == null) {
      final d = await _repo.getJson(ApiEndpoints.hadithRandom, cache: false);
      return [d];
    }
    final d = await _repo.getJson(
      ApiEndpoints.hadithCollection(_collection!),
      query: {'page': _page, 'limit': 15},
    );
    return (d['hadiths'] as List).cast<Json>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hadith')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SubmitSearch(
              controller: _controller,
              hint: 'Search hadith (e.g. mercy)',
              onSubmit: (q) => setState(() {
                _query = q.trim();
                _page = 1;
              }),
            ),
          ),
          SizedBox(
            height: 48,
            child: AsyncView<List<Json>>(
              load: () async =>
                  ((await _repo.getJson(
                            ApiEndpoints.hadithCollections,
                          ))['collections']
                          as List)
                      .cast<Json>(),
              builder: (context, cols) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final c in [null, ...cols])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c == null ? 'Random' : c['name'] as String),
                        selected: _collection == (c?['key']),
                        onSelected: (_) => setState(() {
                          _collection = c?['key'] as String?;
                          _page = 1;
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AsyncView<List<Json>>(
              key: ValueKey('$_collection|$_query|$_page'),
              load: _loadList,
              builder: (context, items) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final h in items) _HadithCard(h),
                  if (_query.isEmpty && _collection != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _page > 1
                              ? () => setState(() => _page--)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                          label: const Text('Previous'),
                        ),
                        Text('Page $_page'),
                        TextButton.icon(
                          onPressed: () => setState(() => _page++),
                          icon: const Icon(Icons.chevron_right_rounded),
                          label: const Text('Next'),
                        ),
                      ],
                    ),
                  if (_collection == null && _query.isEmpty)
                    Center(
                      child: FilledButton.icon(
                        onPressed: () => setState(() => _page++),
                        icon: const Icon(Icons.shuffle_rounded),
                        label: const Text('Another hadith'),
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

class _HadithCard extends StatelessWidget {
  const _HadithCard(this.h);
  final Json h;

  @override
  Widget build(BuildContext context) {
    final english = h['english'] as String?;
    final arabic = h['arabic'] as String?;
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${h['collection_name']} • #${h['hadithnumber']}'
            '${h['grade'] != null ? ' • ${h['grade']}' : ''}',
            style: const TextStyle(
              color: QuranAppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (arabic != null && arabic.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              arabic,
              textDirection: TextDirection.rtl,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: arabicStyle(context, size: 20),
            ),
          ],
          if (english != null && english.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(english, style: QuranAppTextStyles.body(context)),
          ],
        ],
      ),
    );
  }
}
