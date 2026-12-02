import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/i_repositories/auth_repository.dart';
import '../core/remote_handler.dart';
import '../data_sources/local/secure_token_storage.dart';
import '../dtos/auth_dtos.dart';
import '../services/auth_api_service.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl with RemoteHandlerMixin implements IAuthRepository {
  AuthRepositoryImpl(this._api, this._storage);
  final AuthApiService _api;
  final SecureTokenStorage _storage;

  AuthSession _session(dynamic data) {
    final map = data is Map ? data : <String, dynamic>{};
    final dto = TokensDto.fromJson(Map<String, dynamic>.from(map));
    return dto.toDomain();
  }

  Future<AuthSession> _save(dynamic response) async {
    final envelope = response as Map<String, dynamic>;
    final session = _session(envelope['data']);
    await _storage.saveSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      role: session.role,
    );
    return session;
  }

  @override
  FutureResult<AuthSession> socialLogin({
    required String provider,
    required String accessToken,
    required String role,
  }) => handleRemote(() async {
    final response = await _api.socialLogin({
      'provider': provider,
      'access_token': accessToken,
      'role': role,
    });
    return _save(Map<String, dynamic>.from(response.response.data as Map));
  });
  @override
  FutureResult<void> requestPhoneOtp(String phone) => handleRemote(() async {
    await _api.requestPhoneOtp({'phone': phone});
  });
  @override
  FutureResult<AuthSession> verifyPhoneOtp({
    required String phone,
    required String code,
    required String role,
  }) => handleRemote(() async {
    final response = await _api.verifyPhoneOtp({
      'phone': phone,
      'code': code,
      'role': role,
    });
    return _save(Map<String, dynamic>.from(response.response.data as Map));
  });
  @override
  FutureResult<AuthSession> refresh(String refreshToken) =>
      handleRemote(() async {
        final response = await _api.refresh({'refresh_token': refreshToken});
        return _save(Map<String, dynamic>.from(response.response.data as Map));
      });
  @override
  FutureResult<void> logout() => handleRemote(() async {
    final token = await _storage.getRefreshToken();
    if (token != null) await _api.logout({'refresh_token': token});
    await _storage.clear();
  });
}
