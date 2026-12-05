import 'package:equatable/equatable.dart';

import '../value_objects/user_role.dart';
import 'badge_entity.dart';
import 'store_entity.dart';

class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.avatarUrl,
    required this.coverUrl,
    required this.stores,
    required this.badges,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String avatarUrl;
  final String coverUrl;
  final List<Store> stores;
  final List<Badge> badges;

  Profile copyWith({String? fullName, String? avatarUrl, String? coverUrl}) =>
      Profile(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        role: role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        coverUrl: coverUrl ?? this.coverUrl,
        stores: stores,
        badges: badges,
      );

  @override
  List<Object?> get props => <Object?>[
    id,
    email,
    fullName,
    role,
    avatarUrl,
    coverUrl,
    stores,
    badges,
  ];
}
