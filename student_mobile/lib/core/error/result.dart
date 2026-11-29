import 'app_exception.dart';

/// Lightweight result type for synchronous use cases (cart math, reorder
/// validation). Async flows use Riverpod's `AsyncValue` instead.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R fold<R>(R Function(T value) onSuccess, R Function(AppException error) onFailure) =>
      switch (this) {
        Success<T>(:final T value) => onSuccess(value),
        Failure<T>(:final AppException error) => onFailure(error),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final AppException error;
}
