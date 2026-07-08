import 'package:dio/dio.dart';
import 'package:recipe/core/constants/api_constants.dart';
import 'package:recipe/core/error/exceptions.dart';
import 'package:recipe/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  /// Returns the logged-in [UserModel] and stores tokens as a side effect
  /// via the caller (repository), which reads them off the raw response.
  Future<(UserModel user, String accessToken, String refreshToken)> login({
    required String username,
    required String password,
  });

  Future<UserModel> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<(UserModel, String, String)> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await dio.post(ApiConstants.login, data: {
        'username': username,
        'password': password,
        'expiresInMins': 30,
      });

      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data);
      final accessToken = data['accessToken'] as String;
      final refreshToken = data['refreshToken'] as String;

      return (user, accessToken, refreshToken);
    } on DioException catch (e) {
      throw e.error is Exception ? e.error as Exception : ServerException(message: e.message ?? 'Login failed');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await dio.get(ApiConstants.me);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.error is Exception ? e.error as Exception : ServerException(message: e.message ?? 'Failed to fetch user');
    }
  }
}
