# Prompt 11: Tối ưu Responsive Tablet & Trải nghiệm Mapbox nâng cao (Flutter)

Tối ưu hóa giao diện và hiệu năng cho `/mobile` trên cả điện thoại và máy tính bảng (Tablet), tuân thủ `.github/instructions/flutter-ddd.instructions.md` (KHÔNG dùng `setState`):

1. Tạo `ResponsiveLayoutBuilder` trong `mobile/lib/presentation/core/`:
   - Trên màn hình **Mobile (`< 600dp`)**: Giữ nguyên bản đồ toàn màn hình kèm `DraggableScrollableSheet` trượt từ dưới lên.
   - Trên màn hình **Tablet (`>= 600dp`)**: Chuyển sang giao diện chia đôi màn hình (Split-View) — bên trái là danh sách quán lọc theo bán kính hiện tại, bên phải là bản đồ Mapbox; khi chọn quán trên list hoặc marker sẽ đồng bộ highlight cả hai bên.
2. Tối ưu hiển thị ảnh bằng `cached_network_image` với placeholder khung xương (shimmer) và xử lý trình phát video ngắn (tối đa 1 video/quán) mượt mà, tự động tạm dừng khi đóng Bottom Sheet.
3. Cấu hình Deep Linking (`app_links`) để khi Khách hàng quét mã QR của quán sẽ mở thẳng ứng dụng BitePin và bay tới vị trí quán đó trên bản đồ.
