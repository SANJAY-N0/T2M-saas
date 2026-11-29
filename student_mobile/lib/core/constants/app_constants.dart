/// Product-wide constants that are safe to share across layers.
abstract final class AppConstants {
  static const String appName = 'TimeToMeal';

  /// Assumption until the backend exposes an explicit availability state:
  /// stock at or below this threshold is shown as "Low stock".
  static const int lowStockThreshold = 10;

  /// The backend caps order quantity at 10 per line item.
  static const int maxQuantityPerItem = 10;
  static const int minQuantityPerItem = 1;
}
