import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/shared/widgets/top_reminder.dart';
import '../../core/storage/local_storage.dart';
import '../router/app_router.dart' show rootNavigatorKey;
import '../router/route_names.dart';
import '../../core/constants/app_icons.dart';

/// Shows the daily-reading reminder banner at most [maxShows] times in total
/// (count persisted across launches).
class ReminderService {
  ReminderService(this._storage);

  static const maxShows = 3;

  final LocalStorage _storage;

  int get shownCount =>
      int.tryParse(_storage.getString(StorageKeys.reminderShown) ?? '') ?? 0;

  /// Called once per launch when the reminder setting is on.
  Future<void> maybeShow() async {
    final count = shownCount;
    if (count >= maxShows) return;
    if (_present(
      title: 'Time for your daily Quran',
      message:
          'A few ayahs a day keep the heart close. Pick up where you left off.',
      action: 'Listen',
    )) {
      await _storage.setString(StorageKeys.reminderShown, '${count + 1}');
    }
  }

  /// Confirmation when the user turns the reminder on (not counted).
  void showEnabledPreview() => _present(
    title: 'Daily reminder is on',
    message: 'We will gently remind you to read and listen each day.',
    icon: Icons.notifications_active_rounded,
    duration: const Duration(seconds: 4),
  );

  bool _present({
    required String title,
    required String message,
    String? action,
    Object icon = AppIcons.quran,
    Duration duration = const Duration(seconds: 7),
  }) {
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return false;
    TopReminder.show(
      overlay,
      title: title,
      message: message,
      icon: icon,
      duration: duration,
      actionLabel: action,
      onAction: action == null
          ? null
          : () => GoRouter.of(overlay.context).go(RouteNames.quran),
    );
    return true;
  }
}
