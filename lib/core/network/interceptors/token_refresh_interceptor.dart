import 'dart:async';

import 'package:dio/dio.dart';
import 'package:recipe/core/constants/api_constants.dart';
import 'package:recipe/core/network/session_expired_notifier.dart';
import 'package:recipe/core/storage/secure_storage_service.dart';
import 'package:recipe/core/utils/app_logger.dart';

/// On a 401 response, uses the refresh token to obtain a new access token
/// and retries the original request exactly once. If the refresh call
/// itself fails, the session is cleared and [SessionExpiredNotifier] fires
/// so the app can force-logout.
class TokenRefreshInterceptor extends Interceptor {
  final Dio _dio;
  final Dio _refreshDio;
  final SecureStorageService secureStorage;
  final SessionExpiredNotifier sessionExpiredNotifier;

  Completer<bool>? _refreshCompleter;

  TokenRefreshInterceptor({
    required Dio dio,
    required this.secureStorage,
    required this.sessionExpiredNotifier,
  })  : _dio = dio,
        _refreshDio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
        ));

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['retried'] == true;
    final isRefreshCall = err.requestOptions.path.contains(ApiConstants.refresh);

    if (!isUnauthorized || alreadyRetried || isRefreshCall) {
      handler.next(err);
      return;
    }

    final refreshed = await _refreshToken();

    if (!refreshed) {
      await secureStorage.clearSession();
      sessionExpiredNotifier.notify();
      handler.next(err);
      return;
    }

    try {
      final newToken = await secureStorage.getAccessToken();
      final retryOptions = err.requestOptions;
      retryOptions.extra['retried'] = true;
      retryOptions.headers['Authorization'] = 'Bearer $newToken';

      final response = await _dio.fetch(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Ensures concurrent 401s trigger only one refresh call.
  Future<bool> _refreshToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(false);
        return completer.future;
      }

      final response = await _refreshDio.post(ApiConstants.refresh, data: {
        'refreshToken': refreshToken,
        'expiresInMins': 30,
      });

      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String;

      await secureStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      AppLogger.i('Token refreshed successfully');
      completer.complete(true);
    } catch (e) {
      AppLogger.e('Token refresh failed', e);
      completer.complete(false);
    } finally {
      _refreshCompleter = null;
    }

    return completer.future;
  }
}
