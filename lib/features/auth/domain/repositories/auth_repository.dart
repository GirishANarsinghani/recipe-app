import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login({required String username, required String password});

  Future<Result<User>> getCurrentUser();

  /// Returns the last known user from local storage, if any, without
  /// hitting the network. Used for instant auto-login on app restart.
  Future<User?> getCachedUser();

  Future<bool> hasActiveSession();

  Future<void> logout();
}
