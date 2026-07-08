import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/auth/domain/entities/user.dart';
import 'package:recipe/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  Future<Result<User>> call() => repository.getCurrentUser();
}
