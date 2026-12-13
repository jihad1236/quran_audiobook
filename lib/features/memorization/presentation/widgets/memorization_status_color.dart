import 'package:flutter/painting.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/memorization_entity.dart';

extension MemorizationStatusColor on MemorizationStatus {
  Color get color => switch (this) {
    MemorizationStatus.notStarted => AppColors.muted,
    MemorizationStatus.learning => AppColors.gold,
    MemorizationStatus.practicing => AppColors.primary,
    MemorizationStatus.memorized => AppColors.green,
  };
}
