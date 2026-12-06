Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/flutter/copilot-instructions.md`, `.github/instructions/go/copilot-instructions.md`, skill `.github/skills/flutter/bitepin-ddd-module/SKILL.md` và `.github/skills/go/bitepin-go-clean-module/SKILL.md` (KHÔNG tạo/sửa file test; Flutter TUYỆT ĐỐI KHÔNG dùng `setState`; chỉ chuyển Module Auth Flutter sang contract Go đã duyệt).

Mục tiêu — Chuyển luồng Auth Flutter sang API Go sau khi backend đã sẵn sàng:

1. Xác minh điều kiện và luồng hiện tại:
   - Đọc contract API Auth đã được duyệt và đối chiếu với route/response thực tế của Go; nếu backend chưa triển khai đủ hoặc không khớp contract, dừng và báo phần còn thiếu.
   - Lần theo register/login/verify/resend/session restore/refresh/logout trong Flutter từ UI qua Bloc, repository, remote data source, API service, DTO và local storage.
   - Xác định các lời gọi Supabase Auth trực tiếp đang được dùng và chỉ loại bỏ chúng khi endpoint Go thay thế đầy đủ hành vi tương ứng.
2. Chuyển đổi theo DDD Flutter hiện có:
   - Dùng Retrofit/API service, DTO và repository hiện có hoặc bổ sung trong đúng lớp Auth; giữ domain interface, Bloc và UI tách biệt theo kiến trúc dự án.
   - Ánh xạ response/error code theo contract đã duyệt để phân biệt validation, email trùng, xác minh email, rate limit, mạng/máy chủ và đồng bộ hồ sơ.
   - Lưu/refresh/xóa token theo chiến lược đã duyệt và cơ chế lưu trữ an toàn hiện có; không log hoặc hiển thị token, password, secret, stack trace hay dữ liệu cá nhân không cần thiết.
   - Không để Flutter quyết định role/quyền truy cập từ giá trị chưa được server xác nhận. Không tự thêm retry có thể tạo tài khoản trùng hoặc cơ chế xác thực thứ hai.
3. Giới hạn và phê duyệt:
   - Chỉ sửa file Module Auth Flutter cần thiết. Không sửa Go, contract API, schema, dependency, cấu hình triển khai hoặc dữ liệu thật trong prompt này.
   - Nếu implementation Go, contract, token strategy hoặc interface dùng chung cần thay đổi, nêu bằng chứng, file/phụ thuộc và tác động; dừng chờ duyệt riêng.
   - Không tạo/chỉnh file test, thư mục `test/`, `tests/` hoặc `mocks/`; không dùng `setState`; không thêm dependency.
4. Tự rà soát:
   - Tóm tắt file đã sửa và cách Flutter đi qua Go cho register/login/verify/session/logout.
   - Nêu bước kiểm tra thủ công cho thành công, email trùng/chưa xác minh, validation, mất mạng, Supabase/Go lỗi và khôi phục phiên.
   - Xác nhận không còn lời gọi Supabase Auth trực tiếp trong các luồng đã chuyển, không có secret/token trong UI/log và không ảnh hưởng Auth ngoài phạm vi.

Trước khi sửa, trình bày ngắn gọn các endpoint Go sẽ dùng và file Auth Flutter dự kiến. Nếu có thay đổi lớn hoặc phát hiện contract dùng chung chưa được duyệt, dừng để tôi duyệt (`OK` / `Duyệt`) trước khi tiếp tục.
