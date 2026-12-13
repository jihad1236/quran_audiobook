import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_audiobook/core/constants/app_backgrounds.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../audio_player/presentation/widgets/player_sheets.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../../domain/repositories/downloads_repository.dart';
import '../bloc/downloads/downloads_bloc.dart';

/// Width from which cards are laid out in two columns.
const double _twoColumnWidth = 600;

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppGradients.night : AppGradients.scaffold,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: BlocListener<DownloadsBloc, DownloadsState>(
            listenWhen: (p, c) => c.error != null && p.error != c.error,
            listener: (context, s) =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(s.error!))),
            child: ResponsiveCenter(
              child: LayoutBuilder(
                builder: (context, constraints) => _DownloadsBody(
                  columns: constraints.maxWidth >= _twoColumnWidth ? 2 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DownloadsBody extends StatelessWidget {
  const _DownloadsBody({required this.columns});
  final int columns;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverMainAxisGroup(
            slivers: [
              const SliverToBoxAdapter(
                child: Column(
                  children: [
                    _Header(),
                    SizedBox(height: 20),
                    _ReciterCard(),
                    SizedBox(height: 16),
                    _StorageCard(),
                  ],
                ),
              ),
              _DownloadsSection(columns: columns, saved: false),
              _DownloadsSection(columns: columns, saved: true),
              if (kIsWeb)
                const SliverToBoxAdapter(child: _UnsupportedCard())
              else
                _SurahSection(columns: columns),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ids of the rows of one section. Selecting this (instead of the items)
/// keeps the section from rebuilding on every progress tick.
class _Ids extends Equatable {
  const _Ids(this.ids);
  final List<String> ids;
  @override
  List<Object?> get props => [ids];
}

class _DownloadsSection extends StatelessWidget {
  const _DownloadsSection({required this.columns, required this.saved});
  final int columns;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, _Ids>(
      selector: (s) => _Ids([
        for (final i in s.items)
          if ((i.status == DownloadStatus.completed) == saved) i.id,
      ]),
      builder: (context, sel) {
        final ids = sel.ids;
        if (ids.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: _Label(
                saved ? 'Saved · ${ids.length} surahs' : 'Downloading',
              ),
            ),
            if (columns == 1)
              SliverList.builder(
                addRepaintBoundaries: false,
                itemCount: ids.length,
                itemBuilder: (_, i) => Padding(
                  key: ValueKey(ids[i]),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RepaintBoundary(child: _DownloadRow(id: ids[i])),
                ),
              )
            else
              SliverGrid.builder(
                addRepaintBoundaries: false,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 112,
                ),
                itemCount: ids.length,
                itemBuilder: (_, i) => RepaintBoundary(
                  key: ValueKey(ids[i]),
                  child: _DownloadRow(id: ids[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SurahSection extends StatelessWidget {
  const _SurahSection({required this.columns});
  final int columns;

  @override
  Widget build(BuildContext context) {
    final surahs = context.select((QuranLibraryBloc b) => b.state.allSurahs);
    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: _Label('Download a Surah')),
        BlocSelector<AudioPlayerBloc, AudioPlayerState, ReciterEntity?>(
          selector: (a) => a.selectedReciter,
          builder: (context, reciter) {
            if (reciter == null) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }
            if (columns == 1) {
              return SliverList.builder(
                addRepaintBoundaries: false,
                itemCount: surahs.length,
                itemBuilder: (_, i) => Padding(
                  key: ValueKey(surahs[i].id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RepaintBoundary(
                    child: _SurahDownloadTile(
                      surah: surahs[i],
                      reciter: reciter,
                    ),
                  ),
                ),
              );
            }
            return SliverGrid.builder(
              addRepaintBoundaries: false,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 76,
              ),
              itemCount: surahs.length,
              itemBuilder: (_, i) => RepaintBoundary(
                key: ValueKey(surahs[i].id),
                child: _SurahDownloadTile(surah: surahs[i], reciter: reciter),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _UnsupportedCard extends StatelessWidget {
  const _UnsupportedCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: AppColors.muted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                downloadsUnsupportedMessage,
                style: AppTextStyles.headingSmall(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 26, 0, 12),
    child: Text(
      text.toUpperCase(),
      style: AppTextStyles.caption(
        context,
      ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.6, fontSize: 13),
    ),
  );
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : Colors.white,
      shape: const CircleBorder(),
      elevation: isDark ? 0 : 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 22,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: canPop
              ? _CircleBtn(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => context.pop(),
                )
              : null,
        ),
        Expanded(
          child: Text(
            'Downloads',
            textAlign: TextAlign.center,
            style: AppTextStyles.headingMedium(context)
                .copyWith(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _ReciterCard extends StatelessWidget {
  const _ReciterCard();

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    return BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
      buildWhen: (p, c) => p.selectedReciter != c.selectedReciter,
      builder: (context, a) {
        final name = a.selectedReciter?.name ?? 'Reciter';
        final initials = name
            .split(' ')
            .where((w) => w.isNotEmpty)
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();
        return AppCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: AppGradients.brand,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DOWNLOADING FOR',
                      style: AppTextStyles.caption(context)
                          .copyWith(letterSpacing: 1.4, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headingSmall(context)
                          .copyWith(fontSize: 17),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.mint,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => showReciterSheet(context),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    child: Text(
                      'Change',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, double>(
      selector: (s) => s.totalDownloadedMb,
      builder: (context, mb) => _StorageView(mb: mb),
    );
  }
}

class _StorageView extends StatelessWidget {
  const _StorageView({required this.mb});
  final double mb;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AppBackgrounds.playerMandala,
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STORAGE',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    text: mb.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                    children: [
                      TextSpan(
                        text: ' MB used offline',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.storage_rounded,
            size: 32,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}

class _SurahDownloadTile extends StatelessWidget {
  const _SurahDownloadTile({required this.surah, required this.reciter});
  final SurahEntity surah;
  final ReciterEntity reciter;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, DownloadItemEntity?>(
      selector: (s) => s.find(surah.id, reciter.id),
      builder: (context, d) => _SurahDownloadView(
        surah: surah,
        d: d,
        onDownload: () => context.read<DownloadsBloc>().add(
          StartDownloadEvent(surah, reciter),
        ),
      ),
    );
  }
}

class _SurahDownloadView extends StatelessWidget {
  const _SurahDownloadView({
    required this.surah,
    required this.d,
    required this.onDownload,
  });
  final SurahEntity surah;
  final DownloadItemEntity? d;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dl = d;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? AppColors.glass : AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${surah.id}',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.primary,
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
                  surah.nameEnglish,
                  style: AppTextStyles.headingSmall(context),
                ),
                Text(
                  '${surah.totalAyat} Ayat',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          switch (dl?.status) {
            DownloadStatus.completed => const Icon(
              Icons.offline_pin_rounded,
              color: AppColors.primary,
            ),
            DownloadStatus.downloading => SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: dl!.progress == 0 ? null : dl.progress,
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            ),
            _ => IconButton(
              icon: const Icon(
                Icons.download_rounded,
                color: AppColors.primary,
              ),
              onPressed: onDownload,
            ),
          },
        ],
      ),
    );
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsBloc, DownloadsState, DownloadItemEntity?>(
      selector: (s) => s.byId(id),
      builder: (context, item) =>
          item == null ? const SizedBox.shrink() : _DownloadRowView(item: item),
    );
  }
}

class _DownloadRowView extends StatelessWidget {
  const _DownloadRowView({required this.item});
  final DownloadItemEntity item;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DownloadsBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = item.status == DownloadStatus.completed;
    final paused = item.status == DownloadStatus.paused;
    final running = item.status == DownloadStatus.downloading;
    final pct = (item.progress * 100).round();
    final subtitle = switch (item.status) {
      DownloadStatus.completed => '${item.reciterName} · ${item.totalMb} MB',
      DownloadStatus.downloading =>
        '$pct% · ${(item.totalMb * item.progress).toStringAsFixed(1)} MB of ${item.totalMb} MB',
      DownloadStatus.paused => 'Paused · $pct%',
      DownloadStatus.notStarted => 'Not downloaded',
    };
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: paused
                  ? (isDark ? AppColors.glass : AppColors.mintSoft)
                  : (isDark ? AppColors.glass : AppColors.mint),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${item.surahId}',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.surahName,
                  style: AppTextStyles.headingSmall(context),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(context).copyWith(
                    color: paused ? AppColors.gold : null,
                    fontWeight: paused ? FontWeight.w600 : null,
                  ),
                ),
                if (running || paused) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: item.progress,
                    minHeight: 6,
                    color: paused ? AppColors.gold : AppColors.greenBright,
                    backgroundColor: AppColors.mint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (running)
            _RoundAction(
              icon: Icons.pause_rounded,
              filled: false,
              onTap: () => bloc.add(PauseDownloadEvent(item.id)),
            ),
          if (paused)
            _RoundAction(
              icon: Icons.play_arrow_rounded,
              filled: true,
              onTap: () => bloc.add(ResumeDownloadEvent(item.id)),
            ),
          if (running || paused) const SizedBox(width: 4),
          IconButton(
            tooltip: done ? 'Delete' : 'Cancel',
            icon: Icon(
              done ? Icons.delete_outline_rounded : Icons.close_rounded,
              color: AppColors.muted,
            ),
            onPressed: () => bloc.add(DeleteDownloadEvent(item.id)),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.filled,
    required this.onTap,
  });
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    customBorder: const CircleBorder(),
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: filled ? AppGradients.brand : null,
        color: filled ? null : AppColors.mintSoft,
        border: filled ? null : Border.all(color: AppColors.lightBorder),
      ),
      child: Icon(
        icon,
        size: 22,
        color: filled ? Colors.white : AppColors.primaryDark,
      ),
    ),
  );
}
