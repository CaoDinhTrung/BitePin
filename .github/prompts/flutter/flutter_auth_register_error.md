Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/flutter/copilot-instructions.md` và skill `.github/skills/flutter/bitepin-ddd-module/SKILL.md`. **Không tạo hoặc sửa file test; Flutter tuyệt đối không dùng `setState`; chỉ tập trung DUY NHẤT vào luồng đăng ký thuộc Module Auth Flutter.**

Mục tiêu — tìm và khắc phục việc Flutter chỉ hiển thị thông báo “Chưa thể tạo tài khoản. Vui lòng kiểm tra thông tin và thử lại.” khi đăng ký:

1. Khảo sát luồng đăng ký hiện tại:
   - Lần theo request từ form và validation qua Bloc/Cubit, repository, remote data source, API service/DTO đến endpoint Go đang được cấu hình.
   - Xác định chính xác lớp tạo thông báo hiện tại và dữ liệu lỗi API mà Flutter nhận được; đối chiếu mã trạng thái, mã lỗi và cấu trúc response với contract hiện hành.
   - Không suy đoán nguyên nhân khi chưa có bằng chứng từ mã nguồn và luồng xử lý hiện tại.
2. Phân loại lỗi:
   - Phân biệt lỗi validation, email đã tồn tại, lỗi xác thực/xác minh, lỗi mạng/máy chủ và lỗi đồng bộ hồ sơ nếu contract cung cấp đủ thông tin.
   - Kiểm tra các exception và nhánh fallback khiến nhiều lỗi khác nhau cùng bị ánh xạ thành thông báo chung.
   - Không ghi hoặc hiển thị token, mật khẩu, secret, dữ liệu cá nhân không cần thiết, stack trace hay chi tiết nội bộ.
3. Khắc phục trong phạm vi Flutter:
   - Nếu nguyên nhân thuộc Flutter, sửa mapping lỗi hoặc trạng thái Auth cần thiết để hiển thị thông báo hữu ích, an toàn và phù hợp với ngôn ngữ giao diện hiện tại.
   - Giữ nguyên contract API và hành vi đăng ký hiện tại nếu backend chưa xác nhận thay đổi.
   - Không tự thêm retry có thể tạo tài khoản trùng, dependency mới, schema, endpoint mới hoặc cơ chế xác thực thứ hai.
4. Giới hạn và phê duyệt:
   - Chỉ sửa các file Auth Flutter cần thiết; không refactor module khác, không thay đổi cấu trúc thư mục, cấu hình triển khai hoặc dữ liệu thật.
   - Nếu nguyên nhân nằm ở Go, Supabase, PostgreSQL hoặc cần thay đổi API contract/interface dùng chung, nêu bằng chứng, file/phần phụ thuộc và tác động; không tự sửa Module Go trong prompt Flutter này.
   - Trước mọi thay đổi lớn hoặc thay đổi contract dùng chung, trình bày kế hoạch ngắn gọn gồm nguyên nhân, hướng sửa, file dự kiến và ảnh hưởng; dừng chờ tôi duyệt (`OK` / `Duyệt`).
5. Tự rà soát:
   - Tóm tắt nguyên nhân đã xác nhận, file đã sửa và cách các lỗi được ánh xạ.
   - Nêu các bước kiểm tra thủ công cho đăng ký thành công và các lỗi có thể tái hiện; không tạo file test, thư mục `tests/` hoặc `mocks/`.
   - Xác nhận không dùng `setState`, không thêm dependency và không để thông tin nhạy cảm trong UI/log.

Không tạo hoặc sửa file test. Không sửa Module Go, API contract, schema, dependency hay dữ liệu trong phạm vi prompt này. Nếu cần một trong các thay đổi đó, dừng và trình bày kế hoạch để tôi duyệt trước.
