// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merchant_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MerchantProfileDto _$MerchantProfileDtoFromJson(Map<String, dynamic> json) =>
    MerchantProfileDto(
      fullName: json['full_name'] as String,
      gender: json['gender'] as String,
      birthYear: (json['birth_year'] as num).toInt(),
    );

Map<String, dynamic> _$MerchantProfileDtoToJson(MerchantProfileDto instance) =>
    <String, dynamic>{
      'full_name': instance.fullName,
      'gender': instance.gender,
      'birth_year': instance.birthYear,
    };
