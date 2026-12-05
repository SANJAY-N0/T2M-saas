import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/canteen_card.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/domain/cart.dart';
import '../application/canteen_controller.dart';
import '../domain/canteen.dart';

class CanteenSelectionScreen extends ConsumerWidget {
  const CanteenSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Canteen>> canteens = ref.watch(canteensProvider);
    final int selectedId = ref.watch(selectedCanteenIdProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select canteen')),
      body: canteens.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 3, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load canteens',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(canteensProvider),
        ),
        data: (List<Canteen> list) {
          if (list.isEmpty) {
            return const Center(child: Text('No canteens are available right now.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.l),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
            itemBuilder: (BuildContext context, int index) {
              final Canteen canteen = list[index];
              return CanteenCard(
                canteen: canteen,
                selected: canteen.id == selectedId,
                onTap: () async {
                  final Cart cart = ref.read(cartProvider).value ?? Cart.empty;
                  if (cart.items.isNotEmpty && cart.canteenId != canteen.id) {
                    final bool? confirmed = await showConfirmationDialog(
                      context: context,
                      title: 'Switch canteen?',
                      message: 'Your cart belongs to another canteen and will be cleared.',
                      confirmLabel: 'Switch',
                      isDestructive: true,
                    );
                    if (confirmed != true || !context.mounted) return;
                    await ref.read(cartProvider.notifier).clear();
                  }
                  await ref
                      .read(selectedCanteenIdProvider.notifier)
                      .select(canteen.id);
                  ref.read(realtimeServiceProvider).joinRoom('canteen:${canteen.id}');
                  if (context.mounted) {
                    AppSnackbar.show(context, '${canteen.name} selected');
                    context.pop();
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
