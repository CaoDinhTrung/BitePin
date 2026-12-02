import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/merchant_store.dart';

part 'merchant_store_dto.g.dart';

@JsonSerializable(explicitToJson: true)
class MerchantMenuItemDto {
  const MerchantMenuItemDto({
    this.id = '',
    this.storeId,
    required this.name,
    required this.price,
    this.description,
    this.imageUrl,
    this.durationMinutes,
  });
  final String id;
  @JsonKey(name: 'store_id')
  final String? storeId;
  final String name;
  final double price;
  final String? description;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'duration_minutes')
  final int? durationMinutes;

  factory MerchantMenuItemDto.fromJson(Map<String, dynamic> json) =>
      _$MerchantMenuItemDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MerchantMenuItemDtoToJson(this);
  MerchantMenuItem toDomain() => MerchantMenuItem(
    id: id,
    name: name,
    price: price,
    description: description,
    imageUrl: imageUrl,
    durationMinutes: durationMinutes,
  );
}

@JsonSerializable(explicitToJson: true)
class MerchantCertificateDto {
  const MerchantCertificateDto({
    this.id = '',
    this.storeId,
    required this.type,
    required this.fileUrl,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
  });
  final String id;
  @JsonKey(name: 'store_id')
  final String? storeId;
  final String type;
  @JsonKey(name: 'file_url')
  final String fileUrl;
  final String status;
  @JsonKey(name: 'reviewed_by')
  final String? reviewedBy;
  @JsonKey(name: 'reviewed_at')
  final DateTime? reviewedAt;
  @JsonKey(name: 'review_note')
  final String? reviewNote;

  factory MerchantCertificateDto.fromJson(Map<String, dynamic> json) =>
      _$MerchantCertificateDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MerchantCertificateDtoToJson(this);
  MerchantCertificate toDomain() => MerchantCertificate(
    id: id,
    type: type,
    fileUrl: fileUrl,
    status: status,
    reviewedBy: reviewedBy,
    reviewedAt: reviewedAt,
    reviewNote: reviewNote,
  );
}

@JsonSerializable(explicitToJson: true)
class MerchantStoreDto {
  const MerchantStoreDto({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.category,
    this.addressBeforeMerger = '',
    this.addressAfterMerger = '',
    required this.latitude,
    required this.longitude,
    this.phone,
    this.videoUrl,
    required this.isOpen,
    required this.createdAt,
    this.menuItems = const [],
    this.certificates = const [],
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
  final String? phone;
  @JsonKey(name: 'video_url')
  final String? videoUrl;
  @JsonKey(name: 'is_open')
  final bool isOpen;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'menu_items')
  final List<MerchantMenuItemDto> menuItems;
  final List<MerchantCertificateDto> certificates;

  factory MerchantStoreDto.fromJson(Map<String, dynamic> json) =>
      _$MerchantStoreDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MerchantStoreDtoToJson(this);
  MerchantStore toDomain() => MerchantStore(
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
    certificates: certificates.map((item) => item.toDomain()).toList(),
  );
}

@JsonSerializable()
class R2UploadParamsDto {
  const R2UploadParamsDto({
    required this.uploadUrl,
    required this.objectKey,
    required this.expiresIn,
  });
  @JsonKey(name: 'upload_url')
  final String uploadUrl;
  @JsonKey(name: 'object_key')
  final String objectKey;
  @JsonKey(name: 'expires_in')
  final int expiresIn;
  factory R2UploadParamsDto.fromJson(Map<String, dynamic> json) =>
      _$R2UploadParamsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$R2UploadParamsDtoToJson(this);
}

@JsonSerializable()
class CloudinaryUploadParamsDto {
  const CloudinaryUploadParamsDto({
    required this.cloudName,
    required this.apiKey,
    required this.timestamp,
    required this.signature,
    required this.folder,
    this.publicId,
    required this.resourceType,
    required this.eager,
  });
  @JsonKey(name: 'cloud_name')
  final String cloudName;
  @JsonKey(name: 'api_key')
  final String apiKey;
  final int timestamp;
  final String signature;
  final String folder;
  @JsonKey(name: 'public_id')
  final String? publicId;
  @JsonKey(name: 'resource_type')
  final String resourceType;
  final String eager;
  factory CloudinaryUploadParamsDto.fromJson(Map<String, dynamic> json) =>
      _$CloudinaryUploadParamsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$CloudinaryUploadParamsDtoToJson(this);
}
