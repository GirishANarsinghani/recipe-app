import 'package:dio/dio.dart';
import 'package:recipe/core/constants/api_constants.dart';
import 'package:recipe/core/network/interceptors/auth_interceptor.dart';
import 'package:recipe/core/network/interceptors/error_interceptor.dart';
import 'package:recipe/core/network/interceptors/logging_interceptor.dart';
import 'package:recipe/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:recipe/core/network/session_expired_notifier.dart';
import 'package:recipe/core/storage/secure_storage_service.dart';

/// Central API client. Interceptor order matters:
/// onRequest runs in add-order, onError/onResponse run in reverse add-order.
/// So TokenRefreshInterceptor (added last) gets first crack at a 401,
/// attempting refresh+retry before ErrorInterceptor maps it to a friendly
/// exception and LoggingInterceptor logs the final outcome.
class DioClient {
  late final Dio dio;

  DioClient({
    required SecureStorageService secureStorage,
    required SessionExpiredNotifier sessionExpiredNotifier,
  }) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.addAll([
      AuthInterceptor(secureStorage),
      AppLoggingInterceptor(),
      ErrorInterceptor(),
      TokenRefreshInterceptor(
        dio: dio,
        secureStorage: secureStorage,
        sessionExpiredNotifier: sessionExpiredNotifier,
      ),
    ]);
  }
}
