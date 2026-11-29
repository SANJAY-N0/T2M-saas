import 'package:flutter/material.dart';

/// Horizontal filter chip. Filtering by category is done locally in the
/// feature state — selecting one must not trigger a backend request.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      label: '$label category',
      child: FilterChip(
        label: Text(label),
        avatar: icon == null ? null : Icon(icon, size: 16),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false,
      ),
    );
  }
}
