import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/utils/either.dart';

class LoginUseCase {
  final UserRepository repository;

  LoginUseCase(this.repository);

  Future<Result<UserEntity>> call(String email, String password) async {
    return await repository.login(email, password);
  }
}

