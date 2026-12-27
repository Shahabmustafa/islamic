import 'package:geolocator/geolocator.dart';

import 'settings.dart';

class LocationResult {
  const LocationResult.ok(this.location) : error = null;
  const LocationResult.fail(this.error) : location = null;
  final AppLocation? location;
  final String? error;
}

/// One-shot GPS fix. Coarse accuracy is plenty for prayer times and Qibla.
Future<LocationResult> detectLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.fail(
        'Location services are turned off. Turn them on or pick a city.',
      );
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied)
      perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied) {
      return const LocationResult.fail(
        'Location permission was denied. You can pick a city instead.',
      );
    }
    if (perm == LocationPermission.deniedForever) {
      return const LocationResult.fail(
        'Location permission is blocked. Enable it in system settings or pick a city.',
      );
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return LocationResult.ok(
      AppLocation(
        name:
            'My location (${p.latitude.toStringAsFixed(2)}, ${p.longitude.toStringAsFixed(2)})',
        lat: p.latitude,
        lon: p.longitude,
      ),
    );
  } catch (_) {
    return const LocationResult.fail(
      'Could not get your location. Please pick a city instead.',
    );
  }
}
