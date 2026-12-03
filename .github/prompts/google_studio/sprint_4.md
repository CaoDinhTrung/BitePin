Giữ nguyên Design System của BitePin từ Sprint 1. Hãy xây dựng giao diện tương tác cho **Module Khám phá & Hồ sơ** gồm 2 màn hình chính (có thanh chuyển nhanh góc nhìn **Customer** và **Merchant**):

1. **Màn hình Khám phá (`pages/discovery/`):**
   - Thanh bộ lọc phía trên: Lọc theo 5 danh mục (`Tất cả`, `Quán ăn`, `Đồ uống`, `Spa`, `Barber`, `Nail`) và bộ lọc theo cửa hàng (giúp Thương nhân dễ dàng lọc xem các đánh giá của khách về quán của mình hoặc quán đối thủ).
   - **Danh sách bài viết trải nghiệm (Feed Cards):**
     - Header bài viết: Avatar khách hàng, tên, thời gian đăng, và thẻ gắn địa điểm cửa hàng kèm danh mục (bấm được để xem vị trí quán).
     - Nội dung đánh giá trải nghiệm + số sao.
     - Hiển thị phân biệt 2 loại media: **Bài đăng hình ảnh** (lưới ảnh sắc nét từ Cloudflare R2) và **Bài đăng Video ngắn** (khung video dọc tỷ lệ 9:16 từ Cloudinary có nút Play, thanh tiến trình và nhãn thời lượng).
   - **Nút `+ Đăng trải nghiệm` (chỉ hiển thị ở góc nhìn Customer):** Mở Bottom Sheet đăng bài gồm: chọn cửa hàng đã ghé, chấm điểm, viết cảm nhận và 2 nút tải lên tách biệt (`Thêm hình ảnh` và `Thêm video ngắn`).

2. **Màn hình Hồ sơ (`pages/profile/`):**
   - **Khi ở vai trò Khách hàng (`Customer`):**
     - Ảnh bìa (Cover), ảnh đại diện (Avatar) bo tròn có nút chỉnh sửa, tên người dùng, bio ngắn và thống kê (Số bài trải nghiệm, Số địa điểm đã ghé).
     - Lưới **Huy hiệu (Badges)** dành riêng cho Khách hàng (ví dụ: *Người tiên phong*, *Thổ địa Quán ăn*, *Tín đồ Đồ uống*, *Chuyên gia Review*) phân biệt rõ huy hiệu đã mở khóa (màu sắc nổi bật) và huy hiệu chưa đạt (làm mờ kèm điều kiện mở khóa).
   - **Khi ở vai trò Thương nhân (`Merchant`):**
     - Ảnh bìa, ảnh đại diện thương hiệu, thông tin liên hệ của Thương nhân.
     - Khu vực **"Danh sách cửa hàng đang vận hành (X/3)"**: Hiển thị các thẻ tóm tắt cửa hàng thuộc sở hữu kèm trạng thái hoạt động hiện tại (`Quán đang mở` / `Đóng cửa đột xuất` / `Nghỉ lễ`) và lối tắt xem đánh giá của từng quán.
