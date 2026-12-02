# Hãy đóng vai trò Technical Lead, rà soát toàn bộ mã nguồn hiện có trong `/backend` và `/mobile` sau khi hoàn thành 8 prompt đầu tiên

1. Kiểm tra tính đồng bộ API Contract giữa các handler/DTO trong `backend/internal/delivery/http/` và các Retrofit `ApiService` / `DTO` trong `mobile/lib/infrastructure/`. Liệt kê rõ các endpoint hoặc trường JSON nào đang lệch hoặc còn thiếu.
2. Kiểm tra mức độ tuân thủ kiến trúc trong `.github/instructions/go-clean-arch.instructions.md` và `.github/instructions/flutter-ddd.instructions.md` (đảm bảo không có `setState`, không lặp `try/catch` ngoài `RemoteHandlerMixin`, tất cả API Go đều trả về `pkg/response.APIResponse`).
3. Dựa trên hiện trạng thực tế của codebase, tạo file `docs/next_phase_plan.md` lập kế hoạch triển khai chi tiết cho:
   - **Giai đoạn hoàn thiện MVP (Sprint 5 - 6):** Kiểm duyệt chứng nhận VSATTP/Michelin, QR Menu tại quán, Lưu quán yêu thích & Đánh giá xác thực GPS, Responsive Tablet, Bảo mật Production & Deploy Store.
   - **Giai đoạn tăng trưởng (Phase 2 - Monetization):** Gói BitePin Verified Pro, Ghim ưu tiên theo bán kính 1-2km, và Thống kê lượt xem cho Thương nhân.
