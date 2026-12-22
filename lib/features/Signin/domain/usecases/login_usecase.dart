import '../../../../shared/entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  const LoginUseCase(this.repository);

  Future<UserEntity> call({
    required String username,
    required String password,
  }) {
    return repository.login(
      username: username.trim(),
      password: password.trim(),
    );
  }
}
