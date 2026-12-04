Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md` và `.github/instructions/go/copilot-instructions.md` (KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào hướng dẫn kết nối và quản lý PostgreSQL của BitePin bằng pgAdmin 4).

Mục tiêu — Soạn hướng dẫn pgAdmin 4 phù hợp với cấu hình Docker hiện tại của dự án:

1. Khảo sát cấu hình hiện hành:
   - Đọc `docker-compose.yml`, `.env.example`, PostgreSQL service, volume, healthcheck, migrations và tên network.
   - Không đọc/in mật khẩu hoặc secrets từ `.env`; trong hướng dẫn chỉ nêu tên biến cần lấy như `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`.
   - Xác định PostgreSQL có publish port ra host hay không. Không giả định `localhost:5432` hoạt động nếu Compose chưa mở port.
2. Viết hướng dẫn bằng tiếng Việt:
   - Nêu các cách kết nối phù hợp: pgAdmin 4 chạy trên máy host, hoặc pgAdmin chạy trong Docker cùng network với PostgreSQL; phân biệt hostname/port cho từng cách.
   - Hướng dẫn tạo Server trong pgAdmin: General/Name, Connection/Host, Port, Maintenance database, Username, Password và cách lưu kết nối an toàn.
   - Hướng dẫn duyệt schema/tables, xem dữ liệu, chạy câu SQL đọc, kiểm tra migration và ngắt kết nối.
   - Thêm mục xử lý lỗi thường gặp: port chưa publish, sai hostname giữa container/host, container chưa healthy, thông tin `.env` không khớp, database chưa khởi tạo.
3. Guardrails:
   - Nếu cần sửa Compose để mở port hoặc thêm service pgAdmin, trình bày lựa chọn an toàn (ưu tiên chỉ bind `127.0.0.1`) cùng rủi ro và file dự kiến; dừng chờ duyệt trước khi sửa.
   - Không mở PostgreSQL ra mạng công cộng, không thêm service/dependency, không chạy migration và không thay đổi dữ liệu.
   - Đánh dấu rõ thao tác chỉ đọc và thao tác có thể sửa/xóa dữ liệu; không yêu cầu người dùng chia sẻ credentials.

Trả lời bằng hướng dẫn thao tác theo từng bước và dùng đúng giá trị cấu hình thực tế sau khi đọc repo. Nếu kết nối host chưa khả thi với Compose hiện tại, nói rõ điều kiện cần thay đổi và trình bày kế hoạch file để tôi duyệt; không tự sửa file.
