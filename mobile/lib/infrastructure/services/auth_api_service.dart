import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api_service.g.dart';

@RestApi()
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String? baseUrl}) = _AuthApiService;

  @POST('/api/v1/auth/register')
  Future<dynamic> register(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/login')
  Future<dynamic> login(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/email/verify')
  Future<dynamic> verifyEmail(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/email/resend')
  Future<dynamic> resendConfirmation(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/session')
  Future<dynamic> session();

  @POST('/api/v1/auth/session/refresh')
  Future<dynamic> refresh(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/logout')
  Future<dynamic> logout();
}
