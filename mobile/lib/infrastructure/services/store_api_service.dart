import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'store_api_service.g.dart';

@RestApi()
abstract class StoreApiService {
  factory StoreApiService(Dio dio, {String? baseUrl}) = _StoreApiService;

  @GET('/api/v1/stores/search')
  Future<dynamic> search(@Queries() Map<String, dynamic> query);

  @GET('/api/v1/stores/{id}')
  Future<dynamic> getStore(@Path('id') String id);

  @GET('/api/v1/stores/mine')
  Future<dynamic> getMerchantStores();

  @POST('/api/v1/stores')
  Future<dynamic> createStore(@Body() Map<String, dynamic> body);

  @PATCH('/api/v1/stores/{id}/status')
  Future<dynamic> updateStatus(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
