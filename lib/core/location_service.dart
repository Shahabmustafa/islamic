import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'settings.dart';

class LocationResult {
  const LocationResult.ok(this.location) : error = null, openSettings = null;
  const LocationResult.fail(this.error, {this.openSettings}) : location = null;
  final AppLocation? location;
  final String? error;

  /// Opens the system page where the user can fix [error], if there is one.
  final Future<bool> Function()? openSettings;
}

/// City and ISO country code of a GPS location, from the phone's own geocoder.
/// Both are null when offline.
Future<({String? city, String? country})> lookUpPlace(
  double lat,
  double lon,
) async {
  try {
    final found = await Geocoding()
        .placemarkFromCoordinates(lat, lon, locale: const Locale('en'))
        .timeout(const Duration(seconds: 8));
    final p = found.first;
    String? city;
    for (final n in [
      p.locality,
      p.subAdministrativeArea,
      p.administrativeArea,
    ]) {
      if (n != null && n.trim().isNotEmpty) {
        city = n.trim();
        break;
      }
    }
    return (city: city, country: p.isoCountryCode);
  } catch (_) {
    return (city: null, country: null);
  }
}

/// Saves a GPS location at once, then replaces "Current location" with the
/// city name when the lookup answers.
Future<void> saveGpsLocation(AppSettings settings, AppLocation at) async {
  settings.setLocation(at);
  await nameCurrentPlace(settings);
}

/// Retries the city name for a location that was saved while offline.
Future<void> nameCurrentPlace(AppSettings settings) async {
  final at = settings.location;
  if (at.name != AppLocation.unnamed) return;
  final place = await lookUpPlace(at.lat, at.lon);
  if (place.city == null && place.country == null) return;
  settings.namePlace(at, city: place.city, country: place.country);
}

/// One-shot GPS fix. Coarse accuracy is plenty for prayer times and Qibla.
Future<LocationResult> detectLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.fail(
        'Location services are turned off. Turn them on or pick a city.',
        openSettings: Geolocator.openLocationSettings,
      );
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) {
      return const LocationResult.fail(
        'Location permission was denied. You can pick a city instead.',
      );
    }
    if (perm == LocationPermission.deniedForever) {
      return const LocationResult.fail(
        'Location permission is blocked. Enable it in system settings or pick a city.',
        openSettings: Geolocator.openAppSettings,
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
        name: AppLocation.unnamed,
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
