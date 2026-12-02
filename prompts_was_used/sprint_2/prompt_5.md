# Prompt 5: CRUD Cơ sở, Menu, Chứng nhận & Presigned URL (Go)

/go-module Xây dựng module `store` và `media` trong `/backend`:

1. `pkg/storage/`: Tích hợp Cloudflare R2 (`aws-sdk-go-v2`) sinh Presigned URL cho upload ảnh quán/menu/giấy chứng nhận, và Cloudinary (`cloudinary-go`) sinh signed upload params cho video (tự động nén 720p, tối đa 60s).
2. Module `store` (chỉ role `merchant` đã hoàn tất KYC mới được gọi):
   - CRUD cơ sở kinh doanh (`stores`). **Bắt buộc kiểm tra ở tầng UseCase:** mỗi Merchant chỉ được tạo tối đa **3 cơ sở** (vượt quá trả về `apperror.NewForbidden`).
   - Lưu đầy đủ địa chỉ trước/sau sáp nhập, tọa độ (lat/lng), loại hình (quán ăn, xe đẩy vỉa hè, spa, barber, nail...), tối đa **1 video/cơ sở**, và danh sách `menu_items`, `certificates`.
   - API bật/tắt nhanh trạng thái `is_open` của quán.
3. Chạy `go build ./...` để kiểm tra.
