Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/go/copilot-instructions.md` và skill `.github/skills/go/bitepin-go-clean-module/SKILL.md` (KHÔNG tạo/sửa file test; chỉ tập trung DUY NHẤT vào Module Auth Go và các tích hợp Supabase/PostgreSQL cần thiết).

Mục tiêu — Triển khai phía Go điều phối Supabase Auth theo contract đã được duyệt:

1. Điều kiện bắt đầu:
   - Đọc kết quả khảo sát và contract Auth đã được người dùng duyệt; xác minh contract đó khớp mã nguồn hiện hành.
   - Trước khi sửa, trình bày ngắn gọn nguyên nhân đã xác nhận, file dự kiến, endpoint/contract bị ảnh hưởng, dependency, schema và cấu hình cần đổi.
   - Nếu contract chưa được duyệt, hoặc phát hiện cần đổi contract/interface, thêm dependency, migration/schema hay cấu hình triển khai ngoài nội dung đã duyệt, dừng và xin duyệt riêng; không tự mở rộng phạm vi.
2. Triển khai theo Clean Architecture hiện có:
   - Đặt validation ở delivery, quy tắc nghiệp vụ ở usecase, tích hợp Supabase/PostgreSQL sau interface phù hợp; chỉ thêm route/DTO/service cần thiết theo contract.
   - Go là điểm điều phối cho register/login/session theo contract; Supabase tiếp tục là nhà cung cấp danh tính/password/email/token theo kiến trúc đã duyệt. Không tự tạo hệ thống mật khẩu/JWT song song.
   - Xác minh danh tính và trạng thái email ở phía server; lấy role từ nguồn dữ liệu đáng tin cậy. Không tin `user_id`, role hoặc trạng thái xác minh trong payload Flutter.
   - Xử lý an toàn email trùng, lỗi mạng/timeout, rate limit, lỗi Supabase/PostgreSQL và đồng bộ profile; không retry thao tác có thể tạo tài khoản trùng nếu chưa có đảm bảo idempotency.
   - Giữ response theo envelope và error code đã duyệt; log loại lỗi/mã an toàn, không log password, token, service-role key, email không cần thiết, raw body nhạy cảm hoặc stack trace ra client.
3. Secret và cấu hình:
   - Đọc credential/endpoint từ `.env` theo cơ chế cấu hình hiện có; service-role key chỉ ở backend.
   - Nếu contract đã duyệt yêu cầu biến mới, cập nhật `.env.example` bằng giá trị giả; không in giá trị `.env`, không sửa cấu hình triển khai hay dữ liệu thật nếu chưa duyệt.
4. Giới hạn và tự rà soát:
   - Chỉ sửa Module Auth Go và các file cấu hình được duyệt; không sửa Flutter, UI, module khác hoặc dữ liệu thật.
   - Không tạo/chỉnh `*_test.go`, `test/`, `tests/`, `mocks/`; nêu kiểm tra thủ công cho register/login/verify/session/refresh/logout và các lỗi tương ứng.
   - Rà soát quyền truy cập, secret, error mapping, tính tương thích contract và không để hai luồng Auth song song ngoài kế hoạch chuyển đổi đã duyệt.

Trước khi thực hiện thay đổi lớn, contract/interface dùng chung, dependency hoặc schema, trình bày kế hoạch gồm nguyên nhân, file và ảnh hưởng rồi dừng chờ tôi duyệt (`OK` / `Duyệt`). Không chạy migration hoặc thao tác dữ liệu thật trong prompt này.
