/// Exceptions thrown by the data layer (datasources). These are caught by
/// repositories and converted into [Failure]s for the domain/presentation layer.
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  ServerException({required this.message, this.statusCode});
}

class NetworkException implements Exception {
  final String message;

  NetworkException({this.message = 'No internet connection'});
}

class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException({this.message = 'Session expired, please login again'});
}

class CacheException implements Exception {
  final String message;

  CacheException({this.message = 'No cached data available'});
}

class InvalidCredentialsException implements Exception {
  final String message;

  InvalidCredentialsException({this.message = 'Invalid username or password'});
}
