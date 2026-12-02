import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'customer_map_api_service.g.dart';

@RestApi(baseUrl: 'http://10.0.2.2:8080/api/v1')
abstract class CustomerMapApiService {
  factory CustomerMapApiService(Dio dio, {String baseUrl}) =
      _CustomerMapApiService;

  @GET('/stores/nearby')
  Future<HttpResponse<dynamic>> nearby(
    @Query('lat') double latitude,
    @Query('lng') double longitude,
    @Query('radius_km') int radiusKm,
    @Query('category') String? category,
    @Query('has_vsattp') bool? hasVsattp,
    @Query('has_michelin') bool? hasMichelin,
  );

  @GET('/stores/{id}')
  Future<HttpResponse<dynamic>> detail(@Path('id') String id);
}
