Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md` và `.github/copilot-instructions.md` (KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Auth, hỏi ý kiến duyệt trước khi thay đổi lớn).

Mục tiêu Sprint 2 — Triển khai trọn vẹn Module Auth & Realtime Email Verification:

1. Domain & Usecase:
   - Đăng ký tài khoản (`Register`) với vai trò bắt buộc là `CUSTOMER` hoặc `MERCHANT`, hash mật khẩu bằng Argon2id hoặc Bcrypt.
   - Xác thực email realtime (`SendVerificationOTP` & `VerifyEmailRealtime`): sinh mã OTP 6 số lưu trên Redis kèm TTL (ví dụ 5 phút) và chống spam gửi lại (cooldown 60s), cập nhật `is_email_verified = true` ngay khi khớp.
   - Đăng nhập (`Login`), cấp cặp `AccessToken` + `RefreshToken` (lưu hash/session trên Redis hỗ trợ Refresh Token Rotation và thu hồi token khi `Logout`).
2. Delivery HTTP & Security Middleware:
   - Endpoints: `POST /api/v1/auth/register`, `POST /api/v1/auth/verify-email`, `POST /api/v1/auth/resend-otp`, `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh`, `POST /api/v1/auth/logout`.
   - Middleware `AuthMiddleware` xác thực JWT và `RequireRole(roles...)` phân tách quyền `CUSTOMER` và `MERCHANT`.

Hãy trình bày kế hoạch triển khai các file của Module Auth và chờ tôi duyệt trước khi viết code.
