import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/utils/money_formatter.dart';
import '../../canteen/application/canteen_controller.dart';
import '../../canteen/domain/canteen.dart';
import '../../cart/application/cart_controller.dart';
import '../../menu/application/menu_controller.dart';
import '../../menu/domain/food_item.dart';
import '../domain/order.dart';
import '../domain/receipt.dart';
import 'order_controller.dart';

class ReorderResult {
  const ReorderResult({
    required this.added,
    required this.skipped,
    required this.priceChanges,
  });

  final int added;
  final List<String> skipped;
  final List<String> priceChanges;
}

final reorderControllerProvider =
    NotifierProvider<ReorderController, AsyncValue<ReorderResult?>>(
  ReorderController.new,
);

/// Never blindly recreates an old order. It checks the canteen window, current
/// availability and current prices before touching the cart, and reports every
/// change to the student.
class ReorderController extends Notifier<AsyncValue<ReorderResult?>> {
  @override
  AsyncValue<ReorderResult?> build() => const AsyncData<ReorderResult?>(null);

  Future<ReorderResult?> reorder(Order order) async {
    state = const AsyncLoading<ReorderResult?>();
    state = await AsyncValue.guard<ReorderResult?>(() async {
      final List<Canteen> canteens = await ref.read(canteensProvider.future);
      final int? targetId = order.canteenId == 0 ? null : order.canteenId;
      if (targetId == null) {
        throw const ConflictException('This order has no canteen information.');
      }

      bool open = false;
      String canteenName = 'this canteen';
      for (final Canteen canteen in canteens) {
        if (canteen.id == targetId) {
          open = canteen.canOrder;
          canteenName = canteen.name;
          break;
        }
      }
      if (!open) {
        throw ConflictException('$canteenName is closed or has no food available right now.');
      }

      final int selectedId = ref.read(selectedCanteenIdProvider);
      if (selectedId != targetId) {
        await ref.read(selectedCanteenIdProvider.notifier).select(targetId);
      }

      final Receipt receipt = await ref.read(receiptRepositoryProvider).getReceipt(order.id);
      final CartController cartController = ref.read(cartProvider.notifier);
      await cartController.clear();

      final List<String> skipped = <String>[];
      final List<String> priceChanges = <String>[];
      int added = 0;

      for (final ReceiptItem item in receipt.items) {
        try {
          final FoodItem current = await ref.read(foodRepositoryProvider).detail(item.foodId);
          if (!current.canOrder) {
            skipped.add('${item.name} is unavailable');
            continue;
          }
          if (current.pricePaise != item.pricePaise) {
            priceChanges.add(
              '${item.name}: ${MoneyFormatter.inr(item.pricePaise)} → '
              '${MoneyFormatter.inr(current.pricePaise)}',
            );
          }
          await cartController.add(current, qty: item.qty);
          added++;
        } on Object catch (_) {
          skipped.add('${item.name} is no longer on the menu');
        }
      }

      if (added == 0) {
        throw const ConflictException('None of these items are available right now.');
      }
      return ReorderResult(
        added: added,
        skipped: skipped,
        priceChanges: priceChanges,
      );
    });
    return state.value;
  }
}
