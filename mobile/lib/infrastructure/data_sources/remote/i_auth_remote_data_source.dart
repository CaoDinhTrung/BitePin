import '../../../domain/entities/auth_session_entity.dart';
import '../../../domain/entities/user_entity.dart';

abstract interface class IAuthRemoteDataSource {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  });

  Future<bool> verifyEmail({required String email, required String code});

  Future<bool> resendOtp({required String email});

  Future<bool> logout({required String refreshToken});
}
