// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'certificate_moderation_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CertificateModerationDto _$CertificateModerationDtoFromJson(
  Map<String, dynamic> json,
) => CertificateModerationDto(
  id: json['id'] as String,
  storeId: json['store_id'] as String,
  type: json['type'] as String,
  fileUrl: json['file_url'] as String,
  status: json['status'] as String,
  merchantId: json['merchant_id'] as String?,
  reviewedBy: json['reviewed_by'] as String?,
  reviewedAt: json['reviewed_at'] == null
      ? null
      : DateTime.parse(json['reviewed_at'] as String),
  reviewNote: json['review_note'] as String?,
);

Map<String, dynamic> _$CertificateModerationDtoToJson(
  CertificateModerationDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'store_id': instance.storeId,
  'type': instance.type,
  'file_url': instance.fileUrl,
  'status': instance.status,
  'merchant_id': instance.merchantId,
  'reviewed_by': instance.reviewedBy,
  'reviewed_at': instance.reviewedAt?.toIso8601String(),
  'review_note': instance.reviewNote,
};
