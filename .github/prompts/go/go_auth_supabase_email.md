Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/go/copilot-instructions.md`, `.github/instructions/flutter/copilot-instructions.md`, skill `.github/skills/go/bitepin-go-clean-module/SKILL.md` và `.github/skills/flutter/bitepin-ddd-module/SKILL.md` (KHÔNG tạo file test, Flutter TUYỆT ĐỐI KHÔNG dùng `setState`, chỉ tập trung DUY NHẤT vào Module Auth của Go và Flutter).

Mục tiêu — Thay xác thực email SMTP bằng Supabase Auth kết hợp Go:

1. Khảo sát luồng Auth hiện tại:
   - Đọc các lớp Auth của Go và Flutter, các endpoint đăng ký/đăng nhập/xác minh/gửi lại email, SMTP, JWT, local user và session.
   - Xác định nơi nào chỉ phục vụ Auth và nơi nào là hạ tầng dùng chung; không xóa hay thay đổi mailer nếu module khác còn sử dụng.
2. Thiết kế luồng Supabase:
   - Supabase Auth gửi email xác nhận và quản lý trạng thái xác minh; bỏ luồng OTP SMTP của Go trong Module Auth sau khi thay thế tương ứng.
   - Flutter gọi Supabase Auth cho đăng ký, đăng nhập và xác nhận email; chỉ điều hướng vào ứng dụng khi email đã xác minh.
   - Go xác minh token Supabase từ phía server trước khi cấp quyền API, đồng bộ/tìm hồ sơ BitePin trong PostgreSQL và lấy `role` từ dữ liệu đáng tin cậy phía server. Không tin `user_id`, `role`, trạng thái xác minh do client tự gửi.
   - Trình bày rõ chiến lược token, refresh, logout, liên kết Supabase user với `users.id`, xử lý tài khoản đã tồn tại và lỗi khi Supabase hoặc PostgreSQL không khả dụng. Không duy trì hai cơ chế xác thực song song ngoài giai đoạn chuyển đổi được duyệt.
3. Cấu hình và bảo mật:
   - Liệt kê biến môi trường cần cho Flutter và Go; secret/service-role key chỉ được đặt ở backend `.env`, tuyệt đối không đưa vào ứng dụng Flutter.
   - Đồng bộ `.env.example` bằng giá trị giả an toàn cho mọi biến mới; không đọc hoặc in giá trị bí mật ra log/console.
   - Nêu rõ dependency mới, thay đổi database/schema, endpoint hoặc contract cần thiết; không tự thêm hoặc chạy chúng trước khi được duyệt.
4. Kế hoạch chuyển đổi:
   - Liệt kê file dự kiến theo Domain, Usecase, Repository/Infrastructure, Delivery HTTP, Flutter Application/Infrastructure/Presentation và migrations nếu thực sự cần.
   - Nêu cách xử lý user hiện hữu và dữ liệu đăng ký; KHÔNG tự xóa user hay dữ liệu DB trong prompt này.
   - Nêu các luồng thủ công cần kiểm tra sau khi triển khai mà không tạo file test.

Trước khi triển khai, trình bày kiến trúc token, contract API, thay đổi schema/dependency và danh sách file; dừng lại chờ tôi duyệt (`OK` / `Duyệt`). Không sửa code, chạy migration, thay đổi dependency, sửa dữ liệu hay tạo file test trước khi được duyệt.
