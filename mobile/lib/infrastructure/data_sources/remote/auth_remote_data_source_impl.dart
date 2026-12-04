import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../../domain/entities/user_entity.dart';
import '../../../domain/value_objects/email_address.dart';
import '../../../domain/value_objects/full_name.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../dtos/user_dto.dart';
import '../../services/auth_api_service.dart';
import 'i_auth_remote_data_source.dart';

@LazySingleton(as: IAuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements IAuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._supabase, this._apiService);

  final SupabaseClient _supabase;
  final AuthApiService _apiService;

  @override
  Future<User?> restoreSession() async {
    if (_supabase.auth.currentSession == null) return null;
    return _readProfile(await _apiService.session());
  }

  @override
  Future<User> login({required String email, required String password}) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final supabaseUser = response.user;
      if (supabaseUser == null ||
          supabaseUser.emailConfirmedAt == null ||
          supabaseUser.emailConfirmedAt!.isEmpty) {
        throw const FormatException(
          'Please verify your email before signing in.',
        );
      }
      return _readProfile(await _apiService.session());
    } on AuthException catch (exception) {
      throw FormatException(exception.message);
    }
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: _emailRedirectTo,
        data: <String, dynamic>{
          'full_name': fullName,
          'requested_role': role.apiValue,
        },
      );
      final supabaseUser = response.user;
      if (supabaseUser == null) {
        throw const FormatException(
          'Supabase did not return a registered user.',
        );
      }
      if (supabaseUser.identities?.isEmpty ?? false) {
        throw const FormatException(
          'Supabase did not accept a new signup. Try signing in or requesting a new confirmation link.',
        );
      }
      if (response.session != null) {
        await _supabase.auth.signOut(scope: SignOutScope.local);
        throw const FormatException(
          'Supabase returned an active session during registration. Enable '
          'Confirm email in Supabase Auth so signup requires the email link.',
        );
      }
      return User(
        id: supabaseUser.id,
        email: EmailAddress(supabaseUser.email ?? email),
        fullName: FullName(fullName),
        role: role,
        isEmailVerified: supabaseUser.emailConfirmedAt?.isNotEmpty ?? false,
      );
    } on AuthException catch (exception) {
      throw FormatException(_authErrorMessage(exception));
    }
  }

  @override
  Future<bool> resendConfirmationLink({required String email}) async {
    try {
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _emailRedirectTo,
      );
      return true;
    } on AuthException catch (exception) {
      throw FormatException(_authErrorMessage(exception));
    }
  }

  @override
  Future<bool> logout() async {
    try {
      await _supabase.auth.signOut();
      return true;
    } on AuthException catch (exception) {
      throw FormatException(exception.message);
    }
  }

  User _readProfile(Object? response) {
    final Map<String, dynamic> data = _responseData(response);
    final Object? user = data['user'];
    if (user is! Map<String, dynamic>) {
      throw const FormatException(
        'Auth session response does not contain a user.',
      );
    }
    return UserDto.fromJson(user).toDomain();
  }

  Map<String, dynamic> _responseData(Object? response) {
    if (response is! Map<String, dynamic> || response['success'] != true) {
      final Object? message = response is Map<String, dynamic>
          ? response['message']
          : null;
      throw FormatException(
        message is String ? message : 'Authentication request failed.',
      );
    }
    final Object? data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Authentication response data is invalid.');
    }
    return data;
  }
}

String get _emailRedirectTo {
  if (kIsWeb) return Uri.base.origin;
  final String? redirectTo = dotenv.env['SUPABASE_AUTH_REDIRECT_URL']?.trim();
  if (redirectTo == null || redirectTo.isEmpty) {
    throw const FormatException('SUPABASE_AUTH_REDIRECT_URL is required.');
  }
  return redirectTo;
}

String _authErrorMessage(AuthException exception) {
  switch (exception.code) {
    case 'email_address_not_authorized':
      return 'Supabase blocked this email because the project uses its '
          'restricted default email sender. Configure a custom SMTP provider '
          'in Supabase Auth settings.';
    case 'over_email_send_rate_limit':
    case 'email_rate_limit_exceeded':
      return 'Supabase email sending is rate-limited. Wait before retrying or '
          'configure a custom SMTP provider.';
    default:
      return exception.message;
  }
}
