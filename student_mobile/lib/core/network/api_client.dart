import 'package:dio/dio.dart';

import '../error/app_exception.dart';

/// Thin, typed wrapper around Dio. Providers/repositories call this; widgets
/// never see Dio, response codes, or raw JSON.
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) =>
      _request(() => _dio.get<dynamic>(path, queryParameters: queryParameters));

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
  }) =>
      _request(() => _dio.post<dynamic>(path, data: body));

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
  }) =>
      _request(() => _dio.patch<dynamic>(path, data: body));

  Future<Map<String, dynamic>> deleteJson(String path) =>
      _request(() => _dio.delete<dynamic>(path));

  Future<Map<String, dynamic>> _request(
    Future<Response<dynamic>> Function() action,
  ) async {
    try {
      final Response<dynamic> response = await action();
      final Object? data = response.data;
      if (data is Map<String, dynamic>) return data;
      throw const ServerException('Unexpected response format from server.');
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      final Object? mapped = error.error;
      if (mapped is AppException) throw mapped;
      throw const NetworkException();
    }
  }
}
