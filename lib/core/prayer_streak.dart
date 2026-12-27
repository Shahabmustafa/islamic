import 'l10n.dart';
import 'prayer_service.dart';
import 'settings.dart';

enum StreakStatus {
  /// Nothing to count yet.
  none,

  /// Alive, and today is not complete yet.
  open,

  /// All five prayers of today are marked.
  complete,

  /// Alive after midnight: Isha of yesterday is not marked, but its time lasts
  /// until Fajr.
  ishaOpen,

  /// A prayer of today ended without a mark.
  brokenToday,

  /// Yesterday ended with a prayer that was not marked.
  brokenYesterday,
}

/// Days in a row on which all five prayers were marked.
///
/// One prayer whose time ends without a mark breaks it at once. A mark made
/// later, for a prayer that was prayed on time, brings it back: today's on Home
/// and yesterday's until today is over.
class PrayerStreak {
  const PrayerStreak(this.status, this.days, [this.missed = const []]);

  final StreakStatus status;
  final int days;

  /// Keys of the prayers that broke it, or that are still open for yesterday.
  final List<String> missed;

  bool get isBroken =>
      status == StreakStatus.brokenToday ||
      status == StreakStatus.brokenYesterday;

  /// One line for the launcher widget, empty when there is nothing to show.
  String get label => isBroken
      ? 'Streak broken'
      : days > 0
      ? '$days-day streak'
      : '';
}

const _keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// The real moment at which the time of each prayer of [day] ends.
Map<String, DateTime> _ends(AppSettings s, DateTime day) {
  final offset = s.location.utcOffset ?? Duration.zero;
  return computePrayerLimits(
    s,
    day,
  ).ends.map((key, wall) => MapEntry(key, wall.subtract(offset)));
}

/// Complete days in a row, ending with [day].
int _run(AppSettings s, DateTime day) {
  var n = 0;
  while (s.prayedCount(_addDays(day, -n)) == 5) {
    n++;
  }
  return n;
}

PrayerStreak prayerStreakAt(AppSettings s, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = _addDays(today, -1);
  List<String> unmarked(DateTime day) => [
    for (final k in _keys)
      if (!s.isPrayed(day, k)) k,
  ];

  final openYesterday = unmarked(yesterday);
  final ishaOpen =
      openYesterday.length == 1 &&
      openYesterday.single == 'isha' &&
      now.isBefore(_ends(s, yesterday)['isha']!);
  final before = _run(s, ishaOpen ? _addDays(yesterday, -1) : yesterday);

  final openToday = unmarked(today);
  if (openToday.isEmpty) {
    return PrayerStreak(StreakStatus.complete, before + 1);
  }
  final ends = _ends(s, today);
  final missed = [
    for (final k in openToday)
      if (!ends[k]!.isAfter(now)) k,
  ];
  if (missed.isNotEmpty && before > 0) {
    return PrayerStreak(StreakStatus.brokenToday, 0, missed);
  }
  if (ishaOpen) {
    return PrayerStreak(StreakStatus.ishaOpen, before, openYesterday);
  }
  if (openYesterday.isNotEmpty &&
      (openYesterday.length < 5 || _run(s, _addDays(yesterday, -1)) > 0)) {
    return PrayerStreak(StreakStatus.brokenYesterday, 0, openYesterday);
  }
  return PrayerStreak(
    before > 0 ? StreakStatus.open : StreakStatus.none,
    before,
  );
}

/// What the launcher widget shows from now on if nothing more is marked, so that
/// it can break the streak on time while the app is closed. One line per change:
/// `epochMillis|text`.
String encodeStreak(AppSettings s, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final moments = [
    for (var d = -1; d <= 2; d++) ...[
      _addDays(today, d),
      ..._ends(s, _addDays(today, d)).values,
    ],
  ].where((t) => t.isAfter(now)).toList()..sort();

  final lines = <String>[];
  String? last;
  for (final t in [now, ...moments]) {
    final label = tr(prayerStreakAt(s, t.toLocal()).label);
    if (label == last) continue;
    last = label;
    lines.add('${t.millisecondsSinceEpoch}|$label');
  }
  return lines.join('\n');
}
