import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/store_coordinates.dart';

abstract interface class IStoreRemoteDataSource {
  Future<List<Store>> searchByMapBounds({
    required StoreCoordinates southWest,
    required StoreCoordinates northEast,
    StoreCategory? category,
  });
  Future<Store> getStore(String id);
  Future<List<Store>> getMerchantStores();
  Future<Store> createStore({
    required String name,
    required StoreCategory category,
    required StoreCoordinates coordinates,
    required String address,
    required String thumbnailUrl,
  });
  Future<Store> updateStoreStatus(String id, StoreAvailability status);
}
