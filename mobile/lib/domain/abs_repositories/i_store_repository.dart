import '../core/either.dart';
import '../core/failures/failure.dart';
import '../entities/store_entity.dart';
import '../value_objects/store_coordinates.dart';
import '../value_objects/store_name.dart';

abstract interface class IStoreRepository {
  Future<Either<Failure, List<Store>>> searchByMapBounds({
    required StoreCoordinates southWest,
    required StoreCoordinates northEast,
    StoreCategory? category,
  });

  Future<Either<Failure, Store>> getStore(String id);
  Future<Either<Failure, List<Store>>> getMerchantStores();
  Future<Either<Failure, Store>> createStore({
    required StoreName name,
    required StoreCategory category,
    required StoreCoordinates coordinates,
    required String address,
    required String thumbnailUrl,
  });
  Future<Either<Failure, Store>> updateStoreStatus({
    required String id,
    required StoreAvailability status,
  });
}
