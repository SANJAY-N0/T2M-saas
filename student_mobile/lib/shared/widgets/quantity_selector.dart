import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 10,
    this.enabled = true,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _stepButton(
          context: context,
          icon: Icons.remove,
          label: 'Decrease quantity',
          enabled: enabled && value > min,
          onPressed: () => onChanged(value - 1),
        ),
        Semantics(
          label: 'Quantity',
          value: '$value',
          child: SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        _stepButton(
          context: context,
          icon: Icons.add,
          label: 'Increase quantity',
          enabled: enabled && value < max,
          onPressed: () => onChanged(value + 1),
        ),
      ],
    );
  }

  Widget _stepButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon),
        tooltip: label,
        constraints: const BoxConstraints(
          minWidth: AppSpacing.touchTarget,
          minHeight: AppSpacing.touchTarget,
        ),
      ),
    );
  }
}
