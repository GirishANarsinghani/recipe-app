import 'package:dio/dio.dart';
import 'package:recipe/core/storage/secure_storage_service.dart';

/// Attaches the access token to every outgoing request, except the
/// login/refresh calls which must not carry a (possibly stale) token.
class AuthInterceptor extends Interceptor {
  final SecureStorageService secureStorage;

  static const _noAuthPaths = ['/auth/login', '/auth/refresh'];

  AuthInterceptor(this.secureStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final isAuthFree = _noAuthPaths.any((path) => options.path.contains(path));
    if (!isAuthFree) {
      final token = await secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}
