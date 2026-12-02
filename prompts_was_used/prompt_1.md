# Prompt 1: Khởi tạo Core nền tảng cho Go Back-end (/backend)

Hãy khởi tạo toàn bộ tầng Core nền tảng và hạ tầng Docker cho `/backend`, tuân thủ nghiêm ngặt `.github/instructions/go-clean-arch.instructions.md` và `.github/instructions/docker-db.instructions.md` (KHÔNG tạo file `*_test.go`):

1. Cài đặt các package cần thiết trong `backend/go.mod` (`pgx/v5`, `go-redis/v9`, `golang-jwt/jwt/v5`, `go-playground/validator/v10`, `godotenv` hoặc `envconfig`).
2. `backend/pkg/apperror/apperror.go`: Tạo struct `AppError` (gồm `Code`, `Message`, `HTTPStatus`, `Err`) và các hàm khởi tạo lỗi dùng chung (`NewBadRequest`, `NewUnauthorized`, `NewForbidden`, `NewNotFound`, `NewConflict`, `NewInternal`, `NewTooManyRequests`).
3. `backend/pkg/response/response.go`: Tạo struct `APIResponse` chuẩn duy nhất (`Success`, `Code`, `Message`, `Data`, `Meta`, `Error`) cùng các hàm helper `WriteSuccess`, `WriteCreated`, `WritePaginated`, `WriteError` (tự động map từ `apperror.AppError`).
4. `backend/pkg/crypto/aes.go`: Viết service mã hóa/giải mã AES-256-GCM (`Encrypt`, `Decrypt`) để bảo vệ dữ liệu nhạy cảm của Merchant (SĐT, địa chỉ thường trú).
5. `backend/pkg/validator/validator.go`: Wrapper dùng chung cho `go-playground/validator` trả về map lỗi thân thiện.
6. `backend/internal/delivery/http/middleware/`: Tạo các middleware dùng chung gồm `Recovery`, `CORS`, `RequestLogger`, và khung `AuthMiddleware` (JWT RS256 + kiểm tra Role).
7. `backend/Dockerfile` (multi-stage build, non-root user) và `docker-compose.yml` ở thư mục gốc gồm: Go API, PostgreSQL (`postgis/postgis:16-3.4-alpine`), Redis, và file `.env.example`.

Sau khi tạo xong, chạy `go mod tidy` và `go build ./...` trong `/backend` để xác nhận không có lỗi biên dịch.
