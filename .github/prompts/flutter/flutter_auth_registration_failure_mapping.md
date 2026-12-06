Đọc kỹ và tuân thủ `AGENTS.md`, `.github/instructions/flutter/copilot-instructions.md` và `.github/skills/flutter/bitepin-ddd-module/SKILL.md`. Chỉ tập trung vào error mapping của luồng đăng ký Module Auth Flutter.

## Điều kiện bắt đầu

- Dùng status HTTP, error code và loại lỗi đã được khử nhạy cảm từ lần chạy thật; đối chiếu với endpoint Go hiện tại.
- Nếu backend trả `AUTH_CONFIGURATION_ERROR`, `AUTH_PROVIDER_UNAVAILABLE`, `PROFILE_SYNC_FAILED` hoặc lỗi API chưa có mapping chính xác, phân biệt mapping Flutter với nguyên nhân backend. Không thay đổi message để che một lỗi server chưa được xử lý.
- Nếu cần đổi Go, contract/interface, schema, dependency, cấu hình triển khai hoặc dữ liệu, chỉ nêu bằng chứng và kế hoạch; dừng chờ duyệt riêng.

## Cách sửa khi lỗi đã xác nhận thuộc Flutter

- Chỉ sửa Auth Flutter cần thiết: repository/error mapper, Bloc state nếu cần, và thông báo tại màn hình đăng ký.
- Ánh xạ validation, email trùng, rate limit, network/timeout, provider/configuration và profile sync thành thông báo tiếng Việt an toàn, tương ứng đúng nguyên nhân.
- `PROFILE_SYNC_FAILED` trong signup có thể phát sinh trước xác minh email; không hiển thị câu khẳng định tài khoản đã được xác thực.
- Không đưa raw server message, raw body, stack trace, token, password, secret hoặc PII không cần thiết vào UI/log.
- Không thêm retry signup tự động; request timeout có thể xảy ra sau khi Supabase đã tạo tài khoản.

## Giới hạn

- Không sửa Go, API contract, schema, dependency, `.env`, deployment hoặc module khác.
- Không tạo/sửa file test, `test/`, `tests/`, `mocks/`; không chạy test; tuyệt đối không dùng `setState`.
- Tóm tắt status/code được map và nêu bước kiểm tra thủ công cho success, duplicate email, validation, rate limit, mất mạng, lỗi Supabase và lỗi đồng bộ hồ sơ.
