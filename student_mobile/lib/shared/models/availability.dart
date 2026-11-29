import '../../core/constants/app_constants.dart';

enum Availability { available, lowStock, outOfStock, unavailable }

/// Derives a display state from the backend's authoritative fields.
/// The threshold is a UI assumption until the backend exposes an explicit state.
Availability availabilityFromServer({
  required bool isAvailable,
  required int stockQty,
}) {
  if (!isAvailable) return Availability.unavailable;
  if (stockQty <= 0) return Availability.outOfStock;
  if (stockQty <= AppConstants.lowStockThreshold) return Availability.lowStock;
  return Availability.available;
}

extension AvailabilityX on Availability {
  String get label => switch (this) {
        Availability.available => 'Available',
        Availability.lowStock => 'Low stock',
        Availability.outOfStock => 'Out of stock',
        Availability.unavailable => 'Unavailable',
      };

  /// Unavailable items can never be added to a cart; low stock still can.
  bool get canOrder => switch (this) {
        Availability.available || Availability.lowStock => true,
        Availability.outOfStock || Availability.unavailable => false,
      };
}
