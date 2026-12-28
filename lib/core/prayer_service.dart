import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';

import 'settings.dart';
import 'app_icons.dart';

class PrayerEntry {
  const PrayerEntry({
    required this.key,
    required this.name,
    required this.urdu,
    required this.arabic,
    required this.icon,
    required this.wall,
    required this.instant,
    required this.isFard,
    DateTime? calculated,
  }) : calculated = calculated ?? wall;

  final String key;
  final String name;
  final String urdu;
  final String arabic;
  final String icon;

  /// Clock time at the chosen location (use .hour/.minute only), including the
  /// minutes the user moved it by.
  final DateTime wall;

  /// [wall] before the user moved it.
  final DateTime calculated;

  /// The real moment in time, safe to compare with DateTime.now().
  final DateTime instant;
  final bool isFard;
}

class PrayerDay {
  PrayerDay(this.date, this.entries);
  final DateTime date;
  final List<PrayerEntry> entries;

  List<PrayerEntry> get fard => entries.where((e) => e.isFard).toList();

  PrayerEntry byKey(String k) => entries.firstWhere((e) => e.key == k);

  /// Next obligatory prayer today, or null when Isha has passed.
  PrayerEntry? nextFard(DateTime now) {
    for (final e in fard) {
      if (e.instant.isAfter(now)) return e;
    }
    return null;
  }

  /// The prayer whose time we are currently in. Null before Fajr, and between
  /// sunrise and Dhuhr: sunrise ends Fajr and is not a prayer itself.
  PrayerEntry? current(DateTime now) {
    PrayerEntry? cur;
    for (final e in entries) {
      if (!e.instant.isAfter(now)) cur = e;
    }
    return cur != null && cur.isFard ? cur : null;
  }
}

PrayerDay computePrayerDay(AppSettings s, DateTime date) {
  final loc = s.location;
  final params = s.method.getParameters()
    ..madhab = s.hanafi ? Madhab.hanafi : Madhab.shafi;
  final off = loc.utcOffset;
  final pt = PrayerTimes(
    Coordinates(loc.lat, loc.lon),
    DateComponents(date.year, date.month, date.day),
    params,
    utcOffset: off,
  );

  DateTime? previous;
  PrayerEntry make(
    String key,
    String name,
    String urdu,
    String ar,
    String icon,
    DateTime calculated,
    bool fard,
  ) {
    var t = calculated.add(Duration(minutes: s.prayerShift[key] ?? 0));
    // Moving two prayers toward each other must not swap their order.
    final before = previous;
    if (before != null && !t.isAfter(before)) {
      t = before.add(const Duration(minutes: 1));
    }
    previous = t;
    // With a fixed offset adhan returns UTC-labelled wall-clock values.
    final instant = off == null ? t : t.subtract(off);
    return PrayerEntry(
      key: key,
      name: name,
      urdu: urdu,
      arabic: ar,
      icon: icon,
      wall: t,
      instant: instant,
      isFard: fard,
      calculated: calculated,
    );
  }

  return PrayerDay(date, [
    make(
      'fajr',
      'Fajr',
      'فجر',
      'الفجر',
      AppIcons.nightlightRound,
      pt.fajr,
      true,
    ),
    make(
      'sunrise',
      'Sunrise',
      'طلوعِ آفتاب',
      'الشروق',
      AppIcons.lightModeOutlined,
      pt.sunrise,
      false,
    ),
    make('dhuhr', 'Dhuhr', 'ظہر', 'الظهر', AppIcons.wbSunny, pt.dhuhr, true),
    make('asr', 'Asr', 'عصر', 'العصر', AppIcons.wbSunnyOutlined, pt.asr, true),
    make(
      'maghrib',
      'Maghrib',
      'مغرب',
      'المغرب',
      AppIcons.wbTwilight,
      pt.maghrib,
      true,
    ),
    make('isha', 'Isha', 'عشاء', 'العشاء', AppIcons.darkMode, pt.isha, true),
  ]);
}

/// Next obligatory prayer from now, rolling over to tomorrow's Fajr after Isha.
PrayerEntry nextPrayerFrom(AppSettings s, DateTime now) {
  final today = computePrayerDay(s, now);
  return today.nextFard(now) ??
      computePrayerDay(s, now.add(const Duration(days: 1))).byKey('fajr');
}

/// When the prayers of a day end, and when a fast on that day starts and ends.
/// All are clock times at the chosen location, like [PrayerEntry.wall].
///
/// Each prayer ends when the next one begins, Fajr at sunrise and Isha at the
/// next Fajr. Sources are listed in features/prayer/prayer_ends_sheet.dart.
///
/// Moving a prayer to match a masjid does not move the sun. So every limit takes
/// the safer of the astronomical time and the time shown: prayers and sehri
/// never end later than the sun says, and iftar is never earlier.
class PrayerLimits {
  const PrayerLimits({
    required this.starts,
    required this.ends,
    required this.midnight,
    required this.iftar,
  });

  /// Earliest valid time of each obligatory prayer.
  final Map<String, DateTime> starts;
  final Map<String, DateTime> ends;

  /// Halfway between sunset and the next Fajr.
  final DateTime midnight;
  final DateTime iftar;

  /// The fast begins when the time of Fajr begins.
  DateTime get sehriEnds => starts['fajr']!;
}

DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

/// The times the sun gives, without the safety minutes that some methods add
/// and without the user's own changes.
PrayerTimes _sunTimes(AppSettings s, DateTime date) {
  final params = s.method.getParameters()
    ..madhab = s.hanafi ? Madhab.hanafi : Madhab.shafi
    ..methodAdjustments = PrayerAdjustments()
    ..maghribAngle = null;
  if (params.ishaInterval > 0) {
    // Umm al-Qura and Qatar put Isha 90 minutes after Maghrib. In Arabia the
    // twilight, which ends the time of Maghrib, is over before that.
    params
      ..ishaInterval = 0
      ..ishaAngle = 17;
  }
  return PrayerTimes(
    Coordinates(s.location.lat, s.location.lon),
    DateComponents(date.year, date.month, date.day),
    params,
    utcOffset: s.location.utcOffset,
  );
}

PrayerLimits computePrayerLimits(AppSettings s, DateTime date) {
  final tomorrow = DateTime(date.year, date.month, date.day + 1);
  final sun = _sunTimes(s, date);
  final sunTomorrow = _sunTimes(s, tomorrow);
  final day = computePrayerDay(s, date);
  DateTime shown(String key) => day.byKey(key).wall;
  final nextFajr = computePrayerDay(s, tomorrow).byKey('fajr').wall;

  return PrayerLimits(
    starts: {
      'fajr': _earlier(sun.fajr, shown('fajr')),
      'dhuhr': _earlier(sun.dhuhr, shown('dhuhr')),
      'asr': _earlier(sun.asr, shown('asr')),
      'maghrib': _earlier(sun.maghrib, shown('maghrib')),
      'isha': _earlier(sun.isha, shown('isha')),
    },
    ends: {
      'fajr': _earlier(sun.sunrise, shown('sunrise')),
      'dhuhr': _earlier(sun.asr, shown('asr')),
      'asr': _earlier(sun.maghrib, shown('maghrib')),
      'maghrib': _earlier(sun.isha, shown('isha')),
      'isha': _earlier(sunTomorrow.fajr, nextFajr),
    },
    midnight: sun.maghrib.add(sunTomorrow.fajr.difference(sun.maghrib) ~/ 2),
    iftar: _later(sun.maghrib, shown('maghrib')),
  );
}

/// A congregation at the user's masjid.
class JamaatTime {
  const JamaatTime({
    required this.wall,
    required this.isJumuah,
    required this.fits,
  });

  final DateTime wall;
  final bool isJumuah;

  /// False when [wall] is outside the time of its prayer, for example because
  /// the masjid has changed its timetable since the user typed it in.
  final bool fits;
}

/// The jamaat of [key] on [date], or null when the user has not entered one.
/// On a Friday the Dhuhr jamaat is Jumu'ah.
JamaatTime? jamaatFor(AppSettings s, DateTime date, String key) {
  final isJumuah = key == 'dhuhr' && date.weekday == DateTime.friday;
  return _jamaat(s, date, key, isJumuah: isJumuah);
}

/// Jumu'ah as it would be on [date], whatever its weekday.
JamaatTime? jumuahOn(AppSettings s, DateTime date) =>
    _jamaat(s, date, 'dhuhr', isJumuah: true);

JamaatTime? _jamaat(
  AppSettings s,
  DateTime date,
  String key, {
  required bool isJumuah,
}) {
  final minutes = s.jamaat[isJumuah ? jumuahKey : key];
  if (minutes == null) return null;
  final start = computePrayerDay(s, date).byKey(key).wall;
  final DateTime wall;
  if (key == 'maghrib') {
    wall = start.add(Duration(minutes: minutes));
  } else {
    // Late Isha in a northern summer can be after midnight.
    final day = date.day + (key == 'isha' && minutes < 12 * 60 ? 1 : 0);
    // Same kind of DateTime as the prayer times, so that they can be compared.
    wall = start.isUtc
        ? DateTime.utc(date.year, date.month, day, 0, minutes)
        : DateTime(date.year, date.month, day, 0, minutes);
  }
  final limits = computePrayerLimits(s, date);
  return JamaatTime(
    wall: wall,
    isJumuah: isJumuah,
    fits:
        !wall.isBefore(limits.starts[key]!) && wall.isBefore(limits.ends[key]!),
  );
}

String fmtCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final sec = d.inSeconds % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

// ───────────────────────── Hijri ─────────────────────────

const hijriMonthsEn = [
  'Muharram',
  'Safar',
  'Rabi al-Awwal',
  'Rabi al-Thani',
  'Jumada al-Awwal',
  'Jumada al-Thani',
  'Rajab',
  'Shaban',
  'Ramadan',
  'Shawwal',
  'Dhul Qadah',
  'Dhul Hijjah',
];
const hijriMonthsUr = [
  'محرم',
  'صفر',
  'ربیع الاول',
  'ربیع الثانی',
  'جمادی الاولیٰ',
  'جمادی الثانیہ',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدہ',
  'ذو الحجہ',
];

HijriCalendar hijriFor(DateTime d, int offsetDays) => HijriCalendar.fromDate(
  DateTime(d.year, d.month, d.day).add(Duration(days: offsetDays)),
);

class IslamicEvent {
  const IslamicEvent(
    this.name,
    this.urdu,
    this.month,
    this.day, {
    this.isNight = false,
  });
  final String name;
  final String urdu;
  final int month;
  final int day;

  /// Observed in the night that begins at the Maghrib before the date.
  final bool isNight;
}

const islamicEvents = <IslamicEvent>[
  IslamicEvent('Islamic New Year', 'اسلامی نیا سال', 1, 1),
  IslamicEvent('Day of Ashura', 'یومِ عاشورہ', 1, 10),
  IslamicEvent('First of Ramadan', 'آغازِ رمضان', 9, 1),
  IslamicEvent(
    'Laylat al-Qadr (27th night, traditionally)',
    'شبِ قدر (27ویں رات)',
    9,
    27,
    isNight: true,
  ),
  IslamicEvent('Eid ul-Fitr', 'عید الفطر', 10, 1),
  IslamicEvent('Day of Arafah', 'یومِ عرفہ', 12, 9),
  IslamicEvent('Eid ul-Adha', 'عید الاضحیٰ', 12, 10),
];

class UpcomingEvent {
  const UpcomingEvent(this.event, this.date, this.daysAway);
  final IslamicEvent event;
  final DateTime date;
  final int daysAway;
}

/// Finds the next [count] events by scanning forward day by day (Hijri year is ~354 days).
List<UpcomingEvent> upcomingEvents(
  DateTime from,
  int offsetDays, {
  int count = 3,
}) {
  final out = <UpcomingEvent>[];
  final start = DateTime(from.year, from.month, from.day);
  for (var i = 0; i < 400 && out.length < count; i++) {
    final day = start.add(Duration(days: i));
    final h = hijriFor(day, offsetDays);
    for (final e in islamicEvents) {
      if (e.month == h.hMonth && e.day == h.hDay) {
        out.add(UpcomingEvent(e, day, i));
      }
    }
  }
  return out;
}
