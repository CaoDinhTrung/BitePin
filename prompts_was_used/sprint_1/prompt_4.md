# Prompt 4: Màn hình Auth & Luồng Onboarding Merchant (Flutter)

/flutter-feature Xây dựng tính năng `auth` và `merchant_kyc` trong `/mobile` (khớp với API vừa tạo ở `/backend`):

1. Màn hình Chọn vai trò (Khách hàng / Thương nhân) và Đăng ký/Đăng nhập hỗ trợ 3 kênh: Gmail, Facebook, Số điện thoại (OTP).
2. Lưu Access/Refresh Token an toàn và gắn tự động vào `Dio` interceptor.
3. Nếu user là `merchant` và `is_kyc_completed == false`, bắt buộc điều hướng sang màn hình **Merchant KYC Onboarding** (nhập Họ tên, Giới tính, Năm sinh, Địa chỉ thường trú) trước khi cho phép vào Dashboard.
4. Dùng `ValueNotifier` cho các trường form/toggle và `Bloc/Cubit` cho luồng gọi API (tuyệt đối không dùng `setState`). Chạy `dart run build_runner build --delete-conflicting-outputs`.
