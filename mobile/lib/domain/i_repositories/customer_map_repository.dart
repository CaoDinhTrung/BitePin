import '../core/failures.dart';
import '../entities/customer_map_store.dart';

abstract interface class ICustomerMapRepository {
  FutureResult<List<CustomerMapStoreSummary>> nearby(CustomerMapFilter filter);
  FutureResult<CustomerMapStoreDetail> detail(String storeId);
}
