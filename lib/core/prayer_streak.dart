import 'l10n.dart';
import 'prayer_service.dart';
import 'settings.dart';

enum StreakStatus {
  /// Nothing to count yet.
  none,

  /// Alive, and no prayer of today is marked yet.
  open,

  /// A prayer of today is marked, so today is counted.
  counted,

  /// Alive after midnight: no prayer of yesterday is marked, but the time of
  /// its Isha lasts until Fajr.
  ishaOpen,

  /// Yesterday ended without a single mark.
  broken,
}

/// Days in a row on which at least one prayer was marked.
///
/// Only a day without any mark breaks it, once the time of its Isha is over. A
/// mark made later, for a prayer that was prayed, brings it back.
class PrayerStreak {
  const PrayerStreak(this.status, this.days);

  final StreakStatus status;
  final int days;

  bool get isBroken => status == StreakStatus.broken;

  /// One line for the launcher widget, empty when there is nothing to show.
  String get label => isBroken
      ? 'Streak broken'
      : days > 0
      ? '$days-day streak'
      : '';
}

const prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// The real moment at which the time of each prayer of [day] ends.
Map<String, DateTime> _ends(AppSettings s, DateTime day) {
  final offset = s.location.utcOffset ?? Duration.zero;
  return computePrayerLimits(
    s,
    day,
  ).ends.map((key, wall) => MapEntry(key, wall.subtract(offset)));
}

/// Days in a row with a mark, ending with [day].
int _run(AppSettings s, DateTime day) {
  var n = 0;
  while (s.prayedCount(_addDays(day, -n)) > 0) {
    n++;
  }
  return n;
}

PrayerStreak prayerStreakAt(AppSettings s, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = _addDays(today, -1);

  final untilToday = _run(s, today);
  if (untilToday > 0) return PrayerStreak(StreakStatus.counted, untilToday);

  final untilYesterday = _run(s, yesterday);
  if (untilYesterday > 0) {
    return PrayerStreak(StreakStatus.open, untilYesterday);
  }

  final before = _run(s, _addDays(yesterday, -1));
  if (before == 0) return const PrayerStreak(StreakStatus.none, 0);
  return now.isBefore(_ends(s, yesterday)['isha']!)
      ? PrayerStreak(StreakStatus.ishaOpen, before)
      : const PrayerStreak(StreakStatus.broken, 0);
}

/// The streak as the leaderboard counts it: its last day with a mark, and until
/// when it stands without another one. Null when there is none.
({DateTime lastDay, DateTime until})? listedStreak(
  AppSettings s,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  // Two days back: Isha of yesterday can still be prayed after midnight.
  for (var back = 0; back <= 2; back++) {
    final day = _addDays(today, -back);
    if (s.prayedCount(day) == 0) continue;
    final until = _ends(s, _addDays(day, 1))['isha']!;
    return until.isAfter(now) ? (lastDay: day, until: until) : null;
  }
  return null;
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

/// How a prayer of a day stands in the history.
enum PrayerMark {
  prayed,

  /// Its time ended without a mark.
  qaza,

  /// It has begun and its time is not over.
  open,
  upcoming,

  /// Before the first mark ever made, when the app was not in use yet.
  untracked,
}

/// The days behind the streak. It is worked out from the marks alone, so there
/// is nothing else to save or to sync.
class PrayerHistory {
  PrayerHistory(this._s, this._now) {
    final counts = <String, int>{};
    for (final mark in _s.prayed) {
      final day = mark.substring(0, 10);
      counts[day] = (counts[day] ?? 0) + 1;
      final order = _order(day, mark.substring(11));
      if (_first == null || order.compareTo(_first!) < 0) _first = order;
    }
    final days = [for (final day in counts.keys) DateTime.parse(day)]..sort();
    var run = 0;
    for (final (i, day) in days.indexed) {
      run = i > 0 && _addDays(days[i - 1], 1) == day ? run + 1 : 1;
      if (run > longest) longest = run;
    }
    points = counts.values.where((n) => n == prayerKeys.length).length;
  }

  final AppSettings _s;
  final DateTime _now;

  /// The first mark ever made, as [_order].
  String? _first;

  /// One for every day with all five prayers.
  late final int points;

  /// Most days in a row with at least one prayer.
  int longest = 0;

  /// Every prayer ever marked.
  int get total => _s.prayed.length;

  late final DateTime today = DateTime(_now.year, _now.month, _now.day);
  late final _todayTimes = computePrayerDay(_s, today);
  late final _endsToday = _ends(_s, today);
  late final _ishaEndYesterday = _ends(_s, _addDays(today, -1))['isha']!;

  static String _order(String day, String key) =>
      '$day${prayerKeys.indexOf(key)}';

  PrayerMark markOf(DateTime day, String key) {
    if (_s.isPrayed(day, key)) return PrayerMark.prayed;
    if (day.isAfter(today)) return PrayerMark.upcoming;
    if (day == today) {
      if (_todayTimes.byKey(key).instant.isAfter(_now)) {
        return PrayerMark.upcoming;
      }
      if (_endsToday[key]!.isAfter(_now)) return PrayerMark.open;
    } else if (key == 'isha' &&
        day == _addDays(today, -1) &&
        _ishaEndYesterday.isAfter(_now)) {
      return PrayerMark.open;
    }
    final first = _first;
    final order = _order(day.toIso8601String().substring(0, 10), key);
    return first == null || order.compareTo(first) < 0
        ? PrayerMark.untracked
        : PrayerMark.qaza;
  }

  List<PrayerMark> marksOf(DateTime day) => [
    for (final k in prayerKeys) markOf(day, k),
  ];
}
