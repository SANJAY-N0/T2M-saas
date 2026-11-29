/// Centralised API paths. The mobile app consumes the same Express backend as
/// the PWA. Paths prefixed with `TODO(gap)` are not implemented backend-side yet.
abstract final class ApiEndpoints {
  // Auth & student
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String studentProfile = '/students/me'; // TODO(gap)
  static const String changePassword = '/students/change-password'; // TODO(gap)

  // Canteens & menu
  static const String canteens = '/canteens'; // TODO(gap)
  static const String categories = '/categories'; // TODO(gap)
  static const String cartValidate = '/cart/validate'; // TODO(gap)
  static String canteen(int id) => '/canteens/$id'; // TODO(gap)
  static String menu(int canteenId) => '/menu/$canteenId';
  static String food(int id) => '/foods/$id'; // TODO(gap)
  static String foods({int? canteenId, String? category, String? query}) {
    final Map<String, String> params = <String, String>{};
    if (canteenId != null) params['canteenId'] = '$canteenId';
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (query != null && query.isNotEmpty) params['q'] = query;
    final String queryString = params.entries
        .map((MapEntry<String, String> entry) => '${entry.key}=${Uri.encodeComponent(entry.value)}')
        .join('&');
    return '/foods${queryString.isEmpty ? '' : '?$queryString'}'; // TODO(gap)
  }

  // Orders & payments
  static const String orders = '/orders';
  static String order(int id) => '/orders/$id';
  static String orderStatus(int id) => '/orders/$id/status'; // TODO(gap)
  static String cancelOrder(int id) => '/orders/$id/cancel'; // TODO(gap)
  static String orderRating(int id) => '/orders/$id/rating'; // TODO(gap)
  static const String createPayment = '/payments/create';
  static String paymentStatus(int id) => '/payments/status/$id';

  // Differentiators
  static const String favorites = '/favorites'; // TODO(gap)
  static String favorite(int foodId) => '/favorites/$foodId'; // TODO(gap)
  static const String notifications = '/notifications'; // TODO(gap)
  static String markNotificationRead(int id) => '/notifications/$id/read'; // TODO(gap)
}
