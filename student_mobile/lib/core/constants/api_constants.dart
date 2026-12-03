/// Environment-driven API configuration.
///
/// No secrets belong here: the backend owns JWT signing and Cashfree keys.
/// Override for a real device with:
///   flutter run --dart-define=API_BASE_URL=http://YOUR_DEVICE_IP:4000/api
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000/api',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);

  static const String tokenStorageKey = 'ttm_access_token';

  /// Public Cashfree hosted-checkout base. No secrets here — the backend
  /// creates the session and the payment is verified server-side only.
  static const String cashfreeCheckoutBase = String.fromEnvironment(
    'CASHFREE_CHECKOUT_URL',
    defaultValue: 'https://sandbox.cashfree.com/pg/orders/sessions',
  );
}
