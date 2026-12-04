enum StoreCategory {
  food('FOOD', 'Quán ăn'),
  drink('DRINK', 'Đồ uống'),
  spa('SPA', 'Spa'),
  barber('BARBER', 'Barber'),
  nail('NAIL', 'Nail');

  const StoreCategory(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static StoreCategory fromApi(String value) => StoreCategory.values.firstWhere(
    (category) => category.apiValue == value.toUpperCase(),
    orElse: () => throw FormatException('Unknown store category: $value'),
  );
}

enum StoreAvailability {
  open('OPEN', 'Quán đang mở'),
  temporary('TEMP_CLOSED', 'Đóng cửa đột xuất'),
  holiday('HOLIDAY', 'Nghỉ lễ');

  const StoreAvailability(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static StoreAvailability fromApi(String value) =>
      StoreAvailability.values.firstWhere(
        (status) => status.apiValue == value.toUpperCase(),
        orElse: () => throw FormatException('Unknown store status: $value'),
      );
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.thumbnailUrl,
  });

  final String id;
  final String name;
  final StoreCategory category;
  final StoreAvailability status;
  final double latitude;
  final double longitude;
  final String address;
  final String thumbnailUrl;

  Store copyWith({
    String? name,
    StoreCategory? category,
    StoreAvailability? status,
    double? latitude,
    double? longitude,
    String? address,
    String? thumbnailUrl,
  }) => Store(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    status: status ?? this.status,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    address: address ?? this.address,
    thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
  );
}
