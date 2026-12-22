import '../../../../core/errors/failures.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;

  const AuthRepositoryImpl(this.localDataSource);

  @override
  Future<UserEntity> login({
    required String username,
    required String password,
  }) async {
    if (username.isEmpty || password.isEmpty) {
      throw const ValidationFailure('يرجى إدخال اسم المستخدم وكلمة المرور');
    }

    final user = await localDataSource.authenticate(
      username: username,
      password: password,
    );
    if (user == null) {
      throw const AuthFailure('اسم المستخدم أو كلمة المرور غير صحيحة');
    }
    return user;
  }

  @override
  Future<UserEntity?> getSavedSession() {
    return localDataSource.getSavedSessionUser();
  }

  @override
  Future<void> logout() {
    return localDataSource.clearSession();
  }
}
