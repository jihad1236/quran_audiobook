import 'package:flutter/material.dart';

import '../../../../app/reminders/azan_service.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/prayer_times.dart';
import '../pages/explore_common.dart';

/// Turns the azan alarm on or off and picks which prayers call it.
class AzanCard extends StatefulWidget {
  const AzanCard({super.key, required this.service, required this.query});

  final AzanService service;
  final PrayerQuery query;

  @override
  State<AzanCard> createState() => _AzanCardState();
}

class _AzanCardState extends State<AzanCard> {
  /// Re-checks permissions when the user comes back from system settings.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: widget.service.sync,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => ToolCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Azan alarm',
                    style: AppTextStyles.headingSmall(context),
                  ),
                ),
                Switch(
                  value: service.enabled,
                  onChanged: (on) =>
                      on ? service.enable(widget.query) : service.disable(),
                ),
              ],
            ),
            Text(
              service.enabled
                  ? 'Plays at prayer time in ${service.query.location.name}, '
                        'even when the app is closed.'
                  : 'Hear the azan at prayer time, even when the app is closed.',
              style: AppTextStyles.caption(context),
            ),
            if (service.enabled) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in AzanService.prayers)
                    FilterChip(
                      label: Text(PrayerTimes.displayName(p)),
                      selected: service.selected.contains(p),
                      onSelected: (_) => service.togglePrayer(p),
                    ),
                ],
              ),
            ],
            if (service.problem case final problem?) ...[
              const SizedBox(height: 8),
              Text(problem, style: AppTextStyles.body(context)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Turns the Sehri and Iftar azan on or off for Ramadan.
class RamadanReminderCard extends StatelessWidget {
  const RamadanReminderCard({
    super.key,
    required this.service,
    required this.query,
  });

  final AzanService service;
  final PrayerQuery query;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: service,
    builder: (context, _) => ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sehri & Iftar reminder',
                  style: AppTextStyles.headingSmall(context),
                ),
              ),
              Switch(
                value: service.ramadanEnabled,
                onChanged: (on) => on
                    ? service.enableRamadan(query)
                    : service.disableRamadan(),
              ),
            ],
          ),
          Text(
            service.ramadanEnabled
                ? 'The azan plays at every Sehri end and Iftar of Ramadan in '
                      '${service.ramadanQuery.location.name}.'
                : 'Hear the azan at Sehri end and Iftar throughout Ramadan.',
            style: AppTextStyles.caption(context),
          ),
          if (service.ramadanEnabled)
            if (service.problem case final problem?) ...[
              const SizedBox(height: 8),
              Text(problem, style: AppTextStyles.body(context)),
            ],
        ],
      ),
    ),
  );
}
