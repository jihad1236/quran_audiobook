import 'package:flutter/material.dart';

import '../../domain/entities/prayer_location.dart';
import '../../domain/entities/prayer_query.dart';
import '../widgets/explore_status_views.dart';
import 'explore_common.dart';
import 'ramadan_page.dart';

/// Finds the device's position, then shows the Ramadan calendar for it (or for
/// the default city when it cannot be found). Needs a `RamadanCubit` above it.
class RamadanHerePage extends StatefulWidget {
  const RamadanHerePage({super.key, required this.locate});

  final Future<PrayerLocation?> Function() locate;

  @override
  State<RamadanHerePage> createState() => _RamadanHerePageState();
}

class _RamadanHerePageState extends State<RamadanHerePage> {
  late final Future<PrayerLocation?> _location = widget.locate();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _location,
    builder: (context, snapshot) =>
        snapshot.connectionState != ConnectionState.done
        ? const ToolScaffold(title: 'Ramadan', body: ExploreLoadingView())
        : RamadanPage(
            query: PrayerQuery.initial.copyWith(location: snapshot.data),
          ),
  );
}
