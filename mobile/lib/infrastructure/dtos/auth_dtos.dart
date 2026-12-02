import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/auth_session.dart';

part 'auth_dtos.g.dart';

@JsonSerializable()
class TokensDto {
  const TokensDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.tokenType,
    this.role,
    this.kycCompleted,
  });
  @JsonKey(name: 'access_token')
  final String accessToken;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  @JsonKey(name: 'expires_in')
  final int expiresIn;
  @JsonKey(name: 'token_type')
  final String tokenType;
  final String? role;
  @JsonKey(name: 'is_kyc_completed')
  final bool? kycCompleted;
  factory TokensDto.fromJson(Map<String, dynamic> json) =>
      _$TokensDtoFromJson(json);
  Map<String, dynamic> toJson() => _$TokensDtoToJson(this);
  AuthSession toDomain() => AuthSession(
    accessToken: accessToken,
    refreshToken: refreshToken,
    role: role ?? 'customer',
    kycCompleted: kycCompleted ?? false,
  );
}
