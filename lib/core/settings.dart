import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/countries.dart';
import '../data/quran_editions.dart';
import '../data/takbir_voices.dart';
import 'l10n.dart';
import 'my_events.dart';

class AppLocation {
  const AppLocation({
    required this.name,
    required this.lat,
    required this.lon,
    this.utcOffsetHours,
  });

  /// Shown until the city name of a GPS location is known.
  static const unnamed = 'Current location';

  final String name;
  final double lat;
  final double lon;

  /// null = use the device time zone (GPS location); otherwise a fixed offset for a listed city.
  final double? utcOffsetHours;

  Duration? get utcOffset => utcOffsetHours == null
      ? null
      : Duration(minutes: (utcOffsetHours! * 60).round());
}

/// Shown before the user has chosen a country; the first one is the default.
/// None has daylight saving, so a fixed offset is always right.
/// Every other city comes from data/cities.dart.
const cityList = <AppLocation>[
  AppLocation(
    name: 'Karachi, Pakistan',
    lat: 24.8607,
    lon: 67.0011,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Lahore, Pakistan',
    lat: 31.5204,
    lon: 74.3587,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Islamabad, Pakistan',
    lat: 33.6844,
    lon: 73.0479,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Rawalpindi, Pakistan',
    lat: 33.5651,
    lon: 73.0169,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Faisalabad, Pakistan',
    lat: 31.4504,
    lon: 73.1350,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Multan, Pakistan',
    lat: 30.1575,
    lon: 71.5249,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Peshawar, Pakistan',
    lat: 34.0151,
    lon: 71.5249,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Quetta, Pakistan',
    lat: 30.1798,
    lon: 66.9750,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Hyderabad, Pakistan',
    lat: 25.3960,
    lon: 68.3578,
    utcOffsetHours: 5,
  ),
  AppLocation(
    name: 'Makkah, Saudi Arabia',
    lat: 21.3891,
    lon: 39.8579,
    utcOffsetHours: 3,
  ),
  AppLocation(
    name: 'Madinah, Saudi Arabia',
    lat: 24.5247,
    lon: 39.5692,
    utcOffsetHours: 3,
  ),
  AppLocation(
    name: 'Riyadh, Saudi Arabia',
    lat: 24.7136,
    lon: 46.6753,
    utcOffsetHours: 3,
  ),
  AppLocation(
    name: 'Dubai, UAE',
    lat: 25.2048,
    lon: 55.2708,
    utcOffsetHours: 4,
  ),
  AppLocation(
    name: 'Doha, Qatar',
    lat: 25.2854,
    lon: 51.5310,
    utcOffsetHours: 3,
  ),
  AppLocation(
    name: 'Istanbul, Türkiye',
    lat: 41.0082,
    lon: 28.9784,
    utcOffsetHours: 3,
  ),
  AppLocation(
    name: 'Delhi, India',
    lat: 28.6139,
    lon: 77.2090,
    utcOffsetHours: 5.5,
  ),
  AppLocation(
    name: 'Dhaka, Bangladesh',
    lat: 23.8103,
    lon: 90.4125,
    utcOffsetHours: 6,
  ),
  AppLocation(
    name: 'Kuala Lumpur, Malaysia',
    lat: 3.1390,
    lon: 101.6869,
    utcOffsetHours: 8,
  ),
  AppLocation(
    name: 'Jakarta, Indonesia',
    lat: -6.2088,
    lon: 106.8456,
    utcOffsetHours: 7,
  ),
];

const methodLabels = <CalculationMethod, String>{
  CalculationMethod.karachi: 'Karachi – Univ. of Islamic Sciences',
  CalculationMethod.muslim_world_league: 'Muslim World League',
  CalculationMethod.egyptian: 'Egyptian General Authority',
  CalculationMethod.umm_al_qura: 'Umm al-Qura, Makkah',
  CalculationMethod.dubai: 'Gulf Region / Dubai',
  CalculationMethod.moon_sighting_committee: 'Moon Sighting Committee',
  CalculationMethod.north_america: 'ISNA – North America',
  CalculationMethod.kuwait: 'Kuwait',
  CalculationMethod.qatar: 'Qatar',
  CalculationMethod.turkey: 'Diyanet – Türkiye',
};

/// The five obligatory prayers, in the order of the day.
const fardKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

/// The Friday prayer has its own jamaat time.
const jumuahKey = 'jumuah';

class AppSettings extends ChangeNotifier {
  AppSettings(this._p) {
    _read();
  }

  void _read() {
    themeMode = ThemeMode.values[_p.getInt('theme') ?? 0];
    reciterId = _p.getString('reciter') ?? 'alafasy';
    arabicSize = _p.getDouble('arabicSize') ?? 30;
    transSize = _p.getDouble('transSize') ?? 17;
    showUrdu = _p.getBool('showUrdu') ?? true;
    showEnglish = _p.getBool('showEnglish') ?? true;
    translationView = _p.getBool('translationView') ?? false;
    final m = _p.getString('method');
    method = CalculationMethod.values.firstWhere(
      (e) => e.name == m,
      orElse: () => CalculationMethod.karachi,
    );
    hanafi = _p.getBool('hanafi') ?? true;
    hijriOffset = _p.getInt('hijriOffset') ?? 0;
    bookmarks = (_p.getStringList('bookmarks') ?? []).toList();
    lang = AppLang.fromCode(_p.getString('lang'));
    L10n.lang = lang;
    countryCode = _p.getString('country');
    onboarded = _p.getBool('onboarded') ?? false;
    prayed = (_p.getStringList('prayed') ?? []).toSet();
    lastSurah = _p.getInt('lastSurah');
    lastAyah = _p.getInt('lastAyah');
    mushafPage = _p.getInt('mushafPage');
    extraTranslations = (_p.getStringList('extraTranslations') ?? []).toList();
    tafseerKey = _p.getString('tafseer');
    _hadithLang = _p.getString('hadithLang');
    prayerAlerts = _p.getBool('prayerAlerts') ?? false;
    alertPrayers = (_p.getStringList('alertPrayers') ??
            const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])
        .toList();
    takbirVoice = TakbirVoice.fromFile(_p.getString('takbirVoice'));
    _prayerVoices = {
      for (final k in fardKeys)
        if (_p.getString('azanVoice_$k') case final file?)
          k: TakbirVoice.fromFile(file),
    };
    mutedPrayers = {
      for (final k in fardKeys)
        if (_p.getBool('azanMute_$k') ?? false) k,
    };
    eventAlerts = _p.getBool('eventAlerts') ?? false;
    myEvents = _readMyEvents(_p.getString('myEvents'));
    quranReminder = _p.getBool('quranReminder') ?? false;
    quranHour = _p.getInt('quranHour') ?? 21;
    quranMinute = _p.getInt('quranMinute') ?? 0;
    prayerShift = {
      for (final k in fardKeys)
        if ((_p.getInt('shift_$k') ?? 0) != 0) k: _p.getInt('shift_$k')!,
    };
    jamaat = {
      for (final k in [...fardKeys, jumuahKey])
        if (_p.getInt('jamaat_$k') case final v?) k: v,
    };
    final lat = _p.getDouble('locLat');
    location = lat == null
        ? cityList.first
        : AppLocation(
            name: _cleanName(_p.getString('locName')),
            lat: lat,
            lon: _p.getDouble('locLon') ?? 0,
            utcOffsetHours: _p.getDouble('locOffset'),
          );
  }

  final SharedPreferences _p;

  /// Reads everything again, after data from the account was saved.
  void reload() => _save(_read, reschedule: true);

  /// False until the user picks a city or uses GPS. Prayer times are then for
  /// the first city of [cityList], which may not be where the user is.
  bool get hasLocation => _p.containsKey('locLat');

  /// Older versions saved "My location (34.17, 71.87)" as the name.
  static String _cleanName(String? saved) =>
      saved == null || saved.startsWith('My location')
      ? AppLocation.unnamed
      : saved;

  late ThemeMode themeMode;
  late String reciterId;
  late double arabicSize;
  late double transSize;
  late bool showUrdu;
  late bool showEnglish;
  late bool translationView;
  late CalculationMethod method;
  late bool hanafi;
  late int hijriOffset;
  late List<String> bookmarks; // "surah:ayah"
  late AppLang lang;
  String? countryCode;
  late bool onboarded;
  late Set<String> prayed; // "yyyy-mm-dd:fajr"
  late AppLocation location;
  int? lastSurah;
  int? lastAyah;
  int? mushafPage;
  late List<String> extraTranslations; // QuranEnc.com edition keys
  String? tafseerKey;

  /// Language of the hadith translations. Follows the app until one is chosen.
  AppLang get hadithLang =>
      _hadithLang == null ? lang : AppLang.fromCode(_hadithLang);
  String? _hadithLang;
  late bool prayerAlerts;
  late List<String> alertPrayers; // fard prayer keys that should notify
  /// What a prayer alert plays, unless the prayer has a voice of its own.
  late TakbirVoice takbirVoice;
  late Map<String, TakbirVoice> _prayerVoices;

  /// Fard prayer keys whose alert comes without sound.
  late Set<String> mutedPrayers;

  TakbirVoice voiceFor(String prayer) => _prayerVoices[prayer] ?? takbirVoice;

  /// Every prayer has the same voice.
  bool get oneVoice => fardKeys.map(voiceFor).toSet().length == 1;
  late bool eventAlerts; // Islamic days such as Eid ul-Fitr
  late List<MyEvent> myEvents; // written by the user in the Hijri calendar
  late bool quranReminder;
  late int quranHour;
  late int quranMinute;

  /// Minutes the user moved a prayer from its calculated time, to match their
  /// masjid. A prayer that was not moved has no entry.
  late Map<String, int> prayerShift;

  /// Jamaat times of the user's masjid, by prayer key or [jumuahKey]: minutes
  /// after midnight. Maghrib is minutes after the azan instead, because its
  /// jamaat follows the sunset and has no fixed clock time.
  late Map<String, int> jamaat;

  static const maxPrayerShift = 30;

  /// Set by the app; called when something that affects scheduled
  /// notifications changes (prayer inputs, alert toggles, reminder time).
  VoidCallback? onScheduleChanged;

  /// Set by the app; called when a prayer is marked or unmarked.
  VoidCallback? onPrayedChanged;

  void _save(void Function() change, {bool reschedule = false}) {
    change();
    notifyListeners();
    if (reschedule) onScheduleChanged?.call();
  }

  void setThemeMode(ThemeMode m) => _save(() {
    themeMode = m;
    _p.setInt('theme', m.index);
  });
  void setReciter(String id) => _save(() {
    reciterId = id;
    _p.setString('reciter', id);
  });
  void setArabicSize(double v) => _save(() {
    arabicSize = v;
    _p.setDouble('arabicSize', v);
  });
  void setTransSize(double v) => _save(() {
    transSize = v;
    _p.setDouble('transSize', v);
  });
  void setShowUrdu(bool v) => _save(() {
    showUrdu = v;
    _p.setBool('showUrdu', v);
  });
  void setShowEnglish(bool v) => _save(() {
    showEnglish = v;
    _p.setBool('showEnglish', v);
  });
  void setTranslationView(bool v) => _save(() {
    translationView = v;
    _p.setBool('translationView', v);
  });
  void toggleTranslation(String key) => _save(() {
    if (!extraTranslations.remove(key)) extraTranslations.add(key);
    _p.setStringList('extraTranslations', extraTranslations);
  });
  void setTafseer(String key) => _save(() {
    tafseerKey = key;
    _p.setString('tafseer', key);
  });
  void setHadithLang(AppLang l) => _save(() {
    _hadithLang = l.code;
    _p.setString('hadithLang', l.code);
  });
  void setMethod(CalculationMethod m) => _save(() {
    method = m;
    _p.setString('method', m.name);
  }, reschedule: true);
  void setHanafi(bool v) => _save(() {
    hanafi = v;
    _p.setBool('hanafi', v);
  }, reschedule: true);
  void setHijriOffset(int v) => _save(() {
    hijriOffset = v.clamp(-2, 2);
    _p.setInt('hijriOffset', hijriOffset);
  }, reschedule: true);

  void setPrayerShift(String key, int minutes) => _save(() {
    final m = minutes.clamp(-maxPrayerShift, maxPrayerShift);
    if (m == 0) {
      prayerShift.remove(key);
      _p.remove('shift_$key');
    } else {
      prayerShift[key] = m;
      _p.setInt('shift_$key', m);
    }
  }, reschedule: true);

  void resetPrayerShifts() => _save(() {
    for (final k in fardKeys) {
      _p.remove('shift_$k');
    }
    prayerShift.clear();
  }, reschedule: true);

  /// See [jamaat] for the unit. null removes the time.
  void setJamaat(String key, int? minutes) => _save(() {
    if (minutes == null) {
      jamaat.remove(key);
      _p.remove('jamaat_$key');
    } else {
      jamaat[key] = minutes;
      _p.setInt('jamaat_$key', minutes);
    }
  });

  void setLocation(AppLocation l) => _save(() {
    location = l;
    _p.setString('locName', l.name);
    _p.setDouble('locLat', l.lat);
    _p.setDouble('locLon', l.lon);
    if (l.utcOffsetHours == null) {
      _p.remove('locOffset');
    } else {
      _p.setDouble('locOffset', l.utcOffsetHours!);
    }
  }, reschedule: true);

  /// Names a GPS [at] once its city is known. Does nothing if the user has
  /// chosen another location in the meantime.
  void namePlace(AppLocation at, {String? city, String? country}) {
    if (location.lat != at.lat || location.lon != at.lon) return;
    // Only fills in the label; method and Asr school stay as chosen.
    if (countryCode == null && countryByCode(country) != null) {
      countryCode = country;
      _p.setString('country', country!);
    }
    if (city == null) {
      notifyListeners();
      return;
    }
    setLocation(
      AppLocation(
        name: city,
        lat: at.lat,
        lon: at.lon,
        utcOffsetHours: at.utcOffsetHours,
      ),
    );
  }

  void setPrayerAlerts(bool v) => _save(() {
    prayerAlerts = v;
    _p.setBool('prayerAlerts', v);
  }, reschedule: true);
  void toggleAlertPrayer(String key) => _save(() {
    if (!alertPrayers.remove(key)) alertPrayers.add(key);
    _p.setStringList('alertPrayers', alertPrayers);
  }, reschedule: true);

  /// Gives every prayer this voice. Muted prayers stay muted.
  void setTakbirVoice(TakbirVoice v) => _save(() {
    takbirVoice = v;
    _p.setString('takbirVoice', v.file);
    _prayerVoices.clear();
    for (final k in fardKeys) {
      _p.remove('azanVoice_$k');
    }
  }, reschedule: true);

  /// Gives one prayer its own voice, and makes sure that it is heard.
  void setPrayerVoice(String prayer, TakbirVoice v) => _save(() {
    _prayerVoices[prayer] = v;
    _p.setString('azanVoice_$prayer', v.file);
    _setAlert(prayer, on: true);
    _setMuted(prayer, false);
  }, reschedule: true);

  /// The alert of a muted prayer still comes, without sound.
  void setPrayerMuted(String prayer, bool muted) => _save(() {
    _setAlert(prayer, on: true);
    _setMuted(prayer, muted);
  }, reschedule: true);

  void turnOffAlert(String prayer) =>
      _save(() => _setAlert(prayer, on: false), reschedule: true);

  void _setMuted(String prayer, bool muted) {
    if (muted) {
      mutedPrayers.add(prayer);
      _p.setBool('azanMute_$prayer', true);
    } else {
      mutedPrayers.remove(prayer);
      _p.remove('azanMute_$prayer');
    }
  }

  void _setAlert(String prayer, {required bool on}) {
    if (alertPrayers.contains(prayer) == on) return;
    on ? alertPrayers.add(prayer) : alertPrayers.remove(prayer);
    _p.setStringList('alertPrayers', alertPrayers);
  }

  void setEventAlerts(bool v) => _save(() {
    eventAlerts = v;
    _p.setBool('eventAlerts', v);
  }, reschedule: true);
  static List<MyEvent> _readMyEvents(String? saved) {
    try {
      return [
        for (final e in jsonDecode(saved ?? '[]') as List)
          if (MyEvent.fromJson(e) case final event?) event,
      ];
    } on FormatException {
      return [];
    }
  }

  void _setMyEvents(List<MyEvent> events) => _save(() {
    myEvents = events;
    _p.setString('myEvents', jsonEncode([for (final e in events) e.toJson()]));
  }, reschedule: true);

  /// Adds [event], or replaces the saved one with the same id.
  void saveMyEvent(MyEvent event) {
    if (event.id != 0) {
      _setMyEvents([for (final e in myEvents) e.id == event.id ? event : e]);
      return;
    }
    final last = myEvents.fold(0, (max, e) => e.id > max ? e.id : max);
    _setMyEvents([...myEvents, event.withId(last + 1)]);
  }

  void deleteMyEvent(int id) =>
      _setMyEvents([for (final e in myEvents) if (e.id != id) e]);

  void setQuranReminder(bool v) => _save(() {
    quranReminder = v;
    _p.setBool('quranReminder', v);
  }, reschedule: true);
  void setQuranTime(int h, int m) => _save(() {
    quranHour = h;
    quranMinute = m;
    _p.setInt('quranHour', h);
    _p.setInt('quranMinute', m);
  }, reschedule: true);

  /// Changes the app language. The Quran translation follows it.
  void setLang(AppLang l) => _save(() {
    final before = editionForLanguage(lang.code);
    if (l != lang) extraTranslations.remove(before?.key);
    lang = l;
    L10n.lang = l;
    _p.setString('lang', l.code);
    _followLanguage();
  }, reschedule: true);

  /// Turns on the Quran translation of [lang] and turns the bundled ones for
  /// other languages off. A language without its own edition gets the English
  /// one; Arabic needs none.
  void _followLanguage() {
    final edition = editionForLanguage(lang.code);
    showUrdu = lang == AppLang.ur;
    showEnglish = !showUrdu && lang != AppLang.ar && edition == null;
    if (edition != null && !extraTranslations.contains(edition.key)) {
      extraTranslations.add(edition.key);
    }
    _p.setBool('showUrdu', showUrdu);
    _p.setBool('showEnglish', showEnglish);
    _p.setStringList('extraTranslations', extraTranslations);
  }

  /// Applies a country: the usual calculation method and Asr school, and [city].
  /// Without a city it starts at the capital, so ask for the city right after.
  void setCountry(Country c, {AppLocation? city}) {
    countryCode = c.code;
    _p.setString('country', c.code);
    method = c.method;
    _p.setString('method', c.method.name);
    hanafi = c.hanafi;
    _p.setBool('hanafi', c.hanafi);
    setLocation(
      city ??
          AppLocation(
            name: c.label,
            lat: c.lat,
            lon: c.lon,
            utcOffsetHours: c.utcOffsetHours,
          ),
    );
  }

  void completeOnboarding() => _save(() {
    onboarded = true;
    _p.setBool('onboarded', true);
    // Lock in the chosen language (also when the default English was kept) and its translation.
    _p.setString('lang', lang.code);
    _followLanguage();
  });

  // ── Daily prayer tracker
  static String _dk(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  bool isPrayed(DateTime day, String key) => prayed.contains('${_dk(day)}:$key');
  int prayedCount(DateTime day) => const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'].where((k) => isPrayed(day, k)).length;

  void togglePrayed(DateTime day, String key) =>
      _setPrayed(day, [key], !isPrayed(day, key));

  void markPrayed(DateTime day, Iterable<String> keys) =>
      _setPrayed(day, keys, true);

  void _setPrayed(DateTime day, Iterable<String> keys, bool value) {
    _save(() {
      final marks = keys.map((k) => '${_dk(day)}:$k');
      value ? prayed.addAll(marks) : prayed.removeAll(marks.toList());
      _p.setStringList('prayed', prayed.toList());
    });
    onPrayedChanged?.call();
  }

  void setLastRead(int surah, int ayah) {
    lastSurah = surah;
    lastAyah = ayah;
    _p.setInt('lastSurah', surah);
    _p.setInt('lastAyah', ayah);
    // No notify: called while scrolling; home refreshes when it is rebuilt.
  }

  void setMushafPage(int page) {
    mushafPage = page;
    _p.setInt('mushafPage', page);
    // No notify, like setLastRead: an open page must not be rebuilt by it.
  }

  bool isBookmarked(int surah, int ayah) => bookmarks.contains('$surah:$ayah');

  void toggleBookmark(int surah, int ayah) => _save(() {
    final k = '$surah:$ayah';
    if (!bookmarks.remove(k)) bookmarks.add(k);
    _p.setStringList('bookmarks', bookmarks);
  });
}
