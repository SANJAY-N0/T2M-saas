import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/canteen/domain/canteen.dart';
import 'availability_badge.dart';

class CanteenCard extends StatelessWidget {
  const CanteenCard({
    super.key,
    required this.canteen,
    required this.selected,
    this.onTap,
  });

  final Canteen canteen;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${canteen.name}, ${canteen.isOpen ? "open" : "closed"}, '
          'hours ${canteen.hours}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.restaurant,
                      color: selected ? AppColors.primary : Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(canteen.name, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    if (selected)
                      const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  children: <Widget>[
                    _StatusDot(isOpen: canteen.isOpen),
                    const SizedBox(width: AppSpacing.s),
                    Text(
                      canteen.isOpen ? 'OPEN' : 'CLOSED',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: canteen.isOpen ? AppColors.success : AppColors.error,
                          ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Text(canteen.hours, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  children: <Widget>[
                    AvailabilityBadge(canteen.availability, compact: true),
                    const SizedBox(width: AppSpacing.s),
                    Text(
                      '${canteen.availableItemCount} items available',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  canteen.estimatedPrepMinutes == null
                      ? 'Estimated preparation time unavailable'
                      : 'Estimated preparation: ${canteen.estimatedPrepMinutes} min',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOpen ? AppColors.success : AppColors.error,
      ),
    );
  }
}
