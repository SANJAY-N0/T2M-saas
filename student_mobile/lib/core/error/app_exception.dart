/// Typed failures so UI can render specific messages/retry actions instead of
/// generic "something went wrong" strings.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection. Please try again.']);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Your session has expired. Please sign in again.']);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'You do not have access to this.']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'The requested item was not found.']);
}

final class ConflictException extends AppException {
  const ConflictException(super.message, {super.statusCode});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.statusCode});
}

final class ServerException extends AppException {
  const ServerException([super.message = 'Something went wrong on our side. Please try again.']);
}

final class UnknownException extends AppException {
  const UnknownException([super.message = 'Something went wrong. Please try again.']);
}

/// Raised by repository methods whose backend endpoint is not deployed yet.
/// The UI reports this honestly instead of faking a successful save.
/// A cart may only contain items from one canteen.
final class CanteenConflictException extends AppException {
  const CanteenConflictException([
    super.message = 'Your cart contains items from another canteen. '
        'Clear it before adding items from this canteen.',
  ]);
}

final class UnimplementedException extends AppException {
  const UnimplementedException([
    super.message = 'This feature is not available on the server yet.',
  ]);
}
