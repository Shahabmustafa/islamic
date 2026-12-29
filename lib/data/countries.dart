import 'package:adhan/adhan.dart';

import '../core/l10n.dart';
import '../core/l10n/words.dart';

/// A country offered at first launch. Choosing one sets the
/// usual prayer-time calculation method and the Asr school. The city is asked next.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.capital,
    required this.lat,
    required this.lon,
    required this.method,
    this.utcOffsetHours,
    this.hanafi = false,
    this.lang = AppLang.en,
  });

  final String code;
  final String name; // English; translated through tr()
  final String capital;
  final double lat;
  final double lon;
  final CalculationMethod method;

  /// null = countries with daylight saving: use the device time zone.
  final double? utcOffsetHours;
  final bool hanafi;

  /// The language of the app that most people there read.
  final AppLang lang;

  /// Official flag drawing, one SVG per ISO country code.
  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  String get label => '$capital, $name';
}

const countries = <Country>[
  Country(code: 'PK', name: 'Pakistan', capital: 'Islamabad', lat: 33.6844, lon: 73.0479, method: CalculationMethod.karachi, utcOffsetHours: 5, hanafi: true, lang: AppLang.ur),
  Country(code: 'IN', name: 'India', capital: 'New Delhi', lat: 28.6139, lon: 77.2090, method: CalculationMethod.karachi, utcOffsetHours: 5.5, hanafi: true, lang: AppLang.hi),
  Country(code: 'BD', name: 'Bangladesh', capital: 'Dhaka', lat: 23.8103, lon: 90.4125, method: CalculationMethod.karachi, utcOffsetHours: 6, hanafi: true, lang: AppLang.bn),
  Country(code: 'AF', name: 'Afghanistan', capital: 'Kabul', lat: 34.5553, lon: 69.2075, method: CalculationMethod.karachi, utcOffsetHours: 4.5, hanafi: true, lang: AppLang.ps),
  Country(code: 'LK', name: 'Sri Lanka', capital: 'Colombo', lat: 6.9271, lon: 79.8612, method: CalculationMethod.karachi, utcOffsetHours: 5.5, lang: AppLang.si),
  Country(code: 'SA', name: 'Saudi Arabia', capital: 'Riyadh', lat: 24.7136, lon: 46.6753, method: CalculationMethod.umm_al_qura, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'AE', name: 'United Arab Emirates', capital: 'Abu Dhabi', lat: 24.4539, lon: 54.3773, method: CalculationMethod.dubai, utcOffsetHours: 4, lang: AppLang.ar),
  Country(code: 'QA', name: 'Qatar', capital: 'Doha', lat: 25.2854, lon: 51.5310, method: CalculationMethod.qatar, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'KW', name: 'Kuwait', capital: 'Kuwait City', lat: 29.3759, lon: 47.9774, method: CalculationMethod.kuwait, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'BH', name: 'Bahrain', capital: 'Manama', lat: 26.2285, lon: 50.5860, method: CalculationMethod.umm_al_qura, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'OM', name: 'Oman', capital: 'Muscat', lat: 23.5880, lon: 58.3829, method: CalculationMethod.muslim_world_league, utcOffsetHours: 4, lang: AppLang.ar),
  Country(code: 'TR', name: 'Turkey', capital: 'Ankara', lat: 39.9334, lon: 32.8597, method: CalculationMethod.turkey, utcOffsetHours: 3, hanafi: true, lang: AppLang.tr),
  Country(code: 'EG', name: 'Egypt', capital: 'Cairo', lat: 30.0444, lon: 31.2357, method: CalculationMethod.egyptian, lang: AppLang.ar),
  Country(code: 'JO', name: 'Jordan', capital: 'Amman', lat: 31.9454, lon: 35.9284, method: CalculationMethod.muslim_world_league, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'IQ', name: 'Iraq', capital: 'Baghdad', lat: 33.3152, lon: 44.3661, method: CalculationMethod.muslim_world_league, utcOffsetHours: 3, lang: AppLang.ar),
  Country(code: 'IR', name: 'Iran', capital: 'Tehran', lat: 35.6892, lon: 51.3890, method: CalculationMethod.tehran, utcOffsetHours: 3.5, lang: AppLang.fa),
  Country(code: 'ID', name: 'Indonesia', capital: 'Jakarta', lat: -6.2088, lon: 106.8456, method: CalculationMethod.singapore, utcOffsetHours: 7, lang: AppLang.id),
  Country(code: 'MY', name: 'Malaysia', capital: 'Kuala Lumpur', lat: 3.1390, lon: 101.6869, method: CalculationMethod.singapore, utcOffsetHours: 8, lang: AppLang.ms),
  Country(code: 'SG', name: 'Singapore', capital: 'Singapore', lat: 1.3521, lon: 103.8198, method: CalculationMethod.singapore, utcOffsetHours: 8),
  Country(code: 'MA', name: 'Morocco', capital: 'Rabat', lat: 34.0209, lon: -6.8416, method: CalculationMethod.muslim_world_league, lang: AppLang.ar),
  Country(code: 'DZ', name: 'Algeria', capital: 'Algiers', lat: 36.7538, lon: 3.0588, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1, lang: AppLang.ar),
  Country(code: 'TN', name: 'Tunisia', capital: 'Tunis', lat: 36.8065, lon: 10.1815, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1, lang: AppLang.ar),
  Country(code: 'NG', name: 'Nigeria', capital: 'Abuja', lat: 9.0765, lon: 7.3986, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1, lang: AppLang.ha),
  Country(code: 'GB', name: 'United Kingdom', capital: 'London', lat: 51.5072, lon: -0.1276, method: CalculationMethod.muslim_world_league),
  Country(code: 'US', name: 'United States', capital: 'Washington, D.C.', lat: 38.9072, lon: -77.0369, method: CalculationMethod.north_america),
  Country(code: 'CA', name: 'Canada', capital: 'Ottawa', lat: 45.4215, lon: -75.6972, method: CalculationMethod.north_america),
  Country(code: 'AU', name: 'Australia', capital: 'Canberra', lat: -35.2809, lon: 149.1300, method: CalculationMethod.muslim_world_league),
  Country(code: 'DE', name: 'Germany', capital: 'Berlin', lat: 52.5200, lon: 13.4050, method: CalculationMethod.muslim_world_league, lang: AppLang.de),
  Country(code: 'FR', name: 'France', capital: 'Paris', lat: 48.8566, lon: 2.3522, method: CalculationMethod.muslim_world_league, lang: AppLang.fr),
];

Country? countryByCode(String? code) {
  for (final c in countries) {
    if (c.code == code) return c;
  }
  return null;
}

/// Matches the English or translated name, or the city. The start of the name in
/// any other language matches too, because the country is asked before the
/// language.
List<Country> searchCountries(String query) {
  final q = query.trim().toLowerCase();
  return [
    for (final c in countries)
      if (q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          tr(c.name).toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q) ||
          wordsByLanguage.values.any(
            (words) => words[c.name]?.toLowerCase().startsWith(q) ?? false,
          ))
        c,
  ];
}
