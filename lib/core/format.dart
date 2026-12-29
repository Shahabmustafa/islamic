/// Eastern Arabic-Indic digits for ayah numbers.
String arabicDigits(int n) {
  const d = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

String two(int n) => n.toString().padLeft(2, '0');

/// Length of a recording, "4:07" or "1:02:09".
String fmtLength(Duration d) => d.inHours > 0
    ? '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}'
    : '${d.inMinutes}:${two(d.inSeconds % 60)}';

/// 12-hour clock, e.g. "5:03 AM".
String fmtTime(DateTime t) => '${fmtClock(t)} ${t.hour < 12 ? 'AM' : 'PM'}';

/// 12-hour clock without AM/PM, for narrow columns.
String fmtClock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  // LRM keeps "12:34 PM" in reading order inside right-to-left (Urdu) text.
  return '\u200E$h:${two(t.minute)}';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday', //
];

/// "8 Feb 2027". Never 8/2/2027, which can be read as 2 August.
String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// An Islamic night starts at the Maghrib before its date:
/// "Night of 5 to 6 Mar 2027".
String fmtNight(DateTime d) {
  final eve = DateTime(d.year, d.month, d.day - 1);
  final from = eve.month == d.month
      ? '${eve.day}'
      : '${eve.day} ${_months[eve.month - 1]}';
  return 'Night of $from to ${fmtDate(d)}';
}

/// "in 1 hour 58 minutes".
String fmtUntil(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h <= 0 && m <= 0) return 'in less than a minute';
  final hours = h == 0 ? '' : '$h ${h == 1 ? 'hour' : 'hours'}';
  final minutes = m == 0 ? '' : '$m ${m == 1 ? 'minute' : 'minutes'}';
  return 'in ${[hours, minutes].where((e) => e.isNotEmpty).join(' ')}';
}

/// "1,825"
String fmtDays(int n) => n == 1 ? '1 day' : '$n days';

String fmtPrayers(int n) => n == 1 ? '1 prayer' : '${fmtCount(n)} prayers';

String fmtCount(int n) =>
    '$n'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
