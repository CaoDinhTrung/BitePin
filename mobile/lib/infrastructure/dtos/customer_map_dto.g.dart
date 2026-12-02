// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_map_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerMapNearbyStoreDto _$CustomerMapNearbyStoreDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapNearbyStoreDto(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  addressBeforeMerger: json['address_before_merger'] as String? ?? '',
  addressAfterMerger: json['address_after_merger'] as String? ?? '',
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  phone: json['phone'] as String? ?? '',
  videoUrl: json['video_url'] as String? ?? '',
  isOpen: json['is_open'] as bool,
  distanceMeters: (json['distance_meters'] as num).toDouble(),
  createdAt: DateTime.parse(json['created_at'] as String),
  hasVsattp: json['has_vsattp'] as bool? ?? false,
  hasMichelin: json['has_michelin'] as bool? ?? false,
);

Map<String, dynamic> _$CustomerMapNearbyStoreDtoToJson(
  CustomerMapNearbyStoreDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': instance.category,
  'address_before_merger': instance.addressBeforeMerger,
  'address_after_merger': instance.addressAfterMerger,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'phone': instance.phone,
  'video_url': instance.videoUrl,
  'is_open': instance.isOpen,
  'distance_meters': instance.distanceMeters,
  'created_at': instance.createdAt.toIso8601String(),
  'has_vsattp': instance.hasVsattp,
  'has_michelin': instance.hasMichelin,
};

CustomerMapMenuItemDto _$CustomerMapMenuItemDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapMenuItemDto(
  id: json['id'] as String,
  name: json['name'] as String,
  price: (json['price'] as num).toDouble(),
  description: json['description'] as String?,
  imageUrl: json['image_url'] as String?,
  durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
);

Map<String, dynamic> _$CustomerMapMenuItemDtoToJson(
  CustomerMapMenuItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'price': instance.price,
  'description': instance.description,
  'image_url': instance.imageUrl,
  'duration_minutes': instance.durationMinutes,
};

CustomerMapCertificateDto _$CustomerMapCertificateDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapCertificateDto(
  id: json['id'] as String,
  type: json['type'] as String,
  fileUrl: json['file_url'] as String,
);

Map<String, dynamic> _$CustomerMapCertificateDtoToJson(
  CustomerMapCertificateDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'file_url': instance.fileUrl,
};

CustomerMapStorePhotoDto _$CustomerMapStorePhotoDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapStorePhotoDto(
  id: json['id'] as String,
  imageUrl: json['image_url'] as String,
);

Map<String, dynamic> _$CustomerMapStorePhotoDtoToJson(
  CustomerMapStorePhotoDto instance,
) => <String, dynamic>{'id': instance.id, 'image_url': instance.imageUrl};

CustomerMapMerchantPublicDto _$CustomerMapMerchantPublicDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapMerchantPublicDto(
  fullName: json['full_name'] as String,
  birthYear: (json['birth_year'] as num).toInt(),
  gender: json['gender'] as String,
);

Map<String, dynamic> _$CustomerMapMerchantPublicDtoToJson(
  CustomerMapMerchantPublicDto instance,
) => <String, dynamic>{
  'full_name': instance.fullName,
  'birth_year': instance.birthYear,
  'gender': instance.gender,
};

CustomerMapStoreDetailDto _$CustomerMapStoreDetailDtoFromJson(
  Map<String, dynamic> json,
) => CustomerMapStoreDetailDto(
  id: json['id'] as String,
  merchantId: json['merchant_id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  addressBeforeMerger: json['address_before_merger'] as String? ?? '',
  addressAfterMerger: json['address_after_merger'] as String? ?? '',
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  phone: json['phone'] as String? ?? '',
  videoUrl: json['video_url'] as String? ?? '',
  isOpen: json['is_open'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  menuItems:
      (json['menu_items'] as List<dynamic>?)
          ?.map(
            (e) => CustomerMapMenuItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  photos:
      (json['photos'] as List<dynamic>?)
          ?.map(
            (e) => CustomerMapStorePhotoDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  certificates:
      (json['certificates'] as List<dynamic>?)
          ?.map(
            (e) =>
                CustomerMapCertificateDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  merchant: CustomerMapMerchantPublicDto.fromJson(
    json['merchant'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$CustomerMapStoreDetailDtoToJson(
  CustomerMapStoreDetailDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'merchant_id': instance.merchantId,
  'name': instance.name,
  'category': instance.category,
  'address_before_merger': instance.addressBeforeMerger,
  'address_after_merger': instance.addressAfterMerger,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'phone': instance.phone,
  'video_url': instance.videoUrl,
  'is_open': instance.isOpen,
  'created_at': instance.createdAt.toIso8601String(),
  'menu_items': instance.menuItems.map((e) => e.toJson()).toList(),
  'photos': instance.photos.map((e) => e.toJson()).toList(),
  'certificates': instance.certificates.map((e) => e.toJson()).toList(),
  'merchant': instance.merchant.toJson(),
};
