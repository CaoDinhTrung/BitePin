Tiếp tục sử dụng Design System BitePin hiện có ở UI Sprint 1 và phong cách màn hình Auth trong UI Sprint 2. Hãy cập nhật giao diện **Đăng nhập/Đăng ký** với logo dọc BitePin và trạng thái vai trò rõ ràng:

1. **Logo màn hình Auth:**
   - Dùng asset `mobile/assets/logos/logo_bitepin_vertical.png` cho cả màn hình Đăng nhập và Đăng ký.
   - Đặt logo ở giữa theo chiều ngang, trong vùng đầu trang của nội dung Auth; giữ bố cục cân đối trên kích thước màn hình hẹp và khi bàn phím mở.
   - Tăng kích thước hiển thị logo đúng **40% so với kích thước widget hiện tại**. Trước khi chỉnh, xác định kích thước hiện hành trong UI và giữ nguyên tỷ lệ ảnh; không kéo méo hoặc cắt mất nội dung logo.
   - Dùng cùng cách căn chỉnh và tỷ lệ hiển thị ở hai màn hình để nhận diện nhất quán.
2. **Đăng ký theo vai trò:**
   - Giữ bộ chọn Customer/Merchant và phong cách từ UI Sprint 2.
   - Làm rõ mô tả ngắn cho từng lựa chọn: Customer khám phá/chia sẻ trải nghiệm; Merchant tạo và quản lý cửa hàng.
   - Trạng thái chọn phải dễ nhận biết trong Light Mode và Dark Mode, đồng thời không làm thay đổi cấu trúc form không liên quan.
3. **Yêu cầu trình bày và phạm vi:**
   - Dùng token màu, typography, khoảng cách và component hiện có; không tạo Design System mới hoặc thêm dependency.
   - Giữ form, validation, liên kết chuyển màn hình và tương tác hiện hữu; chỉ điều chỉnh các phần cần thiết cho logo và nhận diện vai trò.
   - Nếu prompt được dùng để sửa ứng dụng Flutter, tuân thủ `.github/instructions/flutter/copilot-instructions.md` và skill `.github/skills/flutter/bitepin-ddd-module`: không dùng `setState`, không tạo file test.

Trước khi chỉnh giao diện, nêu các màn hình/widget sẽ cập nhật và kích thước logo hiện tại dùng làm mốc tăng 40%. Nếu asset chưa được khai báo trong `mobile/pubspec.yaml` hoặc cần thay đổi ngoài màn hình Auth, trình bày ảnh hưởng và chờ tôi duyệt trước.
