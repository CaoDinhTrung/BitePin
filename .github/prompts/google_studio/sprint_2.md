Tiếp tục sử dụng chính xác bảng màu, typography, Light/Dark Mode và các component (`AppTextFormField`, `AppButton`, `AnimatedPillSwitch`, `AppSnackbar`) đã thiết lập ở UI Sprint 1.

Hãy thiết kế và lập trình giao diện tương tác hoàn chỉnh cho **Module Xác thực (`pages/auth/`)** của BitePin gồm 3 màn hình có thể bấm chuyển qua lại trực tiếp:

1. **Màn hình Đăng nhập (`LoginPage`):**
   - Logo BitePin tối giản, tiêu đề chào mừng.
   - Form nhập Email và Mật khẩu (`AppTextFormField`), nút "Quên mật khẩu?", nút "Đăng nhập" (`AppButton`), thông báo lỗi mẫu khi nhập sai định dạng và liên kết chuyển sang Đăng ký.

2. **Màn hình Đăng ký (`RegisterPage`):**
   - Bộ chọn vai trò nổi bật ở đầu form sử dụng `AnimatedPillSwitch` cho phép người dùng chọn 1 trong 2 vai trò:
     - **Khách hàng (Customer):** Tìm quán qua bản đồ, chia sẻ trải nghiệm & nhận huy hiệu.
     - **Thương nhân (Merchant):** Đăng tải tối đa 3 cửa hàng, bật/tắt trạng thái mở cửa tức thì.
   - Khi chuyển đổi qua lại giữa 2 vai trò, hiển thị thẻ mô tả ngắn quyền lợi tương ứng ngay bên dưới.
   - Các trường nhập: Họ và tên, Email, Mật khẩu, Xác nhận mật khẩu và nút "Tiếp tục xác thực Email".

3. **Màn hình Xác thực Email Realtime (`VerifyEmailPage`):**
   - Hiển thị địa chỉ email vừa đăng ký, 6 ô nhập mã OTP kích thước lớn, tự động focus ô tiếp theo khi nhập số.
   - Bộ đếm ngược thời gian thực (`Gửi lại mã sau 00:59`) chuyển thành nút bấm "Gửi lại mã OTP" khi hết giờ.
   - Nút mô phỏng trạng thái "Xác thực thành công" hiển thị `AppSnackbar` Success trước khi vào ứng dụng.
