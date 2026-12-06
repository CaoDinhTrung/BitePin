Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/go/copilot-instructions.md`, `.github/instructions/flutter/copilot-instructions.md`, skill `.github/skills/go/bitepin-go-clean-module/SKILL.md` và `.github/skills/flutter/bitepin-ddd-module/SKILL.md` (KHÔNG tạo/sửa file test; Flutter TUYỆT ĐỐI KHÔNG dùng `setState`; chỉ khảo sát Module Auth Go/Flutter và tích hợp Supabase liên quan trực tiếp).

Mục tiêu — Khảo sát hiện trạng và lập phương án chuyển trách nhiệm điều phối Supabase Auth sang Go:

1. Lần theo luồng đang chạy:
   - Theo dấu đăng ký, đăng nhập, xác minh email, gửi lại email, khôi phục/làm mới phiên và đăng xuất từ Flutter qua Go/Supabase tới PostgreSQL nếu có.
   - Xác định rõ request nào gọi Supabase trực tiếp từ Flutter, endpoint Go nào đang tồn tại, nơi lưu token/session và nơi đồng bộ hồ sơ/role.
   - Đối chiếu cấu hình API base URL, Supabase và các route với mã nguồn; chỉ đọc tên biến hoặc metadata cần thiết, KHÔNG in giá trị secret, token, mật khẩu, URL có credential hoặc dữ liệu cá nhân.
   - Truy nguyên lỗi kết nối khi đăng ký theo exception, loại lỗi, status/code và lớp tạo thông báo hiện tại. Phân biệt bằng chứng trong mã nguồn với dữ liệu cần lấy từ lần chạy thật; không kết luận nguyên nhân khi thiếu bằng chứng.
2. Đánh giá đích kiến trúc:
   - Đề xuất cách Go điều phối Supabase cho register/login/session và xác minh email, đồng thời xác định trách nhiệm của Supabase đối với danh tính, password, email và token.
   - Nêu luồng access/refresh token, logout, khôi phục phiên, chống replay/rate limit, email trùng, lỗi Supabase/PostgreSQL và đồng bộ hồ sơ không nhất quán.
   - Xác định nguồn tin cậy của `user_id`, `role`, trạng thái xác minh; không tin các giá trị quyền hoặc trạng thái do client gửi.
   - Nêu cách giữ tương thích/chuyển đổi tài khoản và phiên hiện hữu; không tạo hai cơ chế Auth song song ngoài giai đoạn chuyển đổi được duyệt.
3. Phạm vi thay đổi dự kiến:
   - Liệt kê file Go, Flutter, cấu hình môi trường, migration/schema hoặc dependency có thể cần thay đổi và lý do.
   - Đánh dấu rõ phần nào đổi API contract/interface dùng chung, phần nào có thể thực hiện độc lập trong Module Auth.
   - Không đọc/ghi/xóa dữ liệu thật; không sửa code, contract, schema, dependency, cấu hình triển khai hoặc `.env` trong prompt khảo sát này.
4. Kết quả:
   - Tóm tắt sơ đồ luồng hiện tại, bằng chứng về lỗi đăng ký, rủi ro và các quyết định kiến trúc còn cần chốt.
   - Đề xuất thứ tự dùng các prompt thiết kế contract, triển khai Go và chuyển Flutter; kèm các bước kiểm tra thủ công cần thiết.

Chỉ khảo sát và trình bày kết quả. Không sửa file, không gọi API thật, không chạy migration, không cài dependency và không tạo/chạy test.
