import 'package:equatable/equatable.dart';

class Badge extends Equatable {
  const Badge({
    required this.code,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.awardedAt,
  });

  final String code;
  final String name;
  final String description;
  final String iconUrl;
  final DateTime? awardedAt;

  @override
  List<Object?> get props => <Object?>[
    code,
    name,
    description,
    iconUrl,
    awardedAt,
  ];
}
