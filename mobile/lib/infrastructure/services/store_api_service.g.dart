// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_api_service.dart';

class _StoreApiService implements StoreApiService {
  _StoreApiService(this._dio, {this.baseUrl});

  final Dio _dio;
  String? baseUrl;

  @override
  Future<dynamic> search(Map<String, dynamic> query) async =>
      (await _dio.get<dynamic>(
        '/api/v1/stores/search',
        queryParameters: query,
        options: Options(extra: <String, dynamic>{'contentType': 'application/json'}),
      )).data;

  @override
  Future<dynamic> getStore(String id) async =>
      (await _dio.get<dynamic>('/api/v1/stores/$id')).data;

  @override
  Future<dynamic> getMerchantStores() async =>
      (await _dio.get<dynamic>('/api/v1/stores/mine')).data;

  @override
  Future<dynamic> createStore(Map<String, dynamic> body) async =>
      (await _dio.post<dynamic>('/api/v1/stores', data: body)).data;

  @override
  Future<dynamic> updateStatus(String id, Map<String, dynamic> body) async =>
      (await _dio.patch<dynamic>('/api/v1/stores/$id/status', data: body)).data;
}
