import 'package:dio/dio.dart';
import 'package:recipe/core/error/exceptions.dart';

/// Maps raw [DioException]s into typed app exceptions so the data layer
/// never has to inspect Dio-specific error shapes.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    Exception mapped;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        mapped = NetworkException();
        break;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode == 401) {
          mapped = UnauthorizedException();
        } else if (statusCode == 400 &&
            err.requestOptions.path.contains('/auth/login')) {
          mapped = InvalidCredentialsException();
        } else {
          mapped = ServerException(
            message: _extractMessage(err) ?? 'Server error occurred',
            statusCode: statusCode,
          );
        }
        break;
      case DioExceptionType.cancel:
        mapped = ServerException(message: 'Request cancelled');
        break;
      default:
        mapped = NetworkException(message: err.message ?? 'Unexpected network error');
    }

    handler.next(err.copyWith(error: mapped));
  }

  String? _extractMessage(DioException err) {
    final data = err.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return null;
  }
}
