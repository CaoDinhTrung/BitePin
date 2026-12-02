import 'package:equatable/equatable.dart';

class MapSearchRadius extends Equatable {
  const MapSearchRadius._({
    required this.kilometers,
    required this.displayLabel,
    required this.circleLabel,
  });

  final int kilometers;
  final String displayLabel;
  final String circleLabel;

  double get meters => kilometers * 1000;

  static const lessThanOneKm = MapSearchRadius._(
    kilometers: 1,
    displayLabel: '<1km',
    circleLabel: '1km',
  );
  static const twoKm = MapSearchRadius._(
    kilometers: 2,
    displayLabel: '2km',
    circleLabel: '2km',
  );
  static const fourKm = MapSearchRadius._(
    kilometers: 4,
    displayLabel: '4km',
    circleLabel: '4km',
  );
  static const sixKm = MapSearchRadius._(
    kilometers: 6,
    displayLabel: '6km',
    circleLabel: '6km',
  );
  static const eightKm = MapSearchRadius._(
    kilometers: 8,
    displayLabel: '8km',
    circleLabel: '8km',
  );
  static const tenKm = MapSearchRadius._(
    kilometers: 10,
    displayLabel: '10km',
    circleLabel: '10km',
  );

  static const values = [lessThanOneKm, twoKm, fourKm, sixKm, eightKm, tenKm];

  @override
  List<Object?> get props => [kilometers, displayLabel, circleLabel];
}
