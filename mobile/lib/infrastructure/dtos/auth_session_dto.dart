import 'dart:convert';

class AuthSessionDto {
  const AuthSessionDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.tokenType,
  });

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    final Object? accessToken = json['access_token'];
    final Object? refreshToken = json['refresh_token'];
    final Object? expiresIn = json['expires_in'];
    final Object? tokenType = json['token_type'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        expiresIn is! num ||
        expiresIn <= 0 ||
        tokenType is! String ||
        tokenType.isEmpty) {
      throw const FormatException('Auth session response is invalid.');
    }
    return AuthSessionDto(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.now().toUtc().add(
        Duration(seconds: expiresIn.toInt()),
      ),
      tokenType: tokenType,
    );
  }

  factory AuthSessionDto.fromStorage(String encoded) {
    final Object? decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored auth session is invalid.');
    }
    final Object? accessToken = decoded['access_token'];
    final Object? refreshToken = decoded['refresh_token'];
    final Object? expiresAt = decoded['expires_at'];
    final Object? tokenType = decoded['token_type'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        expiresAt is! String ||
        tokenType is! String ||
        tokenType.isEmpty) {
      throw const FormatException('Stored auth session is invalid.');
    }
    final DateTime? parsedExpiry = DateTime.tryParse(expiresAt)?.toUtc();
    if (parsedExpiry == null) {
      throw const FormatException('Stored auth session expiry is invalid.');
    }
    return AuthSessionDto(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: parsedExpiry,
      tokenType: tokenType,
    );
  }

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String tokenType;

  bool get isExpired => !expiresAt.isAfter(DateTime.now().toUtc());

  Map<String, dynamic> toStorageJson() => <String, dynamic>{
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toIso8601String(),
    'token_type': tokenType,
  };

  String encode() => jsonEncode(toStorageJson());
}
