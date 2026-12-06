import '../../../domain/entities/user_entity.dart';
import '../../../domain/entities/registration_result_entity.dart';

abstract interface class IAuthRemoteDataSource {
  Future<User?> restoreSession();

  Future<User> login({required String email, required String password});

  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String fullName,
    required String requestedRole,
  });

  Future<User> verifyEmail({required String tokenHash});

  Future<bool> resendConfirmationLink({required String email});

  Future<bool> logout();
}
