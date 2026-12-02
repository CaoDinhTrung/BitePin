import 'package:equatable/equatable.dart';

class CustomerMapMenuItem extends Equatable {
  const CustomerMapMenuItem({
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
  final String? imageUrl;
  final int? durationMinutes;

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

class CustomerMapCertificate extends Equatable {
  const CustomerMapCertificate({
    required this.id,
    required this.type,
    required this.fileUrl,
  });

  final String id;
  final String type;
  final String fileUrl;

  @override
  List<Object?> get props => [id, type, fileUrl];
}

class CustomerMapStorePhoto extends Equatable {
  const CustomerMapStorePhoto({required this.id, required this.imageUrl});

  final String id;
  final String imageUrl;

  @override
  List<Object?> get props => [id, imageUrl];
}

class CustomerMapMerchantPublic extends Equatable {
  const CustomerMapMerchantPublic({
    required this.fullName,
    required this.birthYear,
    required this.gender,
  });

  final String fullName;
  final int birthYear;
  final String gender;

  @override
  List<Object?> get props => [fullName, birthYear, gender];
}

class CustomerMapStoreSummary extends Equatable {
  const CustomerMapStoreSummary({
    required this.id,
    required this.name,
    required this.category,
    required this.addressBeforeMerger,
    required this.addressAfterMerger,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.videoUrl,
    required this.isOpen,
    required this.distanceMeters,
    required this.createdAt,
    required this.hasVsattp,
    required this.hasMichelin,
  });

  final String id;
  final String name;
  final String category;
  final String addressBeforeMerger;
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String phone;
  final String videoUrl;
  final bool isOpen;
  final double distanceMeters;
  final DateTime createdAt;
  final bool hasVsattp;
  final bool hasMichelin;

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    addressBeforeMerger,
    addressAfterMerger,
    latitude,
    longitude,
    phone,
    videoUrl,
    isOpen,
    distanceMeters,
    createdAt,
    hasVsattp,
    hasMichelin,
  ];
}

class CustomerMapStoreDetail extends Equatable {
  const CustomerMapStoreDetail({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.category,
    required this.addressBeforeMerger,
    required this.addressAfterMerger,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.videoUrl,
    required this.isOpen,
    required this.createdAt,
    required this.menuItems,
    required this.photos,
    required this.certificates,
    required this.merchant,
  });

  final String id;
  final String merchantId;
  final String name;
  final String category;
  final String addressBeforeMerger;
  final String addressAfterMerger;
  final double latitude;
  final double longitude;
  final String phone;
  final String videoUrl;
  final bool isOpen;
  final DateTime createdAt;
  final List<CustomerMapMenuItem> menuItems;
  final List<CustomerMapStorePhoto> photos;
  final List<CustomerMapCertificate> certificates;
  final CustomerMapMerchantPublic merchant;

  bool get hasVsattp =>
      certificates.any((item) => item.type.toLowerCase() == 'vsattp');

  bool get hasMichelin =>
      certificates.any((item) => item.type.toLowerCase() == 'michelin');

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
    photos,
    certificates,
    merchant,
  ];
}

class CustomerMapFilter extends Equatable {
  const CustomerMapFilter({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.category,
    this.hasVsattp,
    this.hasMichelin,
  });

  final double latitude;
  final double longitude;
  final int radiusKm;
  final String? category;
  final bool? hasVsattp;
  final bool? hasMichelin;

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    radiusKm,
    category,
    hasVsattp,
    hasMichelin,
  ];
}
