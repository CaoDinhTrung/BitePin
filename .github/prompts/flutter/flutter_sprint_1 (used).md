Đọc kỹ và tuân thủ tuyệt đối toàn bộ quy tắc trong `AGENTS.md`, `.github/copilot-instructions.md` và skill `bitepin-ddd-module`:

- TUYỆT ĐỐI KHÔNG sử dụng `setState` dưới bất kỳ hình thức nào.
- KHÔNG tạo bất kỳ file test nào (`*_test.dart`).
- Tối ưu tokens, không viết code thừa.

Mục tiêu Sprint 1 (Chỉ tập trung vào Core Architecture & Design System, chưa viết code các trang nghiệp vụ):

1. Cấu hình `.env` và `.env.example` (`API_BASE_URL`, `MAPBOX_PUBLIC_TOKEN`).
2. Khởi tạo cấu trúc DDD chuẩn 4 tầng:
   - `lib/application/{core,blocs,cubits}`
   - `lib/domain/{core,entities,value_objects,abs_repositories}` (trong `domain/core/` thiết lập `Failure` classes, custom `Exceptions` và chuẩn `Either`).
   - `lib/infrastructure/{core,repositories_impl,data_sources/remote,data_sources/local,services,dtos}`: thiết lập `infrastructure/core/di/` với `GetIt` + `Injectable`, đăng ký `Dio`, `FlutterSecureStorage`, `PrettyDioLogger`, và `RefreshTokenInterceptor` tự động làm mới token khi gặp 401.
   - `lib/presentation/{core,pages}`:
     - Xây dựng đầy đủ `presentation/core/` gồm: `colors`, `theme` (hỗ trợ cả Light Mode và Dark Mode), `snackbar` (success / failure / warning), `textsizes`, `textstyles`, `radius`, và `widgets` tái sử dụng (`AppTextFormField`, `AnimatedPillSwitch`, `AppButton`).

LƯU Ý: Đây là bước dựng khung kiến trúc gốc cho toàn dự án — hãy trình bày cây thư mục dự kiến và danh sách packages trong `pubspec.yaml` để TÔI DUYỆT trước khi tạo file.
