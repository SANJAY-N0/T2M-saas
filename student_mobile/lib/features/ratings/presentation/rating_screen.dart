import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/rating_controller.dart';
import '../domain/order_rating.dart';

class RatingScreen extends ConsumerStatefulWidget {
  const RatingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  int _stars = 5;
  int? _taste;
  int? _quality;
  int? _value;
  final TextEditingController _review = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int? id = int.tryParse(widget.orderId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Invalid order.')));
    }
    final AsyncValue<OrderRating?> existing = ref.watch(existingRatingProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Rate your order')),
      body: existing.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Unable to check existing rating.')),
        data: (OrderRating? rating) {
          if (rating != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.star, size: 48, color: Colors.amber),
                    const SizedBox(height: AppSpacing.m),
                    Text('You rated this order ${rating.stars} stars.',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.s),
                    if (rating.review != null)
                      Text(rating.review!, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('How was your meal?', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.m),
                _StarRow(value: _stars, onChanged: (int v) => setState(() => _stars = v)),
                const SizedBox(height: AppSpacing.l),
                AppTextField(
                  label: 'Review (optional)',
                  controller: _review,
                  maxLines: 4,
                ),
                const SizedBox(height: AppSpacing.l),
                _OptionalStarRow(
                  label: 'Taste',
                  value: _taste,
                  onChanged: (int v) => setState(() => _taste = v),
                ),
                _OptionalStarRow(
                  label: 'Quality',
                  value: _quality,
                  onChanged: (int v) => setState(() => _quality = v),
                ),
                _OptionalStarRow(
                  label: 'Value',
                  value: _value,
                  onChanged: (int v) => setState(() => _value = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Submit rating',
                  isLoading: _submitting,
                  onPressed: _submitting ? null : () => _submit(id),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit(int orderId) async {
    setState(() => _submitting = true);
    try {
      await ref.read(ratingRepositoryProvider).submit(
            orderId,
            RatingDraft(
              stars: _stars,
              review: _review.text.trim().isEmpty ? null : _review.text.trim(),
              taste: _taste,
              quality: _quality,
              value: _value,
            ),
          );
      ref.invalidate(existingRatingProvider(orderId));
      if (mounted) {
        AppSnackbar.show(context, 'Thanks for your feedback!');
        Navigator.of(context).pop();
      }
    } on AppException catch (error) {
      if (mounted) AppSnackbar.show(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Overall rating',
      value: '$value out of 5',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 1; i <= 5; i++)
            IconButton(
              icon: Icon(i <= value ? Icons.star : Icons.star_border, color: Colors.amber),
              iconSize: 36,
              tooltip: '$i stars',
              onPressed: () => onChanged(i),
            ),
        ],
      ),
    );
  }
}

class _OptionalStarRow extends StatelessWidget {
  const _OptionalStarRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(width: 80, child: Text(label)),
        for (int i = 1; i <= 5; i++)
          IconButton(
            icon: Icon(
              value != null && i <= value! ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: 20,
            ),
            tooltip: '$label: $i stars',
            onPressed: () => onChanged(i),
          ),
      ],
    );
  }
}
