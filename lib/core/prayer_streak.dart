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
    for (final k in prayerKeys)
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

/// The streak as the leaderboard counts it: its last complete day, and until
/// when it stands without another one. Null when there is none.
///
/// The list is kinder than [prayerStreakAt]: a missed mark takes a user off it
/// only when the whole day is over. Many tick their prayers in the evening, and
/// would otherwise leave the list every morning.
({DateTime lastDay, DateTime until})? listedStreak(
  AppSettings s,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  // Two days back: Isha of yesterday can still be prayed after midnight.
  for (var back = 0; back <= 2; back++) {
    final day = _addDays(today, -back);
    if (s.prayedCount(day) < prayerKeys.length) continue;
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
    final full = [
      for (final e in counts.entries)
        if (e.value == prayerKeys.length) DateTime.parse(e.key),
    ]..sort();
    var run = 0;
    for (final (i, day) in full.indexed) {
      run = i > 0 && _addDays(full[i - 1], 1) == day ? run + 1 : 1;
      if (run > longest) longest = run;
    }
    points = full.length;
  }

  final AppSettings _s;
  final DateTime _now;

  /// The first mark ever made, as [_order].
  String? _first;

  /// One for every day with all five prayers.
  late final int points;

  /// Most days in a row.
  int longest = 0;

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
