import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/customer_map_store.dart';

part 'customer_map_dto.g.dart';

@JsonSerializable()
class CustomerMapNearbyStoreDto {
  const CustomerMapNearbyStoreDto({
    required this.id,
    required this.name,
    required this.category,
    this.addressBeforeMerger = '',
    this.addressAfterMerger = '',
    required this.latitude,
    required this.longitude,
    this.phone = '',
    this.videoUrl = '',
    required this.isOpen,
    required this.distanceMeters,
    required this.createdAt,
    this.hasVsattp = false,
    this.hasMichelin = false,
  });

  final String id;
  final String name;
  final String category;
  @JsonKey(name: 'address_before_merger')
  final String addressBeforeMerger;
  @JsonKey(name: 'address_after_merger')
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String phone;
  @JsonKey(name: 'video_url')
  final String videoUrl;
  @JsonKey(name: 'is_open')
  final bool isOpen;
  @JsonKey(name: 'distance_meters')
  final double distanceMeters;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'has_vsattp')
  final bool hasVsattp;
  @JsonKey(name: 'has_michelin')
  final bool hasMichelin;

  factory CustomerMapNearbyStoreDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapNearbyStoreDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapNearbyStoreDtoToJson(this);

  CustomerMapStoreSummary toDomain() => CustomerMapStoreSummary(
    id: id,
    name: name,
    category: category,
    addressBeforeMerger: addressBeforeMerger,
    addressAfterMerger: addressAfterMerger,
    latitude: latitude,
    longitude: longitude,
    phone: phone,
    videoUrl: videoUrl,
    isOpen: isOpen,
    distanceMeters: distanceMeters,
    createdAt: createdAt,
    hasVsattp: hasVsattp,
    hasMichelin: hasMichelin,
  );
}

@JsonSerializable()
class CustomerMapMenuItemDto {
  const CustomerMapMenuItemDto({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.imageUrl,
    this.durationMinutes,
  });

  final String id;
  final String name;
  final double price;
  final String? description;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'duration_minutes')
  final int? durationMinutes;

  factory CustomerMapMenuItemDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapMenuItemDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapMenuItemDtoToJson(this);

  CustomerMapMenuItem toDomain() => CustomerMapMenuItem(
    id: id,
    name: name,
    price: price,
    description: description,
    imageUrl: imageUrl,
    durationMinutes: durationMinutes,
  );
}

@JsonSerializable()
class CustomerMapCertificateDto {
  const CustomerMapCertificateDto({
    required this.id,
    required this.type,
    required this.fileUrl,
  });

  final String id;
  final String type;
  @JsonKey(name: 'file_url')
  final String fileUrl;

  factory CustomerMapCertificateDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapCertificateDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapCertificateDtoToJson(this);

  CustomerMapCertificate toDomain() =>
      CustomerMapCertificate(id: id, type: type, fileUrl: fileUrl);
}

@JsonSerializable()
class CustomerMapStorePhotoDto {
  const CustomerMapStorePhotoDto({required this.id, required this.imageUrl});

  final String id;
  @JsonKey(name: 'image_url')
  final String imageUrl;

  factory CustomerMapStorePhotoDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapStorePhotoDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapStorePhotoDtoToJson(this);

  CustomerMapStorePhoto toDomain() =>
      CustomerMapStorePhoto(id: id, imageUrl: imageUrl);
}

@JsonSerializable()
class CustomerMapMerchantPublicDto {
  const CustomerMapMerchantPublicDto({
    required this.fullName,
    required this.birthYear,
    required this.gender,
  });

  @JsonKey(name: 'full_name')
  final String fullName;
  @JsonKey(name: 'birth_year')
  final int birthYear;
  final String gender;

  factory CustomerMapMerchantPublicDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapMerchantPublicDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapMerchantPublicDtoToJson(this);

  CustomerMapMerchantPublic toDomain() => CustomerMapMerchantPublic(
    fullName: fullName,
    birthYear: birthYear,
    gender: gender,
  );
}

@JsonSerializable(explicitToJson: true)
class CustomerMapStoreDetailDto {
  const CustomerMapStoreDetailDto({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.category,
    this.addressBeforeMerger = '',
    this.addressAfterMerger = '',
    required this.latitude,
    required this.longitude,
    this.phone = '',
    this.videoUrl = '',
    required this.isOpen,
    required this.createdAt,
    this.menuItems = const [],
    this.photos = const [],
    this.certificates = const [],
    required this.merchant,
  });

  final String id;
  @JsonKey(name: 'merchant_id')
  final String merchantId;
  final String name;
  final String category;
  @JsonKey(name: 'address_before_merger')
  final String addressBeforeMerger;
  @JsonKey(name: 'address_after_merger')
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String phone;
  @JsonKey(name: 'video_url')
  final String videoUrl;
  @JsonKey(name: 'is_open')
  final bool isOpen;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'menu_items')
  final List<CustomerMapMenuItemDto> menuItems;
  final List<CustomerMapStorePhotoDto> photos;
  final List<CustomerMapCertificateDto> certificates;
  final CustomerMapMerchantPublicDto merchant;

  factory CustomerMapStoreDetailDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerMapStoreDetailDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerMapStoreDetailDtoToJson(this);

  CustomerMapStoreDetail toDomain() => CustomerMapStoreDetail(
    id: id,
    merchantId: merchantId,
    name: name,
    category: category,
    addressBeforeMerger: addressBeforeMerger,
    addressAfterMerger: addressAfterMerger,
    latitude: latitude,
    longitude: longitude,
    phone: phone,
    videoUrl: videoUrl,
    isOpen: isOpen,
    createdAt: createdAt,
    menuItems: menuItems.map((item) => item.toDomain()).toList(),
    photos: photos.map((item) => item.toDomain()).toList(),
    certificates: certificates.map((item) => item.toDomain()).toList(),
    merchant: merchant.toDomain(),
  );
}
