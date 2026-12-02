import 'package:injectable/injectable.dart';

import '../../services/customer_map_api_service.dart';

abstract interface class CustomerMapRemoteDataSource {
  Future<dynamic> nearby({
    required double latitude,
    required double longitude,
    required int radiusKm,
    String? category,
    bool? hasVsattp,
    bool? hasMichelin,
  });

  Future<dynamic> detail(String storeId);
}

@LazySingleton(as: CustomerMapRemoteDataSource)
class CustomerMapRemoteDataSourceImpl implements CustomerMapRemoteDataSource {
  CustomerMapRemoteDataSourceImpl(this._apiService);

  final CustomerMapApiService _apiService;

  @override
  Future<dynamic> nearby({
    required double latitude,
    required double longitude,
    required int radiusKm,
    String? category,
    bool? hasVsattp,
    bool? hasMichelin,
  }) async {
    final response = await _apiService.nearby(
      latitude,
      longitude,
      radiusKm,
      category,
      hasVsattp,
      hasMichelin,
    );
    return response.response.data;
  }

  @override
  Future<dynamic> detail(String storeId) async {
    final response = await _apiService.detail(storeId);
    return response.response.data;
  }
}
