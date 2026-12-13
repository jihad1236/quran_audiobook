import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../bloc/downloads/downloads_bloc.dart';
import '../widgets/download_row.dart';
import '../widgets/downloads_header.dart';
import '../widgets/downloads_reciter_card.dart';
import '../widgets/downloads_storage_card.dart';
import '../widgets/surah_download_tile.dart';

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
                    DownloadsHeader(),
                    SizedBox(height: 20),
                    DownloadsReciterCard(),
                    SizedBox(height: 16),
                    DownloadsStorageCard(),
                  ],
                ),
              ),
              _DownloadsSection(columns: columns, saved: false),
              _DownloadsSection(columns: columns, saved: true),
              if (kIsWeb)
                const SliverToBoxAdapter(child: DownloadsUnsupportedCard())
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
              child: DownloadsSectionLabel(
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
                  child: RepaintBoundary(child: DownloadRow(id: ids[i])),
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
                  child: DownloadRow(id: ids[i]),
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
        const SliverToBoxAdapter(
          child: DownloadsSectionLabel('Download a Surah'),
        ),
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
                    child: SurahDownloadTile(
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
                child: SurahDownloadTile(surah: surahs[i], reciter: reciter),
              ),
            );
          },
        ),
      ],
    );
  }
}
