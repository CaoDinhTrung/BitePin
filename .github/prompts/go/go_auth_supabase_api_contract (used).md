Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/go/copilot-instructions.md`, `.github/instructions/flutter/copilot-instructions.md`, skill `.github/skills/go/bitepin-go-clean-module/SKILL.md` và `.github/skills/flutter/bitepin-ddd-module/SKILL.md` (KHÔNG tạo/sửa file test; Flutter TUYỆT ĐỐI KHÔNG dùng `setState`; chỉ thiết kế contract Module Auth Go/Flutter).

Mục tiêu — Chốt contract để Go điều phối Supabase Auth trước khi triển khai:

1. Căn cứ thiết kế:
   - Đọc kết quả khảo sát Auth hiện tại và kiểm tra lại các route/DTO/response liên quan trực tiếp trong mã nguồn.
   - Phân biệt endpoint đang tồn tại với endpoint đề xuất; không giả định endpoint hoặc khả năng của Supabase khi chưa xác minh trong mã nguồn/tài liệu cấu hình sẵn có.
2. Đề xuất contract cho các luồng cần thiết:
   - Đăng ký, đăng nhập, xác minh email/gửi lại email, lấy/khôi phục phiên, refresh và logout; giải thích endpoint nào thực sự cần Go cung cấp và endpoint nào do Supabase xử lý.
   - Với từng endpoint, mô tả method/path, request/response, status HTTP, envelope, mã lỗi ổn định, validation và hành vi idempotency/rate limit phù hợp.
   - Nêu rõ token nào được trả về/lưu ở đâu, cách Flutter gọi API được bảo vệ, cách Go xác minh access token và xử lý refresh/logout mà không lộ service-role key.
   - Quy định nguồn dữ liệu của `user_id`, role, trạng thái xác minh và quy tắc đồng bộ profile; không tin các trường quyền do client gửi.
   - Mô tả lỗi Supabase, email trùng, email chưa xác minh, mạng/timeout, giới hạn gửi email, PostgreSQL và lỗi đồng bộ hồ sơ; không trả stack trace, secret hoặc chi tiết nội bộ.
3. Tương thích và tác động:
   - Đánh giá ảnh hưởng tới Flutter, Go, user/session hiện hữu, cấu hình triển khai và client đang dùng contract cũ.
   - Liệt kê dependency, biến môi trường, schema/migration hoặc interface dùng chung có thể cần thay đổi. Không tự chọn thay đổi chưa có căn cứ.
   - Nêu phương án chuyển đổi/rollback và cách tránh tạo tài khoản trùng khi request bị timeout hoặc client thử lại.
4. Ranh giới:
   - Chỉ trình bày đề xuất và ví dụ contract; không sửa code, API contract, schema, dependency, `.env`, `.env.example` hoặc dữ liệu.
   - Không gọi API thật, không chạy migration và không tạo/chạy test.

Trình bày contract đề xuất, các quyết định cần người dùng chọn, file/module dự kiến bị ảnh hưởng và rủi ro tương thích. Dừng chờ tôi duyệt rõ ràng (`OK` / `Duyệt`) trước mọi triển khai hoặc thay đổi contract.
