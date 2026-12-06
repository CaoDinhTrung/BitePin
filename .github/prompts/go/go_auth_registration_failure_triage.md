Đọc và tuân thủ `AGENTS.md`, `.github/instructions/go/copilot-instructions.md`, `.github/instructions/flutter/copilot-instructions.md`, `.github/skills/go/bitepin-go-clean-module/SKILL.md` và `.github/skills/flutter/bitepin-ddd-module/SKILL.md`. Chỉ khảo sát luồng đăng ký Auth Flutter → Go → Supabase/PostgreSQL.

## Mục tiêu

Truy nguyên thông báo: `Dịch vụ xác thực gặp sự cố. Vui lòng thử lại sau`.

## Phạm vi khảo sát

- Lần theo payload `requested_role` từ form Flutter qua Bloc, repository, remote data source, Retrofit tới `POST /api/v1/auth/register`.
- Theo Go handler, validation, usecase, Supabase signup, tạo hồ sơ pending PostgreSQL, envelope/error code và mapping lỗi tại `AuthRepositoryImpl`/Register UI.
- Đối chiếu status HTTP, `code` ở root hoặc `error.code`, loại `DioException`, và lớp tạo thông báo.
- Xác minh tên cấu hình cần thiết và vị trí tham chiếu. Chỉ xem tên biến; tuyệt đối không đọc hoặc in giá trị `.env`, token, password, email hay dữ liệu người dùng.
- Tách rõ bằng chứng từ mã nguồn và điều cần xác nhận từ lần chạy thật. Nếu thiếu telemetry, yêu cầu duy nhất các metadata đã khử nhạy cảm: HTTP status, error code, loại lỗi mạng và route; không yêu cầu raw body hoặc log chứa dữ liệu cá nhân.

## Các nhánh cần đối chiếu, không được mặc định nhánh nào đã xảy ra

- `SUPABASE_AUTH_REDIRECT_URL` rỗng khiến `SignUp` trả lỗi cấu hình; Go ánh xạ thành `503 AUTH_CONFIGURATION_ERROR`. Redirect bị Supabase từ chối cũng có thể vào mã lỗi này.
- Lỗi kết nối/5xx từ Supabase được ánh xạ thành `502 AUTH_PROVIDER_UNAVAILABLE`.
- Lỗi tạo hồ sơ pending ở PostgreSQL đi vào nhánh mặc định `503 PROFILE_SYNC_FAILED`. Kiểm tra thông báo Flutter hiện tại có mô tả sai rằng tài khoản đã xác minh hay không.
- Status/code không nhận diện được, route sai hoặc response proxy không theo envelope có thể rơi vào thông báo fallback của Flutter.
- Lỗi mạng/timeout và rate limit có mapping riêng; đối chiếu để loại trừ bằng status/code thay vì suy đoán.

## Ranh giới

- Chỉ đọc mã nguồn liên quan trực tiếp. Không đọc/ghi dữ liệu thật, không gọi API, không chạy migration, không cài dependency.
- Không sửa code, contract, schema, cấu hình, `.env` hoặc deployment trong prompt chẩn đoán này.
- Không tạo, sửa hoặc chạy test; không dùng `setState`.

## Kết quả

1. Sơ đồ call chain và vị trí tạo thông báo.
2. Bảng `status/code → nguồn phát sinh → Flutter mapping`.
3. Nguyên nhân được xác nhận từ code, giả thuyết cần runtime evidence, và metadata an toàn cần lấy.
4. Prompt xử lý tiếp theo cần dùng: Go fix, Flutter mapping fix, hay cập nhật cấu hình ngoài repo cần duyệt riêng.
