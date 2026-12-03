Bạn là Lead UI/UX Designer & Front-end Architect cho ứng dụng **BitePin** — nền tảng kết nối Khách hàng (Customer) và Thương nhân (Merchant) khám phá địa điểm ăn uống & làm đẹp qua bản đồ trực quan.

Hãy xây dựng một giao diện tương tác (Interactive Mobile UI Showcase khung 390x844px, có nút chuyển đổi nhanh **Light Mode / Dark Mode** ở góc trên) trình bày trọn bộ **Design System & Core UI Kit** cho BitePin theo phong cách hiện đại, gọn gàng, tối ưu trải nghiệm bản đồ:

1. **Bảng màu (Color Tokens):**
   - Primary Brand Color: Cam san hô ấm áp (kích thích vị giác & phong cách sống năng động) kèm các sắc độ nhấn.
   - Surface & Background: Tách biệt rõ nền chính, nền thẻ (Card) và Bottom Sheet cho cả Light Mode và Dark Mode.
   - Semantic Status Colors (dùng cho trạng thái cửa hàng):
     - `OPEN` (Quán đang mở): Xanh ngọc lục bảo (Emerald Green).
     - `TEMP_CLOSED` (Đóng cửa đột xuất): Vàng hổ phách (Amber).
     - `HOLIDAY` (Nghỉ lễ): Đỏ hồng / Xám trầm (Rose/Slate).

2. **Typography & Radius:**
   - Thang kích thước chữ rõ ràng (Display, Heading, Title, Body, Caption) và hệ thống bo góc chuẩn (Input, Button, Card, Bottom Sheet, Pill Badge).

3. **Core Reusable Widgets (Hiển thị đầy đủ các trạng thái tương tác):**
   - `AppTextFormField`: Ô nhập liệu hỗ trợ trạng thái mặc định, đang focus, báo lỗi validation màu đỏ và nút ẩn/hiện mật khẩu.
   - `AppButton`: Các biến thể Primary, Secondary, Outline, Loading (spinner) và Disabled.
   - `AnimatedPillSwitch`: Công tắc dạng viên thuốc chuyển động mượt mà (dùng để chuyển vai trò Customer/Merchant và chuyển trạng thái cửa hàng).
   - `AppSnackbar`: 3 mẫu thông báo nổi (Success, Failure, Warning).
   - `Category & Status Chips`: Bộ nhãn hiển thị 5 danh mục (`Quán ăn`, `Đồ uống`, `Spa`, `Barber`, `Nail`) kèm icon và 3 trạng thái hoạt động của quán.

Giữ nguyên hệ thống Design Tokens này để sử dụng xuyên suốt cho các màn hình ở các bước tiếp theo.
