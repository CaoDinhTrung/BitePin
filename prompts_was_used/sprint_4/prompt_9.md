# Prompt 9: Luồng kiểm duyệt chứng nhận & Thông báo Push (Go)

/go-module Xây dựng module `moderation` và `notification` trong `/backend`:

1. API dành cho role `admin`:
   - `GET /api/v1/admin/certificates?status=pending`: Lấy danh sách giấy chứng nhận (VSATTP, Michelin, Halal...) đang chờ duyệt kèm thông tin quán và hồ sơ Thương nhân.
   - `PATCH /api/v1/admin/certificates/:id/review`: Duyệt (`approved`) hoặc từ chối (`rejected` kèm lý do `reject_reason`). Khi `approved`, tự động cập nhật trạng thái xác thực hiển thị trên bản đồ cho quán đó.
2. Tích hợp Firebase Cloud Messaging (FCM) lưu `device_tokens` theo `user_id`: tự động gửi Push Notification cho Thương nhân ngay khi giấy chứng nhận được duyệt hoặc bị từ chối.
3. Chạy `go build ./...` để kiểm tra.
