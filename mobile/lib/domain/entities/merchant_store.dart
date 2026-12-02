import 'package:equatable/equatable.dart';

class MerchantMenuItem extends Equatable {
  const MerchantMenuItem({
    this.id = '',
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
  final String? imageUrl;
  final int? durationMinutes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    if (description != null) 'description': description,
    if (imageUrl != null) 'image_url': imageUrl,
    if (durationMinutes != null) 'duration_minutes': durationMinutes,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    description,
    imageUrl,
    durationMinutes,
  ];
}

class MerchantCertificate extends Equatable {
  const MerchantCertificate({
    this.id = '',
    required this.type,
    required this.fileUrl,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
  });

  final String id;
  final String type;
  final String fileUrl;
  final String status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNote;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'file_url': fileUrl,
    'status': status,
    if (reviewedBy != null) 'reviewed_by': reviewedBy,
    if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
    if (reviewNote != null) 'review_note': reviewNote,
  };

  @override
  List<Object?> get props => [
    id,
    type,
    fileUrl,
    status,
    reviewedBy,
    reviewedAt,
    reviewNote,
  ];
}

class MerchantStore extends Equatable {
  const MerchantStore({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.category,
    required this.addressBeforeMerger,
    required this.addressAfterMerger,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.videoUrl,
    required this.isOpen,
    required this.createdAt,
    required this.menuItems,
    required this.certificates,
  });

  final String id;
  final String merchantId;
  final String name;
  final String category;
  final String addressBeforeMerger;
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? videoUrl;
  final bool isOpen;
  final DateTime createdAt;
  final List<MerchantMenuItem> menuItems;
  final List<MerchantCertificate> certificates;

  @override
  List<Object?> get props => [
    id,
    merchantId,
    name,
    category,
    addressBeforeMerger,
    addressAfterMerger,
    latitude,
    longitude,
    phone,
    videoUrl,
    isOpen,
    createdAt,
    menuItems,
    certificates,
  ];
}

class MerchantStoreInput {
  const MerchantStoreInput({
    required this.name,
    required this.category,
    required this.addressBeforeMerger,
    required this.addressAfterMerger,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.videoUrl,
    required this.menuItems,
    required this.certificates,
  });

  final String name;
  final String category;
  final String addressBeforeMerger;
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? videoUrl;
  final List<MerchantMenuItem> menuItems;
  final List<MerchantCertificate> certificates;

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'address_before_merger': addressBeforeMerger,
    'address_after_merger': addressAfterMerger,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone ?? '',
    'video_url': videoUrl ?? '',
    'menu_items': menuItems.map((item) => item.toJson()).toList(),
    'certificates': certificates.map((item) => item.toJson()).toList(),
  };
}
