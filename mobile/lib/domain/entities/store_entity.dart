enum StoreCategory {
  food('Quán ăn'),
  drink('Đồ uống'),
  spa('Spa'),
  barber('Barber'),
  nail('Nail');

  const StoreCategory(this.label);
  final String label;
}

enum StoreAvailability {
  open('Quán đang mở'),
  temporary('Đóng cửa đột xuất'),
  holiday('Nghỉ lễ');

  const StoreAvailability(this.label);
  final String label;
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.image,
    this.isOwned = false,
  });
  final String id;
  final String name;
  final StoreCategory category;
  final String address;
  final double latitude;
  final double longitude;
  final StoreAvailability status;
  final String image;
  final bool isOwned;
  Store copyWith({
    String? name,
    StoreCategory? category,
    String? address,
    double? latitude,
    double? longitude,
    StoreAvailability? status,
  }) => Store(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    address: address ?? this.address,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    status: status ?? this.status,
    image: image,
    isOwned: isOwned,
  );
}
