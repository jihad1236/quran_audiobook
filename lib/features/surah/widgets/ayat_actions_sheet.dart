import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../data/repositories/quran_repository.dart';

import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/settings_tile.dart';
import '../../../data/models/ayat_model.dart';
import '../../../data/models/surah_model.dart';

Future<void> showAyatActionsSheet(
  BuildContext context, {
  required SurahModel surah,
  required AyatModel ayat,
  required VoidCallback onRepeat,
}) {
  void toast(BuildContext c, String msg) {
    Navigator.of(c).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  return showAppSheet<void>(
    context,
    title: '${surah.nameEnglish} • Ayat ${ayat.ayatNumber}',
    builder: (ctx) => Column(
      children: [
        SettingsTile(
          icon: Icons.repeat_rounded,
          title: 'Repeat this Ayat',
          onTap: () {
            onRepeat();
            toast(ctx, 'Repeating Ayat ${ayat.ayatNumber}');
          },
        ),
        SettingsTile(
          icon: Icons.copy_rounded,
          title: 'Copy Arabic text',
          onTap: () {
            Clipboard.setData(ClipboardData(text: ayat.arabicText));
            toast(ctx, 'Arabic text copied');
          },
        ),
        SettingsTile(
          icon: Icons.translate_rounded,
          title: 'Copy translation',
          onTap: () {
            Clipboard.setData(ClipboardData(text: ayat.englishTranslation));
            toast(ctx, 'Translation copied');
          },
        ),
        SettingsTile(
          icon: Icons.share_rounded,
          title: 'Share Ayat',
          subtitle: 'Arabic, translation and reference',
          onTap: () {
            Clipboard.setData(
              ClipboardData(
                text:
                    '${ayat.arabicText}\n\n${ayat.englishTranslation}\n'
                    '— ${surah.nameEnglish} ${surah.id}:${ayat.ayatNumber}\n'
                    'Shared via Al-Quran AudioBook',
              ),
            );
            toast(ctx, 'Share text copied (share sheet needs share_plus)');
          },
        ),
        SettingsTile(
          icon: Icons.auto_stories_rounded,
          title: 'Tafsir',
          subtitle: ayat.tafsirSource,
          onTap: () {
            Navigator.of(ctx).pop();
            _showTafsir(context, surah, ayat);
          },
        ),
        SettingsTile(
          icon: Icons.spellcheck_rounded,
          title: 'Word by word',
          subtitle: 'Meaning and transliteration of each word',
          onTap: () {
            Navigator.of(ctx).pop();
            _showWords(context, surah, ayat);
          },
        ),
        SettingsTile(
          icon: Icons.compare_arrows_rounded,
          title: 'Similar verses',
          subtitle: 'Mutashabihat',
          onTap: () {
            Navigator.of(ctx).pop();
            _showSimilar(context, surah, ayat);
          },
        ),
      ],
    ),
  );
}

void _showTafsir(BuildContext context, SurahModel surah, AyatModel ayat) {
  const sources = {
    'ibn_kathir': 'Ibn Kathir',
    'maarif': "Ma'arif al-Qur'an",
    'muyassar': 'Muyassar (AR)',
    'ibn_kathir_ar': 'Ibn Kathir (AR)',
  };
  showAppSheet<void>(
    context,
    title: 'Tafsir • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) =>
        _TafsirBody(surahId: surah.id, ayah: ayat.ayatNumber, sources: sources),
  );
}

class _TafsirBody extends StatefulWidget {
  const _TafsirBody({
    required this.surahId,
    required this.ayah,
    required this.sources,
  });
  final int surahId;
  final int ayah;
  final Map<String, String> sources;

  @override
  State<_TafsirBody> createState() => _TafsirBodyState();
}

class _TafsirBodyState extends State<_TafsirBody> {
  String _key = 'ibn_kathir';

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepository>();
    final arabic = _key.endsWith('_ar') || _key == 'muyassar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final e in widget.sources.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _key == e.key,
                onSelected: (_) => setState(() => _key = e.key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 360,
          child: AsyncView<String>(
            key: ValueKey(_key),
            load: () => repo.fetchTafsir(_key, widget.surahId, widget.ayah),
            builder: (ctx, text) => SingleChildScrollView(
              child: Text(
                text.isEmpty ? 'No tafsir available for this Ayat.' : text,
                textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                style: Theme.of(ctx).textTheme.bodyMedium
                    ?.copyWith(height: 1.7),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _showWords(BuildContext context, SurahModel surah, AyatModel ayat) {
  showAppSheet<void>(
    context,
    title: 'Word by word • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) => SizedBox(
      height: 360,
      child: AsyncView<List<Json>>(
        load: () =>
            ctx.read<QuranRepository>().fetchWords(surah.id, ayat.ayatNumber),
        builder: (ctx, words) => SingleChildScrollView(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final w in words.where((w) => w['type'] == 'word'))
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: QuranAppColors.mint.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${w['arabic']}',
                          style: QuranAppTextStyles.arabicQuran(
                            fontSize: 24,
                            color: QuranAppColors.darkText,
                          ).copyWith(height: 1.5),
                        ),
                        Text(
                          '${(w['transliteration'] as Map?)?['text'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: QuranAppColors.primary,
                          ),
                        ),
                        Text(
                          '${w['translation']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: QuranAppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void _showSimilar(BuildContext context, SurahModel surah, AyatModel ayat) {
  showAppSheet<void>(
    context,
    title: 'Similar verses • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) => SizedBox(
      height: 360,
      child: AsyncView<Json>(
        load: () => ctx.read<QuranRepository>().getJson(
          ApiEndpoints.mutashabihat(surah.id, ayat.ayatNumber),
        ),
        builder: (ctx, d) {
          final list =
              ((d['similar_verses'] ?? d['similar'] ?? const []) as List)
                  .cast<dynamic>();
          if (list.isEmpty) {
            return const Center(child: Text('No similar verses recorded.'));
          }
          return ListView(
            children: [
              for (final v in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    v is Map
                        ? '${v['verse_key'] ?? ''}\n${v['arabic'] ?? ''}\n${v['english'] ?? v['translation'] ?? ''}'
                        : '$v',
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
