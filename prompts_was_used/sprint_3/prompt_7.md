# Prompt 7: API Tìm kiếm Không gian PostGIS & Chi tiết Quán (Go)

/go-module Xây dựng module `discovery` cho Khách hàng trong `/backend`:

1. API `GET /api/v1/stores/nearby`: Nhận `lat`, `lng`, `radius_km` (validate chỉ nhận: `1`, `2`, `4`, `6`, `8`, `10`), tùy chọn `category`, `has_vsattp`, `has_michelin`. Dùng PostGIS `ST_DWithin` với `GIST` index để truy vấn nhanh và trả về khoảng cách thực tế (`distance_meters`).
2. Cache kết quả truy vấn theo tọa độ làm tròn + bán kính trong Redis (TTL 60 giây) và áp dụng Rate Limiting chống cào dữ liệu.
3. API `GET /api/v1/stores/:id`: Trả về chi tiết quán, toàn bộ menu/dịch vụ, ảnh/video, danh sách giấy chứng nhận đã duyệt, và thông tin định danh công khai của Thương nhân (Họ tên, năm sinh, giới tính) để tạo sự an tâm cho Khách hàng.
4. Chạy `go build ./...` để kiểm tra.
