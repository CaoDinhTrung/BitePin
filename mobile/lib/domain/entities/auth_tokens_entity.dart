import 'package:equatable/equatable.dart';

class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiredAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime? expiredAt;

  @override
  List<Object?> get props => <Object?>[
    accessToken,
    refreshToken,
    expiredAt,
  ];
}
