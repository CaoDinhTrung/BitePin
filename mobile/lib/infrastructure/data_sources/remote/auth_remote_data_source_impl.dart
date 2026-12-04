import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth_session_entity.dart';
import '../../../domain/entities/user_entity.dart';
import '../../dtos/auth_token_dto.dart';
import '../../dtos/user_dto.dart';
import '../../services/auth_api_service.dart';
import 'i_auth_remote_data_source.dart';

@LazySingleton(as: IAuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements IAuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiService);

  final AuthApiService _apiService;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final Object? response = await _apiService.login(
      <String, dynamic>{'email': email, 'password': password},
    );
    final Map<String, dynamic> data = _responseData(response);
    final Object? user = data['user'];
    if (user is! Map<String, dynamic>) {
      throw const FormatException('Login response does not contain a user.');
    }
    return AuthSession(
      user: UserDto.fromJson(user).toDomain(),
      tokens: AuthTokenDto.fromJson(data).toDomain(),
    );
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final Object? response = await _apiService.register(
      <String, dynamic>{
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': role,
      },
    );
    final Object? user = _responseData(response)['user'];
    if (user is! Map<String, dynamic>) {
      throw const FormatException(
        'Registration response does not contain a user.',
      );
    }
    return UserDto.fromJson(user).toDomain();
  }

  @override
  Future<bool> verifyEmail({required String email, required String code}) async {
    final Object? response = await _apiService.verifyEmail(
      <String, dynamic>{'email': email, 'code': code},
    );
    final Object? verified = _responseData(response)['is_email_verified'];
    if (verified is! bool) {
      throw const FormatException(
        'Email verification response is incomplete.',
      );
    }
    return verified;
  }

  @override
  Future<bool> resendOtp({required String email}) async {
    final Object? response = await _apiService.resendOtp(
      <String, dynamic>{'email': email},
    );
    _responseData(response);
    return true;
  }

  @override
  Future<bool> logout({required String refreshToken}) async {
    final Object? response = await _apiService.logout(
      <String, dynamic>{'refresh_token': refreshToken},
    );
    _responseData(response);
    return true;
  }

  Map<String, dynamic> _responseData(Object? response) {
    if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Authentication response is not a JSON map.',
      );
    }
    if (response['success'] != true) {
      final Object? message = response['message'];
      throw FormatException(
        message is String ? message : 'Authentication request failed.',
      );
    }
    final Object? data = response['data'];
    if (data == null) {
      return <String, dynamic>{};
    }
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Authentication response data is invalid.');
    }
    return data;
  }
}
