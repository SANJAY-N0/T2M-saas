/// All navigation paths in one place. Feature screens must not hard-code routes.
abstract final class RoutePaths {
  static const String splash = '/';
  static const String login = '/login';

  static const String home = '/home';
  static const String explore = '/explore';
  static const String orders = '/orders';
  static const String favorites = '/favorites';
  static const String profile = '/profile';

  static const String canteens = '/canteens';
  static const String menu = '/home/menu';
  static const String search = '/search';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String profileEdit = '/profile/edit';
  static const String changePassword = '/profile/password';

  static String foodDetails(String id) => '/foods/$id';
  static String orderDetails(String id) => '/orders/$id';
  static String orderTracking(String id) => '/orders/$id/track';
  static String orderReceipt(String id) => '/orders/$id/receipt';
  static String orderRating(String id) => '/orders/$id/rate';
  static String orderConfirmation(String id) => '/orders/confirmation/$id';
}
