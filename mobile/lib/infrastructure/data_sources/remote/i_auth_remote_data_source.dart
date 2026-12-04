import '../../../domain/entities/user_entity.dart';
import '../../../domain/value_objects/user_role.dart';

abstract interface class IAuthRemoteDataSource {
  Future<User?> restoreSession();

  Future<User> login({required String email, required String password});

  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  });

  Future<bool> resendConfirmationLink({required String email});

  Future<bool> logout();
}
