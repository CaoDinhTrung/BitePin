import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'discovery_api_service.g.dart';

@RestApi()
abstract class DiscoveryApiService {
  factory DiscoveryApiService(Dio dio, {String? baseUrl}) =
      _DiscoveryApiService;

  @GET('/api/v1/discovery/posts')
  Future<dynamic> listPosts(@Queries() Map<String, dynamic> query);

  @POST('/api/v1/discovery/posts')
  Future<dynamic> createPost(@Body() Map<String, dynamic> body);

  @POST('/api/v1/media/images')
  @MultiPart()
  Future<dynamic> uploadImage(
    @Part(name: 'purpose') String purpose,
    @Part(name: 'file') MultipartFile file,
  );

  @POST('/api/v1/media/videos/signature')
  Future<dynamic> signVideo();
}
