import 'package:hijri/hijri_calendar.dart';

import 'prayer_service.dart';

/// Gregorian date of a Hijri day, after the user's Hijri adjustment.
/// The inverse of [hijriFor].
DateTime gregorianFor(int year, int month, int day, int offsetDays) {
  final g = HijriCalendar().hijriToGregorian(year, month, day);
  return DateTime(g.year, g.month, g.day - offsetDays);
}

/// Whole days from [from] to [to], also across a daylight saving change.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// An event the user wrote in the Hijri calendar.
class MyEvent {
  const MyEvent({
    required this.id,
    required this.title,
    required this.month,
    required this.day,
    this.year,
    this.remind = false,
  });

  /// 0 until the event is saved for the first time.
  final int id;
  final String title;
  final int month;
  final int day;

  /// Hijri year of an event that happens once; null when it returns every year.
  final int? year;

  /// Notify at 7 in the morning of the day.
  final bool remind;

  bool get yearly => year == null;

  MyEvent withId(int id) => MyEvent(
    id: id,
    title: title,
    month: month,
    day: day,
    year: year,
    remind: remind,
  );

  /// The day of [month] it is shown on in [hijriYear], or null when it does not
  /// fall in that year. Day 30 moves to 29 in a month that has only 29 days.
  int? dayIn(int hijriYear) {
    if (year != null && year != hijriYear) return null;
    final length = HijriCalendar().getDaysInMonth(hijriYear, month);
    return day > length ? length : day;
  }

  /// The first date on or after [from]. An event that happens once keeps its
  /// date after it has passed.
  DateTime nextDate(DateTime from, int offsetDays) {
    DateTime inYear(int y) => gregorianFor(y, month, dayIn(y)!, offsetDays);
    if (year case final y?) return inYear(y);
    final thisYear = hijriFor(from, offsetDays).hYear;
    final date = inYear(thisYear);
    return daysBetween(from, date) < 0 ? inYear(thisYear + 1) : date;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'month': month,
    'day': day,
    if (year != null) 'year': year,
    'remind': remind,
  };

  /// Null when [json] is not a valid event.
  static MyEvent? fromJson(Object? json) => switch (json) {
    {
      'id': final int id,
      'title': final String title,
      'month': final int month,
      'day': final int day,
    }
        when month >= 1 && month <= 12 && day >= 1 && day <= 30 =>
      MyEvent(
        id: id,
        title: title,
        month: month,
        day: day,
        year: json['year'] as int?,
        remind: json['remind'] == true,
      ),
    _ => null,
  };
}

/// Coming events first, by date; then those that have passed, newest first.
List<({MyEvent event, DateTime date, int daysAway})> myEventsByDate(
  List<MyEvent> events,
  DateTime now,
  int offsetDays,
) {
  final out = [
    for (final e in events)
      () {
        final date = e.nextDate(now, offsetDays);
        return (event: e, date: date, daysAway: daysBetween(now, date));
      }(),
  ];
  out.sort((a, b) {
    final aPast = a.daysAway < 0, bPast = b.daysAway < 0;
    if (aPast != bPast) return aPast ? 1 : -1;
    return aPast
        ? b.daysAway.compareTo(a.daysAway)
        : a.daysAway.compareTo(b.daysAway);
  });
  return out;
}
