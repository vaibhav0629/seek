import 'dart:async';

import 'package:geolocator/geolocator.dart';

class ClubLocationException implements Exception {
  final String message;
  final bool openSettings;
  const ClubLocationException(this.message, {this.openSettings = false});
}

class ClubLocationService {
  Future<Position> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ClubLocationException(
        'GPS is disabled. Turn on device location and try again.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const ClubLocationException(
        'Location permission is blocked. Allow location access in your app or browser settings.',
        openSettings: true,
      );
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      throw const ClubLocationException(
        'Location permission is required to find clubs near you.',
      );
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      throw const ClubLocationException(
        'Location could not be found. Try again where the GPS signal is stronger.',
      );
    }
  }
}
