import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

/// Skeleton placeholder for list-heavy screens (menu, orders, notifications).
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.items = 4, this.withImage = true});

  final int items;
  final bool withImage;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base = isDark ? const Color(0xFF22262B) : const Color(0xFFE8ECE9);
    final Color highlight = isDark ? const Color(0xFF2E343A) : const Color(0xFFF5F7F5);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
        itemBuilder: (BuildContext context, int index) => Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (withImage)
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: base,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            if (withImage) const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(height: 14, width: double.infinity, color: base),
                  const SizedBox(height: AppSpacing.s),
                  Container(height: 12, width: MediaQuery.sizeOf(context).width * 0.4, color: base),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
