import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_bottom_sheet.dart';
import '../../../../core/shared/widgets/app_shimmer.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/entities/similar_verse_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/domain/entities/tafsir_entity.dart';
import '../../../quran/domain/entities/word_entity.dart';
import '../../../quran/presentation/bloc/load_status.dart';
import '../bloc/ayat_insights_cubit.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

Future<void> showAyatActionsSheet(
  BuildContext context, {
  required SurahEntity surah,
  required AyatEntity ayat,
  required VoidCallback onRepeat,
  VoidCallback? onBookmark,
}) {
  final insights = context.read<AyatInsightsCubit>();
  void toast(BuildContext c, String msg) {
    Navigator.of(c).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: AppDimensions.readingMaxWidth),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: _SheetHandle()),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${surah.nameEnglish} ${surah.id}:${ayat.ayatNumber}',
                        style: AppTextStyles.headingMedium(
                          ctx,
                        ).copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      Text('Ayah actions', style: AppTextStyles.caption(ctx)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: Text(
                    ayat.arabicText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.arabicQuran(
                      fontSize: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ActionTile(
              icon: Icons.repeat_rounded,
              title: 'Repeat ayah',
              subtitle: 'Loop this verse while you memorize',
              primary: true,
              onTap: () {
                onRepeat();
                toast(ctx, 'Repeating Ayat ${ayat.ayatNumber}');
              },
            ),
            _ActionTile(
              icon: Icons.copy_rounded,
              title: 'Copy Arabic text',
              subtitle: 'Copies the verse in Arabic script',
              onTap: () {
                Clipboard.setData(ClipboardData(text: ayat.arabicText));
                toast(ctx, 'Arabic text copied');
              },
            ),
            _ActionTile(
              icon: Icons.translate_rounded,
              title: 'Copy translation',
              subtitle: 'Copies the English meaning',
              onTap: () {
                Clipboard.setData(ClipboardData(text: ayat.englishTranslation));
                toast(ctx, 'Translation copied');
              },
            ),
            _ActionTile(
              icon: Icons.share_rounded,
              title: 'Share ayah',
              subtitle: 'Arabic, translation and reference',
              onTap: () {
                Clipboard.setData(
                  ClipboardData(
                    text:
                        '${ayat.arabicText}\n\n${ayat.englishTranslation}\n'
                        '— ${surah.nameEnglish} ${surah.id}:${ayat.ayatNumber}\n'
                        'Shared via Quran Audiobook',
                  ),
                );
                toast(ctx, 'Share text copied (share sheet needs share_plus)');
              },
            ),
            if (onBookmark != null)
              _ActionTile(
                icon: AppIcons.bookmark,
                title: 'Bookmark ayah',
                subtitle: 'Save to a collection with a note',
                gold: true,
                onTap: () {
                  onBookmark();
                  Navigator.of(ctx).pop();
                },
              ),
            _ActionTile(
              icon: Icons.auto_stories_rounded,
              title: 'Tafsir',
              subtitle: ayat.tafsirSource,
              onTap: () {
                Navigator.of(ctx).pop();
                _showTafsir(context, insights, surah, ayat);
              },
            ),
            _ActionTile(
              icon: Icons.spellcheck_rounded,
              title: 'Word by word',
              subtitle: 'Meaning and transliteration of each word',
              onTap: () {
                Navigator.of(ctx).pop();
                _showWords(context, insights, surah, ayat);
              },
            ),
            _ActionTile(
              icon: Icons.compare_arrows_rounded,
              title: 'Similar verses',
              subtitle: 'Mutashabihat',
              onTap: () {
                Navigator.of(ctx).pop();
                _showSimilar(context, insights, surah, ayat);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 5,
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
    this.gold = false,
  });
  final Object icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg = primary
        ? Colors.white
        : gold
        ? AppColors.gold
        : (isDark ? AppColors.softGold : AppColors.primaryDark);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: primary ? AppGradients.brand : null,
                color: primary
                    ? null
                    : gold
                    ? AppColors.gold.withValues(alpha: 0.14)
                    : (isDark ? AppColors.glass : AppColors.mintSoft),
                borderRadius: BorderRadius.circular(16),
                border: primary
                    ? null
                    : Border.all(
                        color: gold
                            ? AppColors.gold.withValues(alpha: 0.25)
                            : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                      ),
              ),
              child: AppIcon(icon, size: 22, color: fg),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.headingSmall(context)
                        .copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared spinner / error / content switch for the insight sheets.
Widget _insightBody<T>(
  BuildContext context,
  Insight<T> insight,
  VoidCallback onRetry,
  Widget Function(T data) builder,
) {
  switch (insight.status) {
    case LoadStatus.success:
      return builder(insight.data as T);
    case LoadStatus.failure:
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: AppColors.muted,
            ),
            const SizedBox(height: 10),
            Text(
              insight.error ?? 'Something went wrong. Check your connection.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    case LoadStatus.initial:
    case LoadStatus.loading:
      return const ShimmerCardSkeleton(
        lines: 4,
        wrapInCard: false,
        padding: EdgeInsets.all(20),
      );
  }
}

void _showTafsir(
  BuildContext context,
  AyatInsightsCubit insights,
  SurahEntity surah,
  AyatEntity ayat,
) {
  const sources = {
    'ibn_kathir': 'Ibn Kathir',
    'maarif': "Ma'arif al-Qur'an",
    'muyassar': 'Muyassar (AR)',
    'ibn_kathir_ar': 'Ibn Kathir (AR)',
  };
  showAppSheet<void>(
    context,
    title: 'Tafsir • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) => BlocProvider.value(
      value: insights,
      child: _TafsirBody(
        surahId: surah.id,
        ayah: ayat.ayatNumber,
        sources: sources,
      ),
    ),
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
  final ValueNotifier<String> _key = ValueNotifier<String>('ibn_kathir');

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  void _load() => context.read<AyatInsightsCubit>().loadTafsir(
    _key.value,
    widget.surahId,
    widget.ayah,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<String>(
          valueListenable: _key,
          builder: (_, selectedKey, _) => Wrap(
            spacing: 8,
            children: [
              for (final e in widget.sources.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: selectedKey == e.key,
                  onSelected: (_) {
                    _key.value = e.key;
                    _load();
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 360,
          child: BlocBuilder<AyatInsightsCubit, AyatInsightsState>(
            buildWhen: (p, c) => p.tafsir != c.tafsir,
            builder: (ctx, state) =>
                _insightBody<TafsirEntity>(ctx, state.tafsir, _load, (t) {
                  final arabic =
                      t.sourceKey.endsWith('_ar') || t.sourceKey == 'muyassar';
                  return SingleChildScrollView(
                    child: Text(
                      t.isEmpty ? 'No tafsir available for this Ayat.' : t.text,
                      textDirection: arabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: Theme.of(ctx).textTheme.bodyMedium
                          ?.copyWith(height: 1.7),
                    ),
                  );
                }),
          ),
        ),
      ],
    );
  }
}

void _showWords(
  BuildContext context,
  AyatInsightsCubit insights,
  SurahEntity surah,
  AyatEntity ayat,
) {
  showAppSheet<void>(
    context,
    title: 'Word by word • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) => BlocProvider.value(
      value: insights,
      child: _WordsBody(surahId: surah.id, ayah: ayat.ayatNumber),
    ),
  );
}

class _WordsBody extends StatefulWidget {
  const _WordsBody({required this.surahId, required this.ayah});
  final int surahId;
  final int ayah;

  @override
  State<_WordsBody> createState() => _WordsBodyState();
}

class _WordsBodyState extends State<_WordsBody> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<AyatInsightsCubit>().loadWords(widget.surahId, widget.ayah);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: BlocBuilder<AyatInsightsCubit, AyatInsightsState>(
        buildWhen: (p, c) => p.words != c.words,
        builder: (ctx, state) => _insightBody<List<WordEntity>>(
          ctx,
          state.words,
          _load,
          (words) => SingleChildScrollView(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [for (final w in words) _WordChip(word: w)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word});
  final WordEntity word;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            word.arabic,
            style: AppTextStyles.arabicQuran(
              fontSize: 24,
              color: AppColors.darkText,
            ).copyWith(height: 1.5),
          ),
          Text(
            word.transliteration,
            style: const TextStyle(fontSize: 12, color: AppColors.primary),
          ),
          Text(
            word.translation,
            style: const TextStyle(fontSize: 12, color: AppColors.darkText),
          ),
        ],
      ),
    );
  }
}

void _showSimilar(
  BuildContext context,
  AyatInsightsCubit insights,
  SurahEntity surah,
  AyatEntity ayat,
) {
  showAppSheet<void>(
    context,
    title: 'Similar verses • ${surah.id}:${ayat.ayatNumber}',
    builder: (ctx) => BlocProvider.value(
      value: insights,
      child: _SimilarBody(surahId: surah.id, ayah: ayat.ayatNumber),
    ),
  );
}

class _SimilarBody extends StatefulWidget {
  const _SimilarBody({required this.surahId, required this.ayah});
  final int surahId;
  final int ayah;

  @override
  State<_SimilarBody> createState() => _SimilarBodyState();
}

class _SimilarBodyState extends State<_SimilarBody> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<AyatInsightsCubit>().loadSimilar(
    widget.surahId,
    widget.ayah,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: BlocBuilder<AyatInsightsCubit, AyatInsightsState>(
        buildWhen: (p, c) => p.similar != c.similar,
        builder: (ctx, state) => _insightBody<List<SimilarVerseEntity>>(
          ctx,
          state.similar,
          _load,
          (list) {
            if (list.isEmpty) {
              return const Center(child: Text('No similar verses recorded.'));
            }
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '${list[i].verseKey}\n${list[i].arabic}\n${list[i].translation}',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
