Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md` và `.github/copilot-instructions.md` (KHÔNG tạo file test, chỉ tập trung vào Module Media, Khám phá và Hồ sơ, hỏi ý kiến duyệt trước khi thay đổi lớn).

Mục tiêu Sprint 4 — Hoàn thiện luồng Media, Khám phá (Discovery) và Hồ sơ (Profile):

1. Infrastructure Media Storage:
   - Tích hợp **Cloudflare R2** (`internal/infrastructure/storage/r2`) cấp Presigned Upload URL hoặc upload trực tiếp hình ảnh (kiểm tra định dạng `image/jpeg`, `image/png`, `image/webp` và giới hạn dung lượng).
   - Tích hợp **Cloudinary** (`internal/infrastructure/storage/cloudinary`) xử lý upload/cấp chữ ký upload video trải nghiệm.
2. Module Khám phá (`Discovery`):
   - Cho phép `CUSTOMER` đăng tải bài viết trải nghiệm gắn với một cửa hàng (`FOOD`, `DRINK`, `SPA`, `BARBER`, `NAIL`) kèm ảnh (R2) hoặc video (Cloudinary).
   - Cho phép cả `CUSTOMER` và `MERCHANT` xem bảng tin Khám phá (phân trang cursor/page, lọc theo danh mục hoặc theo `store_id` để Merchant xem đánh giá về quán của mình và quán khác).
3. Module Hồ sơ (`Profile`) & `Badges`:
   - `CUSTOMER`: xem/cập nhật ảnh đại diện, ảnh bìa (R2) và danh sách `badges` cá nhân (tự động cấp badge khởi đầu hoặc khi đạt mốc bài viết trải nghiệm).
   - `MERCHANT`: xem/cập nhật thông tin cá nhân kèm danh sách tối đa 3 cửa hàng thuộc sở hữu.

Trình bày kế hoạch file và endpoints của Sprint 4 để tôi duyệt trước khi viết code.
