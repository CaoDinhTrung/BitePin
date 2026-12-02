# Prompt 10: QR Menu, Lưu quán yêu thích & Đánh giá xác thực GPS (Go + Flutter)

Triển khai đồng bộ 3 tính năng tăng trưởng cho cả `/backend` và `/mobile` (tuân thủ nghiêm ngặt `.github/instructions/`, KHÔNG tạo file test):

1. **QR Menu & Deep Link:**
   - `/backend`: Tạo API public `GET /api/v1/public/stores/:id/qr-profile` trả về thông tin quán, menu/dịch vụ và huy hiệu chứng nhận để mở qua mã QR hoặc link chia sẻ.
   - `/mobile`: Thêm màn hình tạo & tải/in mã QR Menu (`qr_flutter`) ngay trong trang quản lý cơ sở của Thương nhân.
2. **Lưu quán yêu thích (Bookmark):**
   - `/backend`: Tạo bảng `store_bookmarks` (migration `000002_engagement.up.sql`) và API `POST/DELETE /api/v1/stores/:id/bookmark`, `GET /api/v1/customer/bookmarks`.
   - `/mobile`: Thêm nút Tim/Lưu trên Bottom Sheet bản đồ và tab "Quán đã lưu" của Khách hàng.
3. **Đánh giá xác thực bằng GPS (Geofencing Review):**
   - `/backend`: Tạo bảng `store_reviews` và API `POST /api/v1/stores/:id/reviews` nhận `rating` (1-5), `comment`, `user_lat`, `user_lng`. Dùng PostGIS `ST_DWithin` kiểm tra tọa độ thực tế của Khách hàng bắt buộc nằm trong bán kính **100m** quanh quán mới cho phép gửi đánh giá.
   - `/mobile`: Xây dựng UI hiển thị điểm đánh giá trung bình và form gửi đánh giá tự động đính kèm tọa độ GPS hiện tại.
