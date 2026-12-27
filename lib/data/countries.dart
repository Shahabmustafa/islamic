import 'package:adhan/adhan.dart';

import '../core/l10n.dart';

/// A country offered at first launch. Choosing one sets the first city (its capital),
/// the usual prayer-time calculation method, the Asr school and a suggested language.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flag,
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
  final String flag;
  final String capital;
  final double lat;
  final double lon;
  final CalculationMethod method;

  /// null = countries with daylight saving: use the device time zone.
  final double? utcOffsetHours;
  final bool hanafi;
  final AppLang lang;

  String get label => '$capital, $name';
}

const countries = <Country>[
  Country(code: 'PK', name: 'Pakistan', flag: '🇵🇰', capital: 'Islamabad', lat: 33.6844, lon: 73.0479, method: CalculationMethod.karachi, utcOffsetHours: 5, hanafi: true, lang: AppLang.ur),
  Country(code: 'IN', name: 'India', flag: '🇮🇳', capital: 'New Delhi', lat: 28.6139, lon: 77.2090, method: CalculationMethod.karachi, utcOffsetHours: 5.5, hanafi: true),
  Country(code: 'BD', name: 'Bangladesh', flag: '🇧🇩', capital: 'Dhaka', lat: 23.8103, lon: 90.4125, method: CalculationMethod.karachi, utcOffsetHours: 6, hanafi: true),
  Country(code: 'AF', name: 'Afghanistan', flag: '🇦🇫', capital: 'Kabul', lat: 34.5553, lon: 69.2075, method: CalculationMethod.karachi, utcOffsetHours: 4.5, hanafi: true),
  Country(code: 'LK', name: 'Sri Lanka', flag: '🇱🇰', capital: 'Colombo', lat: 6.9271, lon: 79.8612, method: CalculationMethod.karachi, utcOffsetHours: 5.5),
  Country(code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦', capital: 'Riyadh', lat: 24.7136, lon: 46.6753, method: CalculationMethod.umm_al_qura, utcOffsetHours: 3),
  Country(code: 'AE', name: 'United Arab Emirates', flag: '🇦🇪', capital: 'Abu Dhabi', lat: 24.4539, lon: 54.3773, method: CalculationMethod.dubai, utcOffsetHours: 4),
  Country(code: 'QA', name: 'Qatar', flag: '🇶🇦', capital: 'Doha', lat: 25.2854, lon: 51.5310, method: CalculationMethod.qatar, utcOffsetHours: 3),
  Country(code: 'KW', name: 'Kuwait', flag: '🇰🇼', capital: 'Kuwait City', lat: 29.3759, lon: 47.9774, method: CalculationMethod.kuwait, utcOffsetHours: 3),
  Country(code: 'BH', name: 'Bahrain', flag: '🇧🇭', capital: 'Manama', lat: 26.2285, lon: 50.5860, method: CalculationMethod.umm_al_qura, utcOffsetHours: 3),
  Country(code: 'OM', name: 'Oman', flag: '🇴🇲', capital: 'Muscat', lat: 23.5880, lon: 58.3829, method: CalculationMethod.muslim_world_league, utcOffsetHours: 4),
  Country(code: 'TR', name: 'Turkey', flag: '🇹🇷', capital: 'Ankara', lat: 39.9334, lon: 32.8597, method: CalculationMethod.turkey, utcOffsetHours: 3, hanafi: true),
  Country(code: 'EG', name: 'Egypt', flag: '🇪🇬', capital: 'Cairo', lat: 30.0444, lon: 31.2357, method: CalculationMethod.egyptian),
  Country(code: 'JO', name: 'Jordan', flag: '🇯🇴', capital: 'Amman', lat: 31.9454, lon: 35.9284, method: CalculationMethod.muslim_world_league, utcOffsetHours: 3),
  Country(code: 'IQ', name: 'Iraq', flag: '🇮🇶', capital: 'Baghdad', lat: 33.3152, lon: 44.3661, method: CalculationMethod.muslim_world_league, utcOffsetHours: 3),
  Country(code: 'IR', name: 'Iran', flag: '🇮🇷', capital: 'Tehran', lat: 35.6892, lon: 51.3890, method: CalculationMethod.tehran, utcOffsetHours: 3.5),
  Country(code: 'ID', name: 'Indonesia', flag: '🇮🇩', capital: 'Jakarta', lat: -6.2088, lon: 106.8456, method: CalculationMethod.singapore, utcOffsetHours: 7),
  Country(code: 'MY', name: 'Malaysia', flag: '🇲🇾', capital: 'Kuala Lumpur', lat: 3.1390, lon: 101.6869, method: CalculationMethod.singapore, utcOffsetHours: 8),
  Country(code: 'SG', name: 'Singapore', flag: '🇸🇬', capital: 'Singapore', lat: 1.3521, lon: 103.8198, method: CalculationMethod.singapore, utcOffsetHours: 8),
  Country(code: 'MA', name: 'Morocco', flag: '🇲🇦', capital: 'Rabat', lat: 34.0209, lon: -6.8416, method: CalculationMethod.muslim_world_league),
  Country(code: 'DZ', name: 'Algeria', flag: '🇩🇿', capital: 'Algiers', lat: 36.7538, lon: 3.0588, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1),
  Country(code: 'TN', name: 'Tunisia', flag: '🇹🇳', capital: 'Tunis', lat: 36.8065, lon: 10.1815, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1),
  Country(code: 'NG', name: 'Nigeria', flag: '🇳🇬', capital: 'Abuja', lat: 9.0765, lon: 7.3986, method: CalculationMethod.muslim_world_league, utcOffsetHours: 1),
  Country(code: 'GB', name: 'United Kingdom', flag: '🇬🇧', capital: 'London', lat: 51.5072, lon: -0.1276, method: CalculationMethod.muslim_world_league),
  Country(code: 'US', name: 'United States', flag: '🇺🇸', capital: 'Washington, D.C.', lat: 38.9072, lon: -77.0369, method: CalculationMethod.north_america),
  Country(code: 'CA', name: 'Canada', flag: '🇨🇦', capital: 'Ottawa', lat: 45.4215, lon: -75.6972, method: CalculationMethod.north_america),
  Country(code: 'AU', name: 'Australia', flag: '🇦🇺', capital: 'Canberra', lat: -35.2809, lon: 149.1300, method: CalculationMethod.muslim_world_league),
  Country(code: 'DE', name: 'Germany', flag: '🇩🇪', capital: 'Berlin', lat: 52.5200, lon: 13.4050, method: CalculationMethod.muslim_world_league),
  Country(code: 'FR', name: 'France', flag: '🇫🇷', capital: 'Paris', lat: 48.8566, lon: 2.3522, method: CalculationMethod.muslim_world_league),
];

Country? countryByCode(String? code) {
  for (final c in countries) {
    if (c.code == code) return c;
  }
  return null;
}

/// Matches the English or translated name, or the city.
List<Country> searchCountries(String query) {
  final q = query.trim().toLowerCase();
  return [
    for (final c in countries)
      if (q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          tr(c.name).contains(q) ||
          c.capital.toLowerCase().contains(q))
        c,
  ];
}
