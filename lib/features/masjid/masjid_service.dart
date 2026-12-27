import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class Masjid {
  const Masjid({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.address,
    required this.distanceM,
    this.denomination,
  });

  final String id;

  /// Empty when the map has no name for it.
  final String name;
  final double lat;
  final double lon;
  final String address;
  final double distanceM;
  final String? denomination;

  String get displayName => name.isEmpty ? 'Masjid (name not known)' : name;

  String get distanceLabel => distanceM < 1000
      ? '${distanceM.round()} m'
      : '${(distanceM / 1000).toStringAsFixed(1)} km';
}

class MasjidException implements Exception {
  MasjidException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Finds mosques (and only mosques) from OpenStreetMap through the public Overpass API.
class MasjidService {
  MasjidService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, List<Masjid>> _cache = {};

  static const _endpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  /// Overpass cuts a long answer by element id, not by distance, so a low limit
  /// would drop near masajid at 20 and 30 km around a city.
  static const _maxResults = 5000;

  static String buildQuery(double lat, double lon, int radiusM) =>
      '''
[out:json][timeout:25];
(
  nwr["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusM,$lat,$lon);
  nwr["building"="mosque"](around:$radiusM,$lat,$lon);
  nwr["amenity"="place_of_worship"][!"religion"]["name"~"masjid|mosque|مسجد",i](around:$radiusM,$lat,$lon);
);
out center tags $_maxResults;''';

  Future<List<Masjid>> nearby(double lat, double lon, int radiusM) async {
    final key = '${lat.toStringAsFixed(3)},${lon.toStringAsFixed(3)},$radiusM';
    final hit = _cache[key];
    if (hit != null) return hit;

    for (final url in _endpoints) {
      try {
        final res = await _client
            .post(
              Uri.parse(url),
              headers: {'User-Agent': 'NoorApp/1.0 (mosque finder)'},
              body: {'data': buildQuery(lat, lon, radiusM)},
            )
            .timeout(const Duration(seconds: 28));
        if (res.statusCode != 200) {
          continue;
        }
        final list = parse(utf8.decode(res.bodyBytes), lat, lon);
        _cache[key] = list;
        return list;
      } catch (_) {
        // try the next mirror
      }
    }
    throw MasjidException(
      'Could not load nearby masajid. Check your internet connection and try again.',
    );
  }

  /// Turns an Overpass response into a de-duplicated list sorted by distance.
  static List<Masjid> parse(String body, double lat, double lon) {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final seen = <String>{};
    final out = <Masjid>[];
    for (final e in (data['elements'] as List)) {
      final tags = (e['tags'] as Map?)?.cast<String, dynamic>() ?? const {};
      final pos = e['center'] as Map? ?? e;
      final la = (pos['lat'] as num?)?.toDouble();
      final lo = (pos['lon'] as num?)?.toDouble();
      if (la == null || lo == null) continue;
      final id = '${e['type']}${e['id']}';
      if (!seen.add(id)) continue;
      final name = (tags['name'] ?? tags['name:en'] ?? tags['name:ur'] ?? '')
          .toString()
          .trim();
      final address =
          [
                tags['addr:street'],
                tags['addr:suburb'] ?? tags['addr:neighbourhood'],
                tags['addr:city'],
              ]
              .whereType<String>()
              .map((s) => s.trim().replaceAll(RegExp(r',$'), ''))
              .where((s) => s.isNotEmpty)
              .join(', ');
      out.add(
        Masjid(
          id: id,
          name: name,
          lat: la,
          lon: lo,
          address: address,
          distanceM: Geolocator.distanceBetween(lat, lon, la, lo),
          denomination: tags['denomination'] as String?,
        ),
      );
    }
    out.sort((a, b) => a.distanceM.compareTo(b.distanceM));
    return out;
  }
}
