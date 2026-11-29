import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../network/api_client.dart';
import '../network/auth_event_bus.dart';
import '../network/auth_interceptor.dart';
import '../network/error_interceptor.dart';
import '../network/network_info.dart';
import '../network/realtime_service.dart';
import '../storage/app_preferences.dart';
import '../storage/secure_token_storage.dart';

/// Infrastructure providers. Feature providers depend on these abstractions,
/// so tests override a single provider instead of mocking widgets.

final tokenStorageProvider = Provider<TokenStorage>((Ref ref) {
  return SecureTokenStorage(const FlutterSecureStorage());
});

final preferencesProvider = FutureProvider<PreferencesStorage>((Ref ref) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return SharedPreferencesStorage(prefs);
});

final authEventBusProvider = Provider<AuthEventBus>((Ref ref) {
  final AuthEventBus bus = AuthEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});

final networkInfoProvider = Provider<NetworkInfo>((Ref ref) {
  return ConnectivityNetworkInfo(Connectivity());
});

final dioProvider = Provider<Dio>((Ref ref) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: <String, dynamic>{'Content-Type': 'application/json'},
    ),
  );
  dio.interceptors.addAll(<Interceptor>[
    AuthInterceptor(ref.read(tokenStorageProvider), ref.read(authEventBusProvider)),
    ErrorInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider<ApiClient>((Ref ref) {
  return ApiClient(ref.read(dioProvider));
});

final realtimeServiceProvider = Provider<RealtimeService>((Ref ref) {
  final RealtimeService service = RealtimeService(ref.read(tokenStorageProvider));
  ref.onDispose(service.dispose);
  return service;
});
