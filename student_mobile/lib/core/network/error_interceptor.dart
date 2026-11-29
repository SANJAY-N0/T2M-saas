import 'package:dio/dio.dart';

import '../error/app_exception.dart';

/// Converts transport/HTTP errors into domain exceptions before they reach
/// providers. User-facing text stays generic; details are for logs only.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final AppException exception = _map(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
      ),
    );
  }

  AppException _map(DioException err) {
    final Response<dynamic>? response = err.response;
    final int? status = response?.statusCode;
    final String serverMessage = _serverMessage(response?.data);

    if (status == null) {
      switch (err.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
        case DioExceptionType.connectionError:
          return NetworkException();
        case DioExceptionType.cancel:
          return const UnknownException('Request was cancelled.');
        case DioExceptionType.badCertificate:
          return const NetworkException('Secure connection could not be verified.');
        case DioExceptionType.badResponse:
        case DioExceptionType.unknown:
          return NetworkException();
      }
    }

    switch (status) {
      case 400:
      case 422:
        return ValidationException(serverMessage, statusCode: status);
      case 401:
        return UnauthorizedException();
      case 403:
        return ForbiddenException();
      case 404:
        return NotFoundException();
      case 409:
        return ConflictException(serverMessage, statusCode: status);
      default:
        if (status >= 500) return ServerException();
        return UnknownException(serverMessage);
    }
  }

  String _serverMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final Object? message = data['error'] ?? data['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    return 'The request could not be completed.';
  }
}
