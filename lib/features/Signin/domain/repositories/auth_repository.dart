import '../../../../shared/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String username,
    required String password,
  });

  Future<UserEntity?> getSavedSession();
  Future<void> logout();
}
