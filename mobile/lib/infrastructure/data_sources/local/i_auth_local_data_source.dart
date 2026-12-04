import '../../../domain/entities/auth_tokens_entity.dart';
import '../../../domain/value_objects/user_role.dart';

abstract interface class IAuthLocalDataSource {
  Future<void> saveSession({
    required AuthTokens tokens,
    required UserRole role,
  });

  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<void> clearSession();
}
