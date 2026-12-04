Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md` và `.github/instructions/go/copilot-instructions.md` (KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào việc dọn dữ liệu tài khoản Auth trong database môi trường development).

Mục tiêu — Lập phương án xóa dữ liệu đăng ký hiện có để chuẩn bị chuyển xác thực email sang Supabase:

1. Khảo sát database trước khi đề xuất xóa:
   - Đọc migrations, khóa ngoại, ràng buộc `ON DELETE`, bảng session/token và các bảng liên kết với `users`.
   - Xác định database/host/schema và `APP_ENV` mục tiêu bằng metadata an toàn; không in password, connection string hoặc secret.
   - Liệt kê số lượng bản ghi theo từng bảng có thể bị ảnh hưởng và phân biệt dữ liệu user, dữ liệu phụ thuộc, dữ liệu hệ thống/seed.
2. Đề xuất kế hoạch an toàn:
   - Chỉ nhắm tới database development cục bộ. Nếu không xác định chắc chắn môi trường là development hoặc thấy database production/shared, dừng và báo rõ.
   - Trình bày cách backup/khôi phục, thứ tự xóa các bản ghi phụ thuộc và câu SQL preview trước khi viết câu SQL xóa.
   - Không dùng `DROP`, `TRUNCATE ... CASCADE`, reset schema hoặc migration để thay cho xóa dữ liệu tài khoản.
   - Giữ nguyên schema, migration history và dữ liệu không liên quan Auth; mô tả riêng các bản ghi cửa hàng/bài viết sẽ bị ảnh hưởng thay vì âm thầm xóa chúng.
3. Thực thi có kiểm soát:
   - Ở bước đầu, chỉ cung cấp kế hoạch, câu lệnh đọc/preview và phạm vi tác động; KHÔNG chạy câu lệnh xóa.
   - Chỉ sau khi tôi duyệt phạm vi, backup và database đích bằng xác nhận rõ ràng `XÁC NHẬN XÓA DỮ LIỆU AUTH`, mới chuẩn bị lệnh xóa trong transaction để tôi xem lại.
   - Không tự thực thi lệnh xóa sau khi soạn; chờ xác nhận riêng cho thao tác thực thi.

Trình bày database đích (đã che thông tin nhạy cảm), số lượng bản ghi dự kiến ảnh hưởng, phương án backup/rollback và SQL preview trước khi chờ tôi duyệt. Không thay đổi schema, không sửa code module khác và không tạo file test.
