import '../../domain/entities/auth_tokens_entity.dart';
import '../core/jwt_expiry.dart';

class AuthTokenDto {
  const AuthTokenDto({
    required this.accessToken,
    required this.refreshToken,
    this.expiredAt,
  });

  factory AuthTokenDto.fromJson(Map<String, dynamic> json) {
    final Object? accessToken = json['access_token'];
    final Object? refreshToken = json['refresh_token'];
    final Object? expiredAt = json['expired_at'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException('Token response is incomplete or invalid.');
    }

    return AuthTokenDto(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiredAt: switch (expiredAt) {
        String value => DateTime.tryParse(value),
        int value => DateTime.fromMillisecondsSinceEpoch(value * 1000),
        _ => readJwtExpiry(accessToken),
      },
    );
  }

  final String accessToken;
  final String refreshToken;
  final DateTime? expiredAt;

  AuthTokens toDomain() => AuthTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiredAt: expiredAt ?? readJwtExpiry(accessToken),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'access_token': accessToken,
    'refresh_token': refreshToken,
    if (expiredAt != null) 'expired_at': expiredAt!.toIso8601String(),
  };
}
