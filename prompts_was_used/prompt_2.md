# Prompt 2: Khởi tạo Core nền tảng cho Flutter Mobile/Tablet (/mobile)

Hãy khởi tạo toàn bộ tầng Core nền tảng theo kiến trúc DDD cho `/mobile`, tuân thủ nghiêm ngặt `.github/instructions/flutter-ddd.instructions.md` (KHÔNG dùng `setState`, KHÔNG tạo file `*_test.dart`):

1. Cập nhật `mobile/pubspec.yaml` với các dependencies cốt lõi: `flutter_bloc`, `get_it`, `injectable`, `dio`, `retrofit`, `fpdart`, `equatable`, `json_annotation`, `mapbox_maps_flutter`, `flutter_dotenv` và các dev_dependencies: `build_runner`, `injectable_generator`, `retrofit_generator`, `json_serializable`.
2. `mobile/lib/domain/core/`:
   - `typedefs.dart`: Khai báo `typedef FutureResult<T> = Future<Either<Failure, T>>;` và `typedef Result<T> = Either<Failure, T>;`.
   - `failures.dart`: Tạo `sealed class Failure` với các lớp con (`ServerFailure`, `NetworkFailure`, `CacheFailure`, `AuthFailure`, `ValidationFailure`, `UnexpectedFailure`).
   - `value_object.dart`: Lớp trừu tượng `ValueObject<T>` để tái sử dụng cho các trường cần validate.
3. `mobile/lib/infrastructure/core/`:
   - `exceptions.dart`: Tạo `AppException` (`ServerException`, `NetworkException`, `CacheException`, `UnauthorizedException`).
   - `base_response.dart`: Tạo `BaseResponse<T>` và `PaginatedResponse<T>` khớp 100% với cấu trúc `APIResponse` của Go Back-end.
   - `remote_handler_mixin.dart`: Tạo `mixin RemoteHandlerMixin` cung cấp các hàm tái sử dụng `handleRemote<T>`, `handleApi<T>` (tự động unwrap `BaseResponse`, bắt `DioException` và chuyển đổi sang `Left(Failure)`), và `handleLocal<T>`.
   - `dio_module.dart`: Cấu hình `@module` cho `Dio` (timeout, auth interceptor, error interceptor) đăng ký với `injectable`.
4. `mobile/lib/application/core/`:
   - `use_case.dart`: Tạo `abstract class UseCase<Type, Params>` trả về `FutureResult<Type>` và `class NoParams`.
5. `mobile/lib/presentation/core/`:
   - `app_theme.dart`: Tạo `BitePinColors` và `BitePinTheme` (Light & Dark mode theo Material 3 với Brand Red `#E22A28` / `#FF5449`, Charcoal `#181A20`, Verified Green `#16A34A`, Michelin Gold `#D97706`).
   - `failure_mapper.dart`: Extension chuyển `Failure` thành thông báo tiếng Việt thân thiện cho UI.
6. `mobile/lib/injection.dart`: Cấu hình `get_it` + `injectable` (`configureDependencies()`).

Sau khi tạo xong, chạy `flutter pub get` và `dart run build_runner build --delete-conflicting-outputs` trong `/mobile` để xác nhận không có lỗi.
