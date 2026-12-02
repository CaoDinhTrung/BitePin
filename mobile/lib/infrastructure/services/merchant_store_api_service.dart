import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'merchant_store_api_service.g.dart';

@RestApi(baseUrl: 'http://10.0.2.2:8080/api/v1')
abstract class MerchantStoreApiService {
  factory MerchantStoreApiService(Dio dio, {String baseUrl}) =
      _MerchantStoreApiService;

  @GET('/merchant/stores')
  Future<HttpResponse<dynamic>> listStores();

  @GET('/merchant/stores/{id}')
  Future<HttpResponse<dynamic>> getStore(@Path('id') String id);

  @POST('/merchant/stores')
  Future<HttpResponse<dynamic>> createStore(@Body() Map<String, dynamic> body);

  @PUT('/merchant/stores/{id}')
  Future<HttpResponse<dynamic>> updateStore(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/merchant/stores/{id}')
  Future<HttpResponse<dynamic>> deleteStore(@Path('id') String id);

  @PATCH('/merchant/stores/{id}/open')
  Future<HttpResponse<dynamic>> setOpen(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/merchant/stores/{id}/certificates')
  Future<HttpResponse<dynamic>> listStoreCertificates(@Path('id') String id);

  @POST('/media/r2/presign')
  Future<HttpResponse<dynamic>> presignR2(@Body() Map<String, dynamic> body);

  @POST('/media/stores/{id}/video/sign')
  Future<HttpResponse<dynamic>> signVideo(@Path('id') String id);
}
