import 'package:injectable/injectable.dart';

import '../../../domain/entities/registration_result_entity.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/value_objects/email_address.dart';
import '../../data_sources/local/i_auth_local_data_source.dart';
import '../../dtos/auth_session_dto.dart';
import '../../dtos/user_dto.dart';
import '../../services/auth_api_service.dart';
import 'i_auth_remote_data_source.dart';

@LazySingleton(as: IAuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements IAuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiService, this._localDataSource);

  final AuthApiService _apiService;
  final IAuthLocalDataSource _localDataSource;

  @override
  Future<User?> restoreSession() async {
    final AuthSessionDto? session = await _localDataSource.readSession();
    if (session == null) return null;
    return _readUser(await _apiService.session());
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final Map<String, dynamic> data = _responseData(
      await _apiService.login(<String, dynamic>{
        'email': email,
        'password': password,
      }),
    );
    final User user = _userFromData(data);
    await _localDataSource.saveSession(_sessionFromData(data));
    return user;
  }

  @override
  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String fullName,
    required String requestedRole,
  }) async {
    final Map<String, dynamic> data = _responseData(
      await _apiService.register(<String, dynamic>{
        'email': email,
        'password': password,
        'full_name': fullName,
        'requested_role': requestedRole,
      }),
    );
    if (data['status'] != 'pending_email_verification') {
      throw const FormatException('Registration response is invalid.');
    }
    return RegistrationResult(email: EmailAddress(email));
  }

  @override
  Future<User> verifyEmail({required String tokenHash}) async {
    final Map<String, dynamic> data = _responseData(
      await _apiService.verifyEmail(<String, dynamic>{
        'token_hash': tokenHash,
        'type': 'signup',
      }),
    );
    final User user = _userFromData(data);
    await _localDataSource.saveSession(_sessionFromData(data));
    return user;
  }

  @override
  Future<bool> resendConfirmationLink({required String email}) async {
    final Map<String, dynamic> data = _responseData(
      await _apiService.resendConfirmation(<String, dynamic>{'email': email}),
    );
    return data['status'] == 'pending_email_verification';
  }

  @override
  Future<bool> logout() async {
    try {
      await _apiService.logout();
    } catch (_) {
      // Local sign-out must complete even when provider revocation is offline.
    } finally {
      await _localDataSource.clearSession();
    }
    return true;
  }

  User _readUser(Object? response) => _userFromData(_responseData(response));

  User _userFromData(Map<String, dynamic> data) {
    final Object? user = data['user'];
    if (user is! Map<String, dynamic>) {
      throw const FormatException('Auth response does not contain a user.');
    }
    return UserDto.fromJson(user).toDomain();
  }

  AuthSessionDto _sessionFromData(Map<String, dynamic> data) {
    final Object? session = data['session'];
    if (session is! Map<String, dynamic>) {
      throw const FormatException('Auth response does not contain a session.');
    }
    return AuthSessionDto.fromJson(session);
  }

  Map<String, dynamic> _responseData(Object? response) {
    if (response is! Map<String, dynamic> || response['success'] != true) {
      throw const FormatException('Auth response is invalid.');
    }
    final Object? data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Auth response data is invalid.');
    }
    return data;
  }
}
