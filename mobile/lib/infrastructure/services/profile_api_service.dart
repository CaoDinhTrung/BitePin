import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'profile_api_service.g.dart';

@RestApi()
abstract class ProfileApiService {
  factory ProfileApiService(Dio dio, {String? baseUrl}) = _ProfileApiService;

  @GET('/api/v1/profile/me')
  Future<dynamic> getProfile();

  @PATCH('/api/v1/profile/me')
  Future<dynamic> updateProfile(@Body() Map<String, dynamic> body);

  @GET('/api/v1/profile/me/badges')
  Future<dynamic> getBadges();

  @POST('/api/v1/media/images')
  @MultiPart()
  Future<dynamic> uploadImage(
    @Part(name: 'purpose') String purpose,
    @Part(name: 'file') MultipartFile file,
  );
}
