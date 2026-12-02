import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/customer_map_store.dart';
import '../../domain/i_repositories/customer_map_repository.dart';
import '../core/remote_handler.dart';
import '../data_sources/remote/customer_map_remote_data_source.dart';
import '../dtos/customer_map_dto.dart';

@LazySingleton(as: ICustomerMapRepository)
class CustomerMapRepositoryImpl
    with RemoteHandlerMixin
    implements ICustomerMapRepository {
  CustomerMapRepositoryImpl(this._remoteDataSource);

  final CustomerMapRemoteDataSource _remoteDataSource;

  @override
  FutureResult<List<CustomerMapStoreSummary>> nearby(
    CustomerMapFilter filter,
  ) => handleApi(
    call: () => _remoteDataSource.nearby(
      latitude: filter.latitude,
      longitude: filter.longitude,
      radiusKm: filter.radiusKm,
      category: filter.category,
      hasVsattp: filter.hasVsattp,
      hasMichelin: filter.hasMichelin,
    ),
    dataParser: (rawData) {
      final items = rawData as List;
      return items
          .map(
            (item) => CustomerMapNearbyStoreDto.fromJson(
              Map<String, dynamic>.from(item as Map),
            ).toDomain(),
          )
          .toList();
    },
  );

  @override
  FutureResult<CustomerMapStoreDetail> detail(String storeId) => handleApi(
    call: () => _remoteDataSource.detail(storeId),
    dataParser: (rawData) => CustomerMapStoreDetailDto.fromJson(
      Map<String, dynamic>.from(rawData as Map),
    ).toDomain(),
  );
}
