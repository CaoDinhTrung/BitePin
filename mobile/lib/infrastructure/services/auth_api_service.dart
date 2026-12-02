import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api_service.g.dart';

@RestApi(baseUrl: 'http://10.0.2.2:8080/api/v1')
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST('/auth/social')
  Future<HttpResponse<dynamic>> socialLogin(@Body() Map<String, dynamic> body);
  @POST('/auth/phone/otp')
  Future<HttpResponse<dynamic>> requestPhoneOtp(
    @Body() Map<String, dynamic> body,
  );
  @POST('/auth/phone/verify')
  Future<HttpResponse<dynamic>> verifyPhoneOtp(
    @Body() Map<String, dynamic> body,
  );
  @POST('/auth/refresh')
  Future<HttpResponse<dynamic>> refresh(@Body() Map<String, dynamic> body);
  @POST('/auth/logout')
  Future<HttpResponse<dynamic>> logout(@Body() Map<String, dynamic> body);
  @POST('/merchant/kyc')
  Future<HttpResponse<dynamic>> submitKyc(@Body() Map<String, dynamic> body);
}
