# Prompt 12: Siết chặt Bảo mật & Hạ tầng Production Docker (Go + DevOps)

Hoàn thiện cấu hình bảo mật và triển khai Production cho `/backend` và thư mục gốc, tuân thủ `.github/instructions/docker-db.instructions.md`:

1. Kiểm tra lại toàn bộ truy vấn database: đảm bảo mọi dữ liệu nhạy cảm của Merchant (SĐT, địa chỉ thường trú) đều đi qua `pkg/crypto` (AES-256-GCM) và không bao giờ lộ ra trong log hoặc API public của Khách hàng.
2. Bổ sung Middleware bảo mật trong `backend/internal/delivery/http/middleware/`: thêm Security Headers (`X-Content-Type-Options`, `X-Frame-Options`, `Strict-Transport-Security`), giới hạn kích thước request body (`MaxBytesReader`), và siết Rate Limit cho các API public.
3. Tạo file `docker-compose.prod.yml` và `nginx/nginx.conf`:
   - Cô lập hoàn toàn PostgreSQL và Redis trong mạng nội bộ `private_net` (không mở port ra ngoài host).
   - Cấu hình Nginx Reverse Proxy hỗ trợ SSL/TLS, nén Gzip và forward IP thực (`X-Real-IP`) cho Rate Limiter của Go.
   - Tạo script `scripts/backup_db.sh` tự động sao lưu PostgreSQL hàng ngày.
