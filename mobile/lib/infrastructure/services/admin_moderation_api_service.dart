import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'admin_moderation_api_service.g.dart';

@RestApi(baseUrl: 'http://10.0.2.2:8080/api/v1')
abstract class AdminModerationApiService {
  factory AdminModerationApiService(Dio dio, {String baseUrl}) =
      _AdminModerationApiService;

  @GET('/admin/certificates/pending')
  Future<HttpResponse<dynamic>> listPending(
    @Query('limit') int limit,
    @Query('offset') int offset,
  );

  @PATCH('/admin/certificates/{id}/approve')
  Future<HttpResponse<dynamic>> approve(@Path('id') String id);

  @PATCH('/admin/certificates/{id}/reject')
  Future<HttpResponse<dynamic>> reject(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
