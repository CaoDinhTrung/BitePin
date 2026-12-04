import '../../domain/entities/user_entity.dart';
import '../../domain/value_objects/email_address.dart';
import '../../domain/value_objects/full_name.dart';
import '../../domain/value_objects/user_role.dart';

class UserDto {
  const UserDto({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isEmailVerified,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    final Object? id = json['id'];
    final Object? email = json['email'];
    final Object? fullName = json['full_name'];
    final Object? role = json['role'];
    final Object? isEmailVerified = json['is_email_verified'];
    if (id is! String ||
        email is! String ||
        fullName is! String ||
        role is! String ||
        isEmailVerified is! bool) {
      throw const FormatException('User response is incomplete or invalid.');
    }

    return UserDto(
      id: id,
      email: email,
      fullName: fullName,
      role: role,
      isEmailVerified: isEmailVerified,
    );
  }

  final String id;
  final String email;
  final String fullName;
  final String role;
  final bool isEmailVerified;

  User toDomain() => User(
    id: id,
    email: EmailAddress(email),
    fullName: FullName(fullName),
    role: UserRole.fromApi(role),
    isEmailVerified: isEmailVerified,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'email': email,
    'full_name': fullName,
    'role': role,
    'is_email_verified': isEmailVerified,
  };
}
