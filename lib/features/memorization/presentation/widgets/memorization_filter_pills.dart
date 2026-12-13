import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/memorization_entity.dart';
import 'memorization_status_color.dart';

class MemorizationFilterPills extends StatelessWidget {
  const MemorizationFilterPills({super.key, required this.filter});

  final ValueNotifier<MemorizationStatus?> filter;

  static const _statuses = MemorizationStatus.values;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ValueListenableBuilder<MemorizationStatus?>(
        valueListenable: filter,
        builder: (context, current, _) => ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _statuses.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _FilterPill(
                label: 'All',
                color: AppColors.primary,
                active: current == null,
                onTap: () => filter.value = null,
              );
            }
            final s = _statuses[i - 1];
            return _FilterPill(
              label: s.label,
              color: s.color,
              active: current == s,
              onTap: () => filter.value = s,
            );
          },
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: active ? color : color.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : color,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
