import 'package:equatable/equatable.dart';

import '../../domain/value_objects/user_role.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class AuthSessionRestoreRequested extends AuthEvent {
  const AuthSessionRestoreRequested();
}

final class LoginRequested extends AuthEvent {
  const LoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => <Object?>[email, password];
}

final class RegistrationRequested extends AuthEvent {
  const RegistrationRequested({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
  });

  final String email;
  final String password;
  final String fullName;
  final UserRole role;

  @override
  List<Object?> get props => <Object?>[email, password, fullName, role];
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
