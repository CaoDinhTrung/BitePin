Đọc kỹ và tuân thủ tuyệt đối toàn bộ quy tắc trong `AGENTS.md` và `.github/copilot-instructions.md` (KHÔNG tạo bất kỳ file test nào, tối ưu tokens, không viết code thừa).

Mục tiêu Sprint 1 (Chỉ tập trung vào Module Hạ tầng Core & Database Schema, không viết logic nghiệp vụ các module khác):

1. Khởi tạo cấu trúc thư mục Clean Architecture chuẩn cho BitePin (`cmd/api`, `internal/domain`, `internal/usecase`, `internal/repository/postgres`, `internal/repository/redis`, `internal/infrastructure`, `internal/delivery/http`, `migrations`).
2. Tạo `.env` và `.env.example` chứa đầy đủ cấu hình cho Server, PostgreSQL (PostGIS), Redis, JWT, SMTP, Cloudflare R2 (images) và Cloudinary (videos).
3. Thiết kế bộ SQL migrations (`000001_init_schema.up.sql` và `.down.sql`) hỗ trợ mở rộng quốc tế (`country_code`, `locale`) và tối ưu cho Mapbox marker:
   - Bảng `users`: id (UUID), email, password_hash, full_name, role (`CUSTOMER` | `MERCHANT`), avatar_url, cover_url, is_email_verified, created_at, updated_at.
   - Bảng `stores`: id (UUID), merchant_id (FK users), name, category (`FOOD` | `DRINK` | `SPA` | `BARBER` | `NAIL`), status (`OPEN` | `TEMP_CLOSED` | `HOLIDAY`), address, country_code, location (`GEOGRAPHY(Point, 4326)` có GIST index), thumbnail_url, created_at, updated_at.
   - Bảng `discovery_posts`: id (UUID), author_id (FK users), store_id (FK stores), content, media_type (`IMAGE` | `VIDEO`), media_urls (JSONB - phân tách R2 images & Cloudinary video), rating, created_at.
   - Bảng `badges` và `user_badges` dành riêng cho Customer.
4. Viết tầng kết nối PostgreSQL (`pgxpool`), Redis client, HTTP Router nền tảng kèm Security Middlewares (CORS, Security Headers, Recovery, Rate Limiter) và chuẩn Response JSON thống nhất.

LƯU Ý QUAN TRỌNG: Đây là cập nhật khởi tạo kiến trúc và database schema lớn — hãy trình bày tóm tắt thiết kế thư mục + schema và HỎI Ý KIẾN DUYỆT CỦA TÔI trước khi tạo file.
