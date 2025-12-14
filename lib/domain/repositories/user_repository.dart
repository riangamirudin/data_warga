import '../entities/user_entity.dart';
import '../../core/utils/either.dart';
import 'base_repository.dart';

abstract class UserRepository extends BaseRepository {
  Future<Result<UserEntity>> login(String email, String password);
  Future<Result<UserEntity>> getCurrentUser();
  Future<Result<void>> logout();
}

