import '../../dtos/auth_session_dto.dart';

abstract interface class IAuthLocalDataSource {
  Future<AuthSessionDto?> readSession();

  Future<void> saveSession(AuthSessionDto session);

  Future<void> clearSession();
}
