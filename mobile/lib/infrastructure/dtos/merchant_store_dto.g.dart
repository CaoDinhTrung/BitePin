// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merchant_store_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MerchantMenuItemDto _$MerchantMenuItemDtoFromJson(Map<String, dynamic> json) =>
    MerchantMenuItemDto(
      id: json['id'] as String? ?? '',
      storeId: json['store_id'] as String?,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MerchantMenuItemDtoToJson(
  MerchantMenuItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'store_id': instance.storeId,
  'name': instance.name,
  'price': instance.price,
  'description': instance.description,
  'image_url': instance.imageUrl,
  'duration_minutes': instance.durationMinutes,
};

MerchantCertificateDto _$MerchantCertificateDtoFromJson(
  Map<String, dynamic> json,
) => MerchantCertificateDto(
  id: json['id'] as String? ?? '',
  storeId: json['store_id'] as String?,
  type: json['type'] as String,
  fileUrl: json['file_url'] as String,
  status: json['status'] as String? ?? 'pending',
  reviewedBy: json['reviewed_by'] as String?,
  reviewedAt: json['reviewed_at'] == null
      ? null
      : DateTime.parse(json['reviewed_at'] as String),
  reviewNote: json['review_note'] as String?,
);

Map<String, dynamic> _$MerchantCertificateDtoToJson(
  MerchantCertificateDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'store_id': instance.storeId,
  'type': instance.type,
  'file_url': instance.fileUrl,
  'status': instance.status,
  'reviewed_by': instance.reviewedBy,
  'reviewed_at': instance.reviewedAt?.toIso8601String(),
  'review_note': instance.reviewNote,
};

MerchantStoreDto _$MerchantStoreDtoFromJson(Map<String, dynamic> json) =>
    MerchantStoreDto(
      id: json['id'] as String,
      merchantId: json['merchant_id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      addressBeforeMerger: json['address_before_merger'] as String? ?? '',
      addressAfterMerger: json['address_after_merger'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phone: json['phone'] as String?,
      videoUrl: json['video_url'] as String?,
      isOpen: json['is_open'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      menuItems:
          (json['menu_items'] as List<dynamic>?)
              ?.map(
                (e) => MerchantMenuItemDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      certificates:
          (json['certificates'] as List<dynamic>?)
              ?.map(
                (e) =>
                    MerchantCertificateDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$MerchantStoreDtoToJson(MerchantStoreDto instance) =>
    <String, dynamic>{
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
      'certificates': instance.certificates.map((e) => e.toJson()).toList(),
    };

R2UploadParamsDto _$R2UploadParamsDtoFromJson(Map<String, dynamic> json) =>
    R2UploadParamsDto(
      uploadUrl: json['upload_url'] as String,
      objectKey: json['object_key'] as String,
      expiresIn: (json['expires_in'] as num).toInt(),
    );

Map<String, dynamic> _$R2UploadParamsDtoToJson(R2UploadParamsDto instance) =>
    <String, dynamic>{
      'upload_url': instance.uploadUrl,
      'object_key': instance.objectKey,
      'expires_in': instance.expiresIn,
    };

CloudinaryUploadParamsDto _$CloudinaryUploadParamsDtoFromJson(
  Map<String, dynamic> json,
) => CloudinaryUploadParamsDto(
  cloudName: json['cloud_name'] as String,
  apiKey: json['api_key'] as String,
  timestamp: (json['timestamp'] as num).toInt(),
  signature: json['signature'] as String,
  folder: json['folder'] as String,
  publicId: json['public_id'] as String?,
  resourceType: json['resource_type'] as String,
  eager: json['eager'] as String,
);

Map<String, dynamic> _$CloudinaryUploadParamsDtoToJson(
  CloudinaryUploadParamsDto instance,
) => <String, dynamic>{
  'cloud_name': instance.cloudName,
  'api_key': instance.apiKey,
  'timestamp': instance.timestamp,
  'signature': instance.signature,
  'folder': instance.folder,
  'public_id': instance.publicId,
  'resource_type': instance.resourceType,
  'eager': instance.eager,
};
