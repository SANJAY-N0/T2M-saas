import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../models/order_status.dart';

/// Vertical progress indicator. Labels are always rendered so state is not
/// communicated by colour alone. Exception states get a distinct banner.
class OrderStatusTimeline extends StatelessWidget {
  const OrderStatusTimeline({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    if (status.isException) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.info_outline, color: AppColors.error),
            const SizedBox(width: AppSpacing.m),
            Text(
              status.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.error),
            ),
          ],
        ),
      );
    }

    final int currentIndex = OrderStatusX.progressStages.indexOf(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < OrderStatusX.progressStages.length; i++)
          _stage(
            context: context,
            stage: OrderStatusX.progressStages[i],
            state: i < currentIndex
                ? _StageState.done
                : i == currentIndex
                    ? _StageState.current
                    : _StageState.pending,
            isLast: i == OrderStatusX.progressStages.length - 1,
          ),
      ],
    );
  }

  Widget _stage({
    required BuildContext context,
    required OrderStatus stage,
    required _StageState state,
    required bool isLast,
  }) {
    final Color color = switch (state) {
      _StageState.done || _StageState.current => AppColors.primary,
      _StageState.pending => Theme.of(context).colorScheme.outline,
    };
    final IconData icon = switch (state) {
      _StageState.done => Icons.check_circle,
      _StageState.current => Icons.radio_button_checked,
      _StageState.pending => Icons.radio_button_unchecked,
    };

    return Semantics(
      label: '${stage.label}, ${state.label}',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: 32,
              child: Column(
                children: <Widget>[
                  Icon(icon, size: 20, color: color),
                  if (!isLast)
                    Expanded(
                      child: Container(width: 2, color: color.withValues(alpha: 0.4)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.l, left: AppSpacing.s),
              child: Text(
                stage.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: state == _StageState.pending
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : null,
                      fontWeight: state == _StageState.current ? FontWeight.w700 : null,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StageState { done, current, pending }

extension _StageStateX on _StageState {
  String get label => switch (this) {
        _StageState.done => 'done',
        _StageState.current => 'current',
        _StageState.pending => 'pending',
      };
}
