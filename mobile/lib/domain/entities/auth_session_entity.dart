import 'package:equatable/equatable.dart';

import 'auth_tokens_entity.dart';
import 'user_entity.dart';

class AuthSession extends Equatable {
  const AuthSession({required this.user, required this.tokens});

  final User user;
  final AuthTokens tokens;

  @override
  List<Object?> get props => <Object?>[user, tokens];
}
