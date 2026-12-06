Đọc kỹ và tuân thủ `AGENTS.md`, `.github/instructions/go/copilot-instructions.md` và `.github/skills/go/bitepin-go-clean-module/SKILL.md`. Chỉ sửa Module Auth Go và tích hợp Supabase/PostgreSQL trực tiếp liên quan tới lỗi đăng ký.

## Điều kiện bắt đầu

- Đọc kết quả từ `.github/prompts/go/go_auth_registration_failure_triage.md` và đối chiếu lại với mã nguồn hiện tại.
- Chỉ xử lý nhánh có status/error code hoặc bằng chứng cấu hình runtime đã xác nhận. Không suy ra rằng `SUPABASE_AUTH_REDIRECT_URL` thiếu chỉ từ thông báo chung.
- Trước khi sửa, nêu nguyên nhân, file, endpoint/error code, cấu hình/schema/interface bị ảnh hưởng. Nếu cần thay đổi deployment, API contract, interface dùng chung, schema/migration, dependency hoặc `.env`, trình bày kế hoạch riêng và dừng chờ `OK`/`Duyệt`.

## Yêu cầu xử lý

- Giữ `POST /api/v1/auth/register`, envelope và contract `requested_role` hiện hành; client cũ thiếu role vẫn theo mặc định tương thích đã duyệt.
- Giữ Supabase là nơi xác thực danh tính/password/email; PostgreSQL là nguồn role/profile đáng tin cậy. Không lấy role từ metadata không đáng tin hoặc từ request ngoài lựa chọn signup đã được server kiểm tra.
- Nếu lỗi xảy ra sau khi Supabase đã tạo user nhưng trước khi PostgreSQL lưu hồ sơ pending, xử lý nhất quán an toàn, không retry signup tự động và không tạo tài khoản trùng. Nếu không thể khắc phục không cần schema/contract/config mới, dừng và xin duyệt phần mở rộng.
- Giữ mã lỗi ổn định; log loại lỗi hoặc SQLSTATE an toàn, không log email không cần thiết, password, token, key, raw response hoặc stack trace cho client.
- Không tự sửa cấu hình deployment, `.env`, `.env.example`, Supabase allow-list/template hoặc dữ liệu thật.

## Giới hạn

- Không sửa module ngoài Auth.
- Không tạo/sửa `*_test.go`, `test/`, `tests/`, `mocks/`; không chạy test hoặc migration.
- Sau triển khai, báo kiểm tra tĩnh/biên dịch đã chạy (nếu có) và các bước kiểm tra thủ công cho signup thành công, email trùng, rate limit, Supabase lỗi, PostgreSQL lỗi và timeout sau khi Supabase đã nhận request.
