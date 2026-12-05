Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/go/copilot-instructions.md` và skill `.github/skills/go/bitepin-go-clean-module/SKILL.md` (KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Auth và xử lý lỗi đăng ký).

Mục tiêu Sprint 5 — Khắc phục lỗi `unexpected_failure` khi đăng ký và đảm bảo đồng bộ hồ sơ Auth:

1. Khảo sát luồng đăng ký hiện tại:
   - Lần theo request từ endpoint đăng ký qua handler, usecase, repository PostgreSQL và tích hợp Supabase Auth (nếu đang sử dụng).
   - Đọc cấu hình, mapping lỗi và logging liên quan; không in hoặc tiết lộ giá trị `.env`, service-role key, token, mật khẩu hay dữ liệu cá nhân.
   - Xác định chính xác `unexpected_failure` được tạo ở lớp nào và các lỗi gốc có thể bị che khuất; phân biệt lỗi validation, email đã tồn tại, lỗi Supabase, lỗi PostgreSQL và lỗi đồng bộ.
2. Phân tích tình huống dữ liệu không nhất quán:
   - Kiểm tra quan hệ định danh giữa Supabase Auth user và bản ghi `users` PostgreSQL, bao gồm khóa liên kết, ràng buộc unique và thứ tự tạo/cập nhật hiện hành.
   - Phân tích các trường hợp Supabase user còn nhưng `users` đã bị xóa; `users` còn nhưng Supabase user đã bị xóa; đăng ký bị gián đoạn giữa hai hệ thống; retry với email đã tồn tại.
   - Chỉ dùng truy vấn đọc/metadata an toàn nếu cần khảo sát trạng thái dữ liệu. Không xóa, sửa hoặc tạo dữ liệu; không chạy migration hay thao tác destructive.
3. Đề xuất và triển khai cách xử lý trong phạm vi Auth sau khi xác định nguyên nhân:
   - Bảo đảm retry/đăng ký lại xử lý được hồ sơ PostgreSQL bị thiếu mà không tạo tài khoản trùng hoặc cấp sai vai trò.
   - Giữ `role` lấy từ nguồn dữ liệu tin cậy phía server; không tin `user_id`, `role` hoặc trạng thái xác minh do client tự gửi.
   - Trả lỗi API có mã và thông điệp phù hợp, giữ chi tiết nội bộ trong log an toàn và không để mọi lỗi biến thành `unexpected_failure` không thể chẩn đoán.
   - Giữ tương thích với contract Auth Flutter hiện tại hoặc nêu rõ thay đổi contract cần thiết trước khi sửa.
4. Giới hạn và phê duyệt:
   - Chỉ sửa Module Auth cần thiết. Không thay đổi schema, dependency, contract dùng chung, dữ liệu thật hoặc cấu hình triển khai khi chưa trình bày tác động.
   - Nếu cần migration, dependency mới, thay đổi interface dùng chung hoặc thay đổi ngoài Module Auth, dừng và trình bày kế hoạch ngắn gọn để tôi duyệt trước.
   - Không tự xóa user Supabase/PostgreSQL hoặc dữ liệu liên quan.
5. Tự rà soát:
   - Liệt kê nguyên nhân đã xác nhận, các file đã sửa và luồng đăng ký cần kiểm tra thủ công.
   - Không tạo file test, `tests/`, `mocks/`; không ghi secret vào log hoặc tài liệu.

Trước khi thực hiện bất kỳ thay đổi lớn nào, trình bày nguyên nhân, hướng sửa, file dự kiến và ảnh hưởng đến dữ liệu/contract để tôi duyệt. Không thực thi thao tác dữ liệu destructive trong Sprint này.
