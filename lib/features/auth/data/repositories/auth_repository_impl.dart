import 'package:recipe/core/error/exceptions.dart';
import 'package:recipe/core/error/failures.dart';
import 'package:recipe/core/storage/secure_storage_service.dart';
import 'package:recipe/core/utils/app_logger.dart';
import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recipe/features/auth/data/models/user_model.dart';
import 'package:recipe/features/auth/domain/entities/user.dart';
import 'package:recipe/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({required this.remoteDataSource, required this.secureStorage});

  @override
  Future<Result<User>> login({required String username, required String password}) async {
    try {
      final (user, accessToken, refreshToken) = await remoteDataSource.login(
        username: username,
        password: password,
      );

      await secureStorage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
      await secureStorage.saveUser((user).toRawJson());

      return Result.success(user);
    } on InvalidCredentialsException catch (e) {
      return Result.failure(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Result.failure(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Result.failure(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('Unexpected login error', e);
      return const Result.failure(ServerFailure());
    }
  }

  @override
  Future<Result<User>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      await secureStorage.saveUser(user.toRawJson());
      return Result.success(user);
    } on UnauthorizedException catch (e) {
      return Result.failure(SessionExpiredFailure(e.message));
    } on NetworkException catch (e) {
      return Result.failure(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Result.failure(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('Unexpected getCurrentUser error', e);
      return const Result.failure(ServerFailure());
    }
  }

  @override
  Future<User?> getCachedUser() async {
    final raw = await secureStorage.getUser();
    if (raw == null) return null;
    try {
      return UserModel.fromRawJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> hasActiveSession() => secureStorage.hasSession();

  @override
  Future<void> logout() => secureStorage.clearSession();
}
