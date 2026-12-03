Giữ nguyên Design System của BitePin từ Sprint 1. Hãy xây dựng giao diện tương tác cho **Module Bản đồ & Quản lý Cửa hàng** gồm 2 phân hệ chính (tạo thanh chuyển nhanh ở trên cùng giữa góc nhìn **Customer** và **Merchant** để kiểm tra cả 2 luồng):

1. **Góc nhìn Khách hàng — Bản đồ Mapbox (`pages/map/`):**
   - Giao diện bản đồ toàn màn hình phong cách Mapbox Vector (mô phỏng khu vực Quận Tân Phú, TP.HCM với các tuyến đường, công viên, giao lộ rõ nét, hỗ trợ giao diện bản đồ sáng/tối đồng bộ với theme).
   - **Thanh tìm kiếm nổi phía trên** + **Dải chip lọc 5 danh mục** cuộn ngang (`Tất cả`, `Quán ăn`, `Đồ uống`, `Spa`, `Barber`, `Nail`). Bấm vào từng chip sẽ lọc các ghim (markers) hiển thị trên bản đồ.
   - **Custom Mapbox Markers:** Hiển thị các pin địa điểm có icon theo danh mục và viền/chấm trạng thái phản ánh trực tiếp tình trạng quán (`Quán đang mở` màu xanh, `Đóng cửa đột xuất` màu vàng cam, `Nghỉ lễ` màu đỏ/xám).
   - **Interactive Bottom Sheet:** Khi bấm vào một marker trên bản đồ, trượt lên thẻ xem nhanh thông tin quán gồm: ảnh thumbnail, tên quán, badge danh mục, badge trạng thái mở cửa, địa chỉ, khoảng cách (ví dụ `1.2 km`) và nút "Xem đánh giá & chi tiết".

2. **Góc nhìn Thương nhân — Quản lý Cửa hàng (`pages/merchant_stores/`):**
   - Thanh tiêu đề hiển thị rõ giới hạn số lượng quán: Badge **`2/3 cửa hàng`** (và có nút thử nghiệm trạng thái **`3/3 cửa hàng - Đã đạt giới hạn`** làm nút "+ Thêm cửa hàng" tự động chuyển sang trạng thái Disabled kèm chú thích).
   - Danh sách thẻ các cửa hàng đã đăng tải: mỗi thẻ hiển thị ảnh đại diện quán, tên quán, danh mục (`Quán ăn`, `Spa`...), địa chỉ và **Bộ điều khiển trạng thái nhanh** (`Quán đang mở` / `Đóng cửa đột xuất` / `Nghỉ lễ`) dùng `AnimatedPillSwitch` / Segmented Control — khi bấm đổi trạng thái, màu badge trên thẻ cập nhật ngay lập tức.
   - Modal/Sheet **"Đăng tải / Chỉnh sửa cửa hàng"**: Form nhập tên quán, chọn 1 trong 5 danh mục, nhập địa chỉ và khung bản đồ mini để thả ghim tọa độ.
