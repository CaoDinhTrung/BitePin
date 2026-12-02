# Prompt 8: Bản đồ Mapbox Khách hàng, Zoom & Bottom Sheet (Flutter)

/flutter-feature Xây dựng tính năng `customer_map` trong `/mobile`:

1. Màn hình chính tích hợp `mapbox_maps_flutter` hiển thị vị trí GPS hiện tại của Khách hàng và các cơ sở xung quanh bằng **Custom Marker** phân biệt theo loại hình quán + huy hiệu xác thực (có gom cụm Marker Clustering khi zoom xa).
2. Thanh chip lọc nhanh bán kính ở phía trên (`<1km`, `2km`, `4km`, `6km`, `8km`, `10km`) kèm vẽ vòng tròn vùng quét trên Mapbox, và nút gạt nhanh **"Chỉ hiện quán có VSATTP / Michelin"**.
3. Khi chạm vào một Marker: Mapbox tự động `flyTo` zoom mượt vào tọa độ quán và trượt `DraggableScrollableSheet` từ dưới lên hiển thị: ảnh/video quán, địa chỉ trước/sau sáp nhập, huy hiệu chứng nhận, menu/dịch vụ, hồ sơ Thương nhân, cùng nút 1 chạm **Gọi điện** và **Chỉ đường**.
4. Dùng `ValueNotifier` cho các chip lọc và trạng thái marker đang chọn (KHÔNG dùng `setState`). Chạy `dart run build_runner build --delete-conflicting-outputs`.
