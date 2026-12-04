Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/instructions/flutter/copilot-instructions.md` và skill `.github/skills/flutter/bitepin-ddd-module/SKILL.md` (KHÔNG dùng `setState`, KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào thay biểu tượng location bằng logo BitePin).

Mục tiêu — Thay icon location hiện có trong giao diện bằng `assets/logos/logo_bitepin.png`:

1. Khảo sát:
   - Tìm đúng widget đang hiển thị icon location và xác định đó là icon ứng dụng hay marker/điều khiển bản đồ.
   - Kiểm tra asset `assets/logos/logo_bitepin.png`, cấu hình assets trong `mobile/pubspec.yaml`, kích thước, vùng trong suốt và tỉ lệ logo.
   - Chỉ thay biểu tượng location được yêu cầu; giữ nguyên điều hướng, tương tác và các marker Mapbox có ý nghĩa vị trí.
2. Presentation:
   - Dùng asset qua `Image.asset` với kích thước, căn chỉnh và khoảng đệm phù hợp với layout hiện tại.
   - Nếu cần nền, viền hoặc bo góc để logo dễ nhận diện trên cả Light/Dark mode, dùng token/widget sẵn có của BitePin.
   - Không dùng `setState`, không thêm dependency, không tạo bản sao asset hoặc thay đổi Design System ngoài phạm vi cần thiết.
3. Kiểm tra:
   - Rà soát không còn tham chiếu icon cũ tại đúng vị trí đã thay, xác nhận asset đã được khai báo và không phát sinh file test.
   - Không sửa các biểu tượng location khác trong Mapbox nếu chúng đang chỉ vị trí địa lý hoặc là custom marker của cửa hàng.

Liệt kê file dự kiến và mô tả vị trí icon sẽ thay trước khi sửa. Nếu cần thay đổi ngoài widget/asset khai báo hiện có, trình bày kế hoạch và chờ tôi duyệt trước.
