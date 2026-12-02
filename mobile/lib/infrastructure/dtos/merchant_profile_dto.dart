import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/auth_session.dart';

part 'merchant_profile_dto.g.dart';

@JsonSerializable()
class MerchantProfileDto {
  const MerchantProfileDto({
    required this.fullName,
    required this.gender,
    required this.birthYear,
  });
  @JsonKey(name: 'full_name')
  final String fullName;
  final String gender;
  @JsonKey(name: 'birth_year')
  final int birthYear;
  factory MerchantProfileDto.fromJson(Map<String, dynamic> json) =>
      _$MerchantProfileDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MerchantProfileDtoToJson(this);
  MerchantProfileEntity toDomain() => MerchantProfileEntity(
    fullName: fullName,
    gender: gender,
    birthYear: birthYear,
  );
}
