Đọc kỹ và tuân thủ tuyệt đối `AGENTS.md`, `.github/copilot-instructions.md` và skill `bitepin-ddd-module` (KHÔNG dùng `setState`, KHÔNG tạo file test, chỉ tập trung DUY NHẤT vào Module Discovery và Profile).

Mục tiêu Sprint 4 — Triển khai Khám phá và Hồ sơ cho cả Customer & Merchant:

1. `Domain`:
   - `entities/discovery_post_entity.dart` (`class DiscoveryPost`), `entities/badge_entity.dart` (`class Badge`), `entities/profile_entity.dart` (`class Profile`).
   - `value_objects/`: `PostContent`, `MediaAttachment` (phân biệt ảnh Cloudflare R2 và video Cloudinary).
   - `abs_repositories/i_discovery_repository.dart` và `i_profile_repository.dart` (trả về `Either<Failure, ...>`).
2. `Infrastructure`:
   - DTOs, `DiscoveryApiService`, `ProfileApiService` (Retrofit), Remote DataSources, Repository Implementations (bao gồm luồng upload ảnh lên Cloudflare R2 và video lên Cloudinary), đăng ký vào `GetIt`.
3. `Application`:
   - `DiscoveryBloc`: tải bảng tin Khám phá (phân trang, lọc theo danh mục hoặc theo cửa hàng) và đăng bài trải nghiệm mới cho Customer.
   - `ProfileCubit`: tải và cập nhật hồ sơ, ảnh đại diện, ảnh bìa, badges (cho Customer) và danh sách cửa hàng (cho Merchant).
4. `Presentation`:
   - `pages/discovery/`: Bảng tin **Khám phá** dùng chung cho Customer (xem + đăng bài trải nghiệm ảnh/video) và Merchant (xem đánh giá của khách hàng về quán của mình và các quán khác), dùng `ValueNotifier` cho bộ lọc và trình phát preview, tuyệt đối không dùng `setState`.
   - `pages/profile/`: Màn hình **Hồ sơ** thích ứng theo vai trò: hiển thị ảnh bìa, avatar, lưới **Badges** nếu là `Customer`; hiển thị thông tin cá nhân và thẻ tóm tắt các cửa hàng đã đăng nếu là `Merchant`.

Trình bày kế hoạch chi tiết các file của Sprint 4 để tôi duyệt trước khi viết code.
