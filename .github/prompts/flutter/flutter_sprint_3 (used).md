Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/copilot-instructions.md` và skill `bitepin-ddd-module` (KHÔNG dùng `setState`, KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Mapbox & Store Management).

Mục tiêu Sprint 3 — Triển khai Bản đồ tìm kiếm (Customer) và Quản lý cửa hàng (Merchant):

1. `Domain`:
   - `entities/store_entity.dart`: class `Store` (không có hậu tố `Entity` trong tên class) chứa `id`, `name`, `category` (`FOOD`, `DRINK`, `SPA`, `BARBER`, `NAIL`), `status` (`OPEN`, `TEMP_CLOSED`, `HOLIDAY`), `latitude`, `longitude`, `address`, `thumbnailUrl`.
   - `value_objects/`: `StoreName`, `StoreCoordinates`, `StoreQuota` (ràng buộc tối đa 3 cửa hàng).
   - `abs_repositories/i_store_repository.dart`: interface `IStoreRepository` với các phương thức trả về `Either<Failure, ...>` cho tìm kiếm theo vùng bản đồ Mapbox, lấy chi tiết cửa hàng, lấy danh sách cửa hàng của Merchant, tạo cửa hàng và đổi trạng thái cửa hàng.
2. `Infrastructure`:
   - `StoreDto`, `StoreApiService` (Retrofit), `IStoreRemoteDataSource` / `StoreRemoteDataSourceImpl`, `StoreRepositoryImpl` và đăng ký vào `GetIt`.
3. `Application`:
   - `MapDiscoveryBloc`: xử lý sự kiện di chuyển vùng bản đồ Mapbox (debounce) và lọc 5 danh mục (`Quán ăn`, `Đồ uống`, `Spa`, `Barber`, `Nail`).
   - `MerchantStoreCubit`: quản lý danh sách cửa hàng của Merchant (tối đa 3) và cập nhật trạng thái (`Quán đang mở` / `Đóng cửa đột xuất` / `Nghỉ lễ`).
4. `Presentation`:
   - `pages/map/`: Màn hình bản đồ **Mapbox** hiển thị custom markers phân biệt rõ 5 danh mục và trạng thái mở/đóng cửa, thanh lọc danh mục dùng `ValueNotifier`, bottom sheet xem nhanh thông tin quán.
   - `pages/merchant_stores/`: Màn hình danh sách cửa hàng của Merchant (hiển thị bộ đếm `X/3 cửa hàng`, khóa nút thêm mới khi đạt 3 quán) và công tắc `AnimatedPillSwitch` / bộ chọn chuyển trạng thái mở/đóng/nghỉ lễ tức thì.

Trình bày kế hoạch file của Sprint 3 để tôi duyệt trước khi triển khai.
