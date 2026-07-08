import 'package:equatable/equatable.dart';

/// Failures are user-facing, friendly representations of errors.
/// The presentation layer only ever deals with [Failure], never raw exceptions.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong. Please try again.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Showing cached data if available.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Invalid username or password.']);
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([super.message = 'Your session has expired. Please login again.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'No offline data available.']);
}

class EmptyFailure extends Failure {
  const EmptyFailure([super.message = 'No recipes found.']);
}
