import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/certificate_moderation.dart';

part 'certificate_moderation_dto.g.dart';

@JsonSerializable()
class CertificateModerationDto {
  const CertificateModerationDto({
    required this.id,
    required this.storeId,
    required this.type,
    required this.fileUrl,
    required this.status,
    this.merchantId,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
  });

  final String id;
  @JsonKey(name: 'store_id')
  final String storeId;
  final String type;
  @JsonKey(name: 'file_url')
  final String fileUrl;
  final String status;
  @JsonKey(name: 'merchant_id')
  final String? merchantId;
  @JsonKey(name: 'reviewed_by')
  final String? reviewedBy;
  @JsonKey(name: 'reviewed_at')
  final DateTime? reviewedAt;
  @JsonKey(name: 'review_note')
  final String? reviewNote;

  factory CertificateModerationDto.fromJson(Map<String, dynamic> json) =>
      _$CertificateModerationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CertificateModerationDtoToJson(this);

  CertificateModeration toDomain() => CertificateModeration(
    id: id,
    storeId: storeId,
    type: type,
    fileUrl: fileUrl,
    status: status,
    merchantId: merchantId,
    reviewedBy: reviewedBy,
    reviewedAt: reviewedAt,
    reviewNote: reviewNote,
  );
}
