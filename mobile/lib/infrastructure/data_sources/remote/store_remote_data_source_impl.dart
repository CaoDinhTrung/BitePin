import 'package:injectable/injectable.dart';

import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/store_coordinates.dart';
import '../../dtos/store_dto.dart';
import '../../services/store_api_service.dart';
import 'i_store_remote_data_source.dart';

@LazySingleton(as: IStoreRemoteDataSource)
class StoreRemoteDataSourceImpl implements IStoreRemoteDataSource {
  const StoreRemoteDataSourceImpl(this._api);

  final StoreApiService _api;

  @override
  Future<List<Store>> searchByMapBounds({
    required StoreCoordinates southWest,
    required StoreCoordinates northEast,
    StoreCategory? category,
  }) async {
    final query = <String, dynamic>{
      'min_lng': southWest.longitude,
      'min_lat': southWest.latitude,
      'max_lng': northEast.longitude,
      'max_lat': northEast.latitude,
      'limit': 100,
      if (category != null) 'category': category.apiValue,
    };
    final markers = _listData(await _api.search(query));
    return markers.map((item) => StoreDto.fromJson(item).toDomain()).toList();
  }

  @override
  Future<Store> getStore(String id) async =>
      StoreDto.fromJson(_mapData(await _api.getStore(id))).toDomain();

  @override
  Future<List<Store>> getMerchantStores() async => _listData(
    await _api.getMerchantStores(),
  ).map((item) => StoreDto.fromJson(item).toDomain()).toList();

  @override
  Future<Store> createStore({
    required String name,
    required StoreCategory category,
    required StoreCoordinates coordinates,
    required String address,
    required String thumbnailUrl,
  }) async => StoreDto.fromJson(
    _mapData(
      await _api.createStore(<String, dynamic>{
        'name': name,
        'category': category.apiValue,
        'address': address,
        'lat': coordinates.latitude,
        'lng': coordinates.longitude,
        'thumbnail_url': thumbnailUrl,
      }),
    ),
  ).toDomain();

  @override
  Future<Store> updateStoreStatus(String id, StoreAvailability status) async =>
      StoreDto.fromJson(
        _mapData(
          await _api.updateStatus(id, <String, dynamic>{
            'status': status.apiValue,
          }),
        ),
      ).toDomain();

  List<Map<String, dynamic>> _listData(Object? response) {
    final data = _envelope(response)['data'];
    if (data is! List) {
      throw const FormatException('Store list response is invalid.');
    }
    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Store list item is invalid.');
      }
      return item;
    }).toList();
  }

  Map<String, dynamic> _mapData(Object? response) {
    final data = _envelope(response)['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Store response data is invalid.');
    }
    return data;
  }

  Map<String, dynamic> _envelope(Object? response) {
    if (response is! Map<String, dynamic> || response['success'] != true) {
      throw const FormatException('Store API response is invalid.');
    }
    return response;
  }
}
