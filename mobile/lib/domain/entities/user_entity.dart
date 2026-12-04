import 'package:equatable/equatable.dart';

import '../value_objects/email_address.dart';
import '../value_objects/full_name.dart';
import '../value_objects/user_role.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isEmailVerified,
  });

  final String id;
  final EmailAddress email;
  final FullName fullName;
  final UserRole role;
  final bool isEmailVerified;

  @override
  List<Object?> get props => <Object?>[
    id,
    email,
    fullName,
    role,
    isEmailVerified,
  ];
}
