import 'package:equatable/equatable.dart';

class StoreCoordinates extends Equatable {
  StoreCoordinates({required this.latitude, required this.longitude}) {
    if (!latitude.isFinite || latitude < -90 || latitude > 90 ||
        !longitude.isFinite || longitude < -180 || longitude > 180) {
      throw const FormatException('Store coordinates are outside valid bounds.');
    }
  }

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => <Object?>[latitude, longitude];
}
