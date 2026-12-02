# Prompt 3: Database Schema & Auth + KYC Onboarding (Go)

/go-module Thực hiện Database Migrations và module Auth + Merchant KYC trong `/backend`:

1. Tạo file SQL migration trong `backend/migrations/000001_init_schema.up.sql` (kèm file `.down.sql`) với PostGIS extension gồm các bảng:
   - `users` (id, role: merchant/customer/admin, email, phone_encrypted, auth_provider, is_kyc_completed, created_at).
   - `merchant_profiles` (user_id, full_name, gender, birth_year, permanent_address_encrypted, created_at).
   - `stores` (id, merchant_id, name, category, address_before_merger, address_after_merger, location GEOGRAPHY(POINT, 4326) kèm GIST index, phone, video_url, is_open, created_at).
   - `menu_items` (id, store_id, name, price, description, image_url, duration_minutes cho dịch vụ spa/nail/barber).
   - `certificates` (id, store_id, type: vsattp/michelin/halal/other, file_url, status: pending/approved/rejected).
2. Xây dựng module `auth`: Đăng ký/Đăng nhập qua Gmail (Google OAuth), Facebook, và Số điện thoại (OTP có Rate Limit bằng Redis tối đa 3 lần/15 phút). Cấp JWT RS256 (Access 15p) + Refresh Token Rotation lưu trong Redis.
3. Xây dựng API `POST /api/v1/merchant/kyc` để Thương nhân nộp thông tin cá nhân bắt buộc (mã hóa SĐT và địa chỉ thường trú bằng `pkg/crypto`) và cập nhật `is_kyc_completed = true`.
4. Chạy `go build ./...` để xác nhận không lỗi.
