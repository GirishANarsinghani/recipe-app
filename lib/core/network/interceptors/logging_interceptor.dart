import 'package:dio/dio.dart';
import 'package:recipe/core/utils/app_logger.dart';

/// Logs every request, response and error going through Dio.
class AppLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.i('--> ${options.method} ${options.uri}'
        '${options.data != null ? '\nBody: ${options.data}' : ''}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.i('<-- ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.e(
      '<-x ${err.response?.statusCode ?? ''} ${err.requestOptions.uri}\n${err.message}',
      err,
    );
    handler.next(err);
  }
}
