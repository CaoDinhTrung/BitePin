# Prompt 6: Giao diện Quản lý Quán cho Thương nhân (Flutter)

/flutter-feature Xây dựng tính năng `merchant_store` trong `/mobile` (tối ưu giao diện Responsive cho cả Mobile và Tablet):

1. Màn hình Dashboard Thương nhân: hiển thị danh sách cơ sở hiện có kèm bộ đếm `X/3`, nút gạt bật/tắt trạng thái "Đang mở cửa" tức thì, và nút thêm mới (tự động ẩn/khóa khi đạt 3/3).
2. Form Tạo/Chỉnh sửa cơ sở:
   - Nhập tên, chọn ngành hàng, nhập địa chỉ trước và sau sáp nhập.
   - Tích hợp Mapbox picker cho phép kéo thả ghim để chọn chính xác vĩ độ/kinh độ.
   - Quản lý danh sách món ăn/đồ uống/dịch vụ (kèm thời lượng nếu là spa/barber/nail).
   - Chọn nhiều ảnh và **tối đa 1 video** để upload trực tiếp qua Presigned URL; tải lên ảnh giấy chứng nhận VSATTP/Michelin/Halal.
3. Chạy `dart run build_runner build --delete-conflicting-outputs`
