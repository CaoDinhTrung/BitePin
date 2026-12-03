Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/copilot-instructions.md` và skill `bitepin-ddd-module` (KHÔNG dùng `setState`, KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Auth).

Mục tiêu Sprint 2 — Triển khai trọn vẹn Module Auth theo DDD 4 tầng:

1. `Domain`:
   - `value_objects/`: `EmailAddress`, `Password`, `FullName`, `OtpCode`, `UserRole` (`customer` / `merchant`).
   - `entities/user_entity.dart`: class `User` (không có hậu tố `Entity` trong tên class).
   - `abs_repositories/i_auth_repository.dart`: interface `IAuthRepository` trả về `Future<Either<Failure, ...>>` cho `login`, `register`, `verifyEmail`, `resendOtp`, `logout`.
2. `Infrastructure`:
   - `dtos/user_dto.dart` + `auth_token_dto.dart` có hàm `toDomain()`.
   - `services/auth_api_service.dart` dùng `Retrofit`.
   - `data_sources/remote/i_auth_remote_data_source.dart` + `auth_remote_data_source_impl.dart`.
   - `data_sources/local/i_auth_local_data_source.dart` + `auth_local_data_source_impl.dart` (lưu `access_token`, `refresh_token`, `expired_at`, `user_role` qua `FlutterSecureStorage`).
   - `repositories_impl/auth_repository_impl.dart`.
3. `Application`:
   - `AuthBloc` (hoặc `AuthCubit` + `VerifyEmailCubit` đếm ngược gửi lại OTP) quản lý luồng đăng nhập, đăng ký chọn vai trò Khách hàng / Thương nhân và xác thực email realtime.
4. `Presentation/pages/auth/`:
   - `LoginPage`, `RegisterPage` (có bộ chọn vai trò Customer / Merchant bằng `ValueNotifier`), và `VerifyEmailPage` (xác thực mã OTP email realtime, dùng `ValueNotifier` cho timer/focus, không dùng `setState`).

Trình bày danh sách file sẽ tạo trong 4 tầng của Module Auth và chờ tôi duyệt trước khi viết code.
