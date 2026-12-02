# Prompt 13: Đóng gói phát hành Google Play & App Store (Flutter Release)

Chuẩn bị toàn bộ cấu hình phát hành Production cho `/mobile` (Android & iOS):

1. Cấu hình `flutter_launcher_icons` và `flutter_native_splash` sử dụng logo BitePin (tông đỏ `#E22A28` trên nền trắng/tối đồng bộ Light/Dark mode).
2. Kiểm tra và khai báo đầy đủ mô tả quyền truy cập thân thiện bằng tiếng Việt trong `AndroidManifest.xml` (Android) và `Info.plist` (iOS) cho: Vị trí GPS (`ACCESS_FINE_LOCATION` / `NSLocationWhenInUseUsageDescription`), Camera & Thư viện ảnh/video (để Merchant chụp ảnh quán, menu và giấy chứng nhận VSATTP).
3. Tách cấu hình môi trường `--dart-define` hoặc `.env.prod` cho bản build Production, bật ProGuard/R8 thu gọn mã nguồn Android và kiểm tra lệnh `flutter analyze` không còn cảnh báo.
