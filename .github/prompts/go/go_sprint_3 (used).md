Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md` và `.github/copilot-instructions.md` (KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Store & Mapbox Geo-Search, hỏi ý kiến duyệt trước khi thay đổi lớn).

Mục tiêu Sprint 3 — Triển khai nghiệp vụ Cửa hàng và truy vấn tọa độ Mapbox:

1. Nghiệp vụ Merchant (Role `MERCHANT`):
   - Tạo cửa hàng mới (`CreateStore`): kiểm tra nghiêm ngặt quy tắc mỗi Merchant chỉ được tạo **tối đa 3 cửa hàng** (nếu đã đủ 3, trả về lỗi nghiệp vụ rõ ràng).
   - Lấy danh sách cửa hàng của chính Merchant (`GetMyStores`) và cập nhật thông tin cửa hàng (`UpdateStore` — kiểm tra chặt quyền sở hữu `merchant_id`).
   - Chuyển đổi trạng thái vận hành nhanh (`UpdateStoreStatus`): chỉ nhận 3 giá trị `OPEN` (Quán đang mở), `TEMP_CLOSED` (Đóng cửa đột xuất), `HOLIDAY` (Nghỉ lễ), đồng thời invalidate cache bản đồ liên quan trên Redis.
2. Nghiệp vụ Bản đồ Mapbox (Customer & Public):
   - API tìm kiếm cửa hàng theo vùng nhìn bản đồ (`bounding box`: `min_lng, min_lat, max_lng, max_lat`) hoặc bán kính (`lat, lng, radius_km`) kết hợp lọc theo danh mục (`FOOD`, `DRINK`, `SPA`, `BARBER`, `NAIL`).
   - Trả về payload siêu nhẹ tối ưu cho việc render **Mapbox Markers** (`id`, `name`, `category`, `status`, `lat`, `lng`, `thumbnail_url`) và endpoint chi tiết 1 cửa hàng (`GET /api/v1/stores/:id`).

Hãy liệt kê danh sách file và cấu trúc API của Module Store trước khi triển khai để tôi duyệt.
