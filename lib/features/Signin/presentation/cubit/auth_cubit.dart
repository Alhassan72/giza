import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final AuthRepository authRepository;

  AuthCubit({
    required this.loginUseCase,
    required this.authRepository,
    UserEntity? initialUser,
  }) : super(
         initialUser != null
             ? AuthAuthenticated(initialUser)
             : const AuthInitial(),
       );

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await loginUseCase(username: username, password: password);
      emit(AuthAuthenticated(user));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('حدث خطأ غير متوقع أثناء تسجيل الدخول'));
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    emit(const AuthInitial());
  }
}
