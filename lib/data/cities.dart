import '../core/settings.dart';
import 'city_data.dart';
import 'countries.dart';

class City {
  const City({
    required this.countryCode,
    required this.location,
    required this.searchText,
  });

  final String countryCode;
  final AppLocation location;

  /// Lower-case name and other spellings, each with a space in front so that a
  /// search can match the start of any word.
  final String searchText;
}

final _byCountry = <String, List<City>>{};

/// Cities of one country, largest first. Empty for a country we do not list.
List<City> citiesOf(String? countryCode) {
  final country = countryByCode(countryCode);
  if (country == null) return const [];
  return _byCountry.putIfAbsent(country.code, () {
    final out = <City>[];
    for (final line in (cityData[country.code] ?? '').split('\n')) {
      if (line.isEmpty) continue;
      final [name, lat, lon, offset, aliases] = line.split('|');
      out.add(
        City(
          countryCode: country.code,
          location: AppLocation(
            name: '$name, ${country.name}',
            lat: double.parse(lat),
            lon: double.parse(lon),
            utcOffsetHours: double.tryParse(offset),
          ),
          searchText: ' $name $aliases'.toLowerCase(),
        ),
      );
    }
    return out;
  });
}

/// Arabic keyboards write some Urdu letters with another code point.
String _normalize(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll('ي', 'ی')
    .replaceAll('ى', 'ی')
    .replaceAll('ك', 'ک')
    .replaceAll('ه', 'ہ')
    .replaceAll('ھ', 'ہ')
    .replaceAll('ة', 'ہ')
    .replaceAll('أ', 'ا');

/// Cities whose name has a word starting with [query]. Those in
/// [homeCountry] come first.
List<AppLocation> searchCities(
  String query, {
  String? homeCountry,
  int limit = 60,
}) {
  final q = _normalize(query);
  if (q.isEmpty) return const [];
  final codes = [
    ?countryByCode(homeCountry)?.code,
    for (final c in countries)
      if (c.code != homeCountry) c.code,
  ];
  final out = <AppLocation>[];
  for (final code in codes) {
    for (final city in citiesOf(code)) {
      if (!city.searchText.contains(' $q')) continue;
      out.add(city.location);
      if (out.length == limit) return out;
    }
  }
  return out;
}
