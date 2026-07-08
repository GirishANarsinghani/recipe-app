import 'package:recipe/core/error/failures.dart';

/// A minimal Either-like type used across the domain layer so repositories
/// never throw raw exceptions towards the presentation layer.
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = ResultFailure<T>;

  R fold<R>(R Function(Failure failure) onFailure, R Function(T data) onSuccess) {
    final self = this;
    if (self is Success<T>) return onSuccess(self.data);
    if (self is ResultFailure<T>) return onFailure(self.failure);
    throw StateError('Unreachable');
  }

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultFailure<T>;
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class ResultFailure<T> extends Result<T> {
  final Failure failure;
  const ResultFailure(this.failure);
}
