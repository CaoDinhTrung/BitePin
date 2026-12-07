import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

class UserLocationCubit extends Cubit<Position?> {
  UserLocationCubit() : super(null);

  StreamSubscription<Position>? _subscription;

  Future<bool> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    try {
      emit(await Geolocator.getCurrentPosition());
      await _subscription?.cancel();
      _subscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen(emit);
      return true;
    } on LocationServiceDisabledException {
      return false;
    }
  }

  Future<void> openSettings() => Geolocator.openAppSettings();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
