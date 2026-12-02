import 'package:equatable/equatable.dart';

class CertificateModeration extends Equatable {
  const CertificateModeration({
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
  final String storeId;
  final String type;
  final String fileUrl;
  final String status;
  final String? merchantId;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNote;

  @override
  List<Object?> get props => [
    id,
    storeId,
    type,
    fileUrl,
    status,
    merchantId,
    reviewedBy,
    reviewedAt,
    reviewNote,
  ];
}
