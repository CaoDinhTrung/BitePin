import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/customer_map_store.dart';
import '../../domain/i_repositories/customer_map_repository.dart';

@injectable
class GetNearbyCustomerStoresUseCase {
  GetNearbyCustomerStoresUseCase(this._repository);

  final ICustomerMapRepository _repository;

  FutureResult<List<CustomerMapStoreSummary>> call(CustomerMapFilter filter) =>
      _repository.nearby(filter);
}

@injectable
class GetCustomerStoreDetailUseCase {
  GetCustomerStoreDetailUseCase(this._repository);

  final ICustomerMapRepository _repository;

  FutureResult<CustomerMapStoreDetail> call(String storeId) =>
      _repository.detail(storeId);
}
