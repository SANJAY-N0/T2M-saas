import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../models/availability.dart';
import '../models/money.dart';
import '../../features/menu/domain/food_item.dart';
import 'availability_badge.dart';
import 'price_text.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.food,
    this.onTap,
    this.compact = false,
  });

  final FoodItem food;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '${food.name}, ${Money(food.pricePaise).formatted}, '
          '${food.availability.label}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                _FoodThumbnail(food: food),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            food.isVeg ? Icons.circle : Icons.square,
                            color: food.isVeg ? AppColors.success : AppColors.error,
                            size: 10,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              food.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      PriceText(food.pricePaise, style: Theme.of(context).textTheme.bodyMedium),
                      if (!compact) ...<Widget>[
                        const SizedBox(height: AppSpacing.s),
                        Row(
                          children: <Widget>[
                            AvailabilityBadge(food.availability, compact: true),
                            if (food.ratingCount > 0) ...<Widget>[
                              const SizedBox(width: AppSpacing.s),
                              const Icon(Icons.star, size: 12, color: Colors.amber),
                              Text(
                                '${food.ratingAvg?.toStringAsFixed(1) ?? '—'} '
                                '(${food.ratingCount})',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FoodThumbnail extends StatelessWidget {
  const _FoodThumbnail({required this.food});

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(food.displayEmoji, style: const TextStyle(fontSize: 28)),
    );

    final String? url = food.imageUrl;
    if (url == null || url.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: CachedNetworkImage(
        imageUrl: url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}
