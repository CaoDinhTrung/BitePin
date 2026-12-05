Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/flutter/copilot-instructions.md` và skill `.github/skills/flutter/bitepin-ddd-module/SKILL.md` (TUYỆT ĐỐI KHÔNG dùng `setState`, KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào trải nghiệm Auth theo vai trò Customer/Merchant).

Mục tiêu Sprint 5 — Phân tách trải nghiệm Customer và Merchant trong ứng dụng:

1. Khảo sát luồng vai trò hiện có:
   - Lần theo vai trò từ đăng ký/đăng nhập, DTO và domain model, lưu session/local storage, đến điều hướng sau xác thực và cấu hình các tab trong ứng dụng.
   - Xác định nguồn role đang được tin cậy và cách role được khôi phục sau khi mở lại ứng dụng hoặc refresh token.
   - Không suy đoán role từ lựa chọn UI nếu server chưa xác nhận; không để client payload tự quyết định quyền truy cập.
2. Trải nghiệm đăng ký và điều hướng:
   - Giữ lựa chọn một trong hai vai trò `CUSTOMER` hoặc `MERCHANT` trong đăng ký theo contract hiện tại; hiển thị nội dung mô tả phù hợp cho từng vai trò.
   - Sau xác thực, dựng điều hướng theo role đã được xác nhận: Customer không nhìn thấy tab, nút, trang hay đường dẫn tạo/quản lý cửa hàng dành cho Merchant; Merchant tiếp tục có quyền truy cập các tính năng cửa hàng.
   - Kiểm tra các điểm vào điều hướng khác như deep link, nút quay lại và trạng thái khởi động để Customer không thể mở giao diện Merchant chỉ bằng cách đi vòng qua tab bar.
   - Giữ các màn hình và tính năng dùng chung (ví dụ bản đồ/khám phá) theo hành vi hiện tại nếu không thuộc phạm vi phân quyền.
3. Xử lý lỗi đăng ký:
   - Rà soát mapping lỗi API trong Auth để hiển thị thông báo hữu ích cho lỗi đăng ký thay vì chỉ hiện `unexpected_failure` chung chung.
   - Không đưa chi tiết hệ thống, secret hoặc thông tin nhạy cảm vào UI/log. Không tự thêm cơ chế retry có thể tạo tài khoản trùng.
   - Nếu cần thay đổi API contract hoặc logic backend, nêu rõ phần phụ thuộc và dừng để trình bày kế hoạch phê duyệt; không tự sửa module Go trong prompt Flutter này.
4. Phạm vi DDD và quy tắc triển khai:
   - Chỉ sửa các lớp Auth/điều hướng cần thiết; dùng cấu trúc Application, Domain, Infrastructure và Presentation hiện có.
   - Dùng Bloc/Cubit hoặc `ValueNotifier` theo đúng loại trạng thái; không dùng `setState`.
   - Không thêm dependency, thay đổi schema, tạo file test hoặc refactor module không liên quan.
5. Tự rà soát:
   - Liệt kê các route/tab hiển thị cho từng vai trò và các file đã sửa.
   - Kiểm tra không còn lối vào giao diện Merchant từ tài khoản Customer trong luồng điều hướng được chỉnh sửa; nêu các bước kiểm tra thủ công, không tạo test.

Trước khi thực hiện thay đổi lớn hoặc thay đổi contract dùng chung, trình bày ngắn gọn file dự kiến, tác động và phụ thuộc để tôi duyệt. Chỉ triển khai phần Auth/điều hướng Flutter thuộc phạm vi Sprint này.
