import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/entities/registration_result_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => <Object?>[];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthLoginSuccess extends AuthState {
  const AuthLoginSuccess(this.user);

  final User user;

  @override
  List<Object?> get props => <Object?>[user];
}

final class AuthRegistrationSuccess extends AuthState {
  const AuthRegistrationSuccess(this.registration);

  final RegistrationResult registration;

  @override
  List<Object?> get props => <Object?>[registration.email];
}

final class AuthLogoutSuccess extends AuthState {
  const AuthLogoutSuccess();
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
