import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../models/availability.dart';

/// Label + icon + colour: state is never conveyed by colour alone.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge(this.availability, {super.key, this.compact = false});

  final Availability availability;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color color = _color(availability);
    final IconData icon = _icon(availability);

    return Semantics(
      label: 'Availability: ${availability.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              availability.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Color _color(Availability value) => switch (value) {
        Availability.available => AppColors.success,
        Availability.lowStock => AppColors.warning,
        Availability.outOfStock => AppColors.neutral,
        Availability.unavailable => AppColors.error,
      };

  IconData _icon(Availability value) => switch (value) {
        Availability.available => Icons.check_circle_outline,
        Availability.lowStock => Icons.warning_amber_outlined,
        Availability.outOfStock => Icons.inventory_2_outlined,
        Availability.unavailable => Icons.block_outlined,
      };
}
