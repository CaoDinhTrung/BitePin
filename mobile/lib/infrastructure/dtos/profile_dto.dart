import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/user_role.dart';
import 'badge_dto.dart';
import 'store_dto.dart';

class ProfileDto {
  const ProfileDto(this.profile);

  factory ProfileDto.fromJson(
    Map<String, dynamic> json, {
    List<Badge> badges = const <Badge>[],
  }) {
    final storeData = json['stores'];
    final stores = storeData is List
        ? storeData
              .whereType<Map<String, dynamic>>()
              .map((item) => StoreDto.fromJson(item).toDomain())
              .toList()
        : <Store>[];
    return ProfileDto(
      Profile(
        id: json['id'] as String? ?? '',
        email: json['email'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        role: UserRole.fromApi(json['role'] as String? ?? 'CUSTOMER'),
        avatarUrl: json['avatar_url'] as String? ?? '',
        coverUrl: json['cover_url'] as String? ?? '',
        stores: stores,
        badges: json['badges'] is List
            ? (json['badges'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map((item) => BadgeDto.fromJson(item).badge)
                  .toList()
            : badges,
      ),
    );
  }

  final Profile profile;

  Map<String, dynamic> updateJson({
    String? fullName,
    String? avatarUrl,
    String? coverUrl,
  }) => <String, dynamic>{
    if (fullName != null) 'full_name': fullName,
    if (avatarUrl != null) 'avatar_url': avatarUrl,
    if (coverUrl != null) 'cover_url': coverUrl,
  };
}
