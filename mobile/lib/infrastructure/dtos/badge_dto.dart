import '../../domain/entities/badge_entity.dart';

class BadgeDto {
  const BadgeDto(this.badge);

  factory BadgeDto.fromJson(Map<String, dynamic> json) => BadgeDto(
    Badge(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconUrl: json['icon_url'] as String? ?? '',
      awardedAt: DateTime.tryParse(json['awarded_at'] as String? ?? ''),
    ),
  );

  final Badge badge;
}
