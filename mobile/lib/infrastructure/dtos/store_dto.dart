import '../../domain/entities/store_entity.dart';

class StoreDto {
  const StoreDto({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.thumbnailUrl,
  });

  factory StoreDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final category = json['category'];
    final status = json['status'];
    final lat = json['lat'] ?? json['latitude'];
    final lng = json['lng'] ?? json['longitude'];
    final address = json['address'];
    final thumbnailUrl = json['thumbnail_url'] ?? json['thumbnailUrl'];
    if (id is! String ||
        name is! String ||
        category is! String ||
        status is! String ||
        lat is! num ||
        lng is! num ||
        (address != null && address is! String) ||
        (thumbnailUrl != null && thumbnailUrl is! String)) {
      throw const FormatException('Store response is incomplete or invalid.');
    }
    return StoreDto(
      id: id,
      name: name,
      category: category,
      status: status,
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      address: address as String? ?? '',
      thumbnailUrl: thumbnailUrl as String? ?? '',
    );
  }

  final String id;
  final String name;
  final String category;
  final String status;
  final double latitude;
  final double longitude;
  final String address;
  final String thumbnailUrl;

  Store toDomain() => Store(
    id: id,
    name: name,
    category: StoreCategory.fromApi(category),
    status: StoreAvailability.fromApi(status),
    latitude: latitude,
    longitude: longitude,
    address: address,
    thumbnailUrl: thumbnailUrl,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'category': category,
    'status': status,
    'lat': latitude,
    'lng': longitude,
    'address': address,
    'thumbnail_url': thumbnailUrl,
  };
}
