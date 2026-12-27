import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import '../../core/ui.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';

import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';

class HijriScreen extends StatefulWidget {
  const HijriScreen({super.key});

  @override
  State<HijriScreen> createState() => _HijriScreenState();
}

class _HijriScreenState extends State<HijriScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final off = context.read<AppSettings>().hijriOffset;
    final h = hijriFor(DateTime.now(), off);
    _year = h.hYear;
    _month = h.hMonth;
  }

  void _shift(int d) => setState(() {
    _month += d;
    if (_month > 12) {
      _month = 1;
      _year++;
    } else if (_month < 1) {
      _month = 12;
      _year--;
    }
  });

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cs = Theme.of(context).colorScheme;
    final cal = HijriCalendar();
    final len = cal.getDaysInMonth(_year, _month);
    // Gregorian date of day 1 (undo the user's day adjustment).
    final first = cal
        .hijriToGregorian(_year, _month, 1)
        .subtract(Duration(days: s.hijriOffset));
    final lead = first.weekday - 1;
    final today = hijriFor(DateTime.now(), s.hijriOffset);
    final upcoming = upcomingEvents(DateTime.now(), s.hijriOffset, count: 5);

    return Scaffold(
      appBar: AppBar(title: const Text('Hijri Calendar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: AppIcon(chevStart(context)),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${hijriMonthsEn[_month - 1]} $_year AH',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hijriMonthsUr[_month - 1],
                      style: TextStyle(
                        fontFamily: kUrduFont,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: AppIcon(chevEnd(context)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final d in _days)
                Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.95,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (var d = 1; d <= len; d++)
                _DayCell(
                  hijriDay: d,
                  greg: first.add(Duration(days: d - 1)),
                  isToday:
                      _year == today.hYear &&
                      _month == today.hMonth &&
                      d == today.hDay,
                  hasEvent: islamicEvents.any(
                    (e) => e.month == _month && e.day == d,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Upcoming events',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final u in upcoming)
            Card(
              child: ListTile(
                leading: const AppIcon(AppIcons.event, color: Brand.gold),
                title: Text(
                  u.event.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${L10n.isUr ? '' : '${u.event.urdu}\n'}${u.date.day}/${u.date.month}/${u.date.year}',
                ),
                isThreeLine: !L10n.isUr,
                trailing: Text(
                  u.daysAway == 0 ? 'Today' : '${u.daysAway} d',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Hijri dates are calculated and can differ by a day from local moon sighting. Adjust in More → Settings → Hijri date adjustment.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.55),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.hijriDay,
    required this.greg,
    required this.isToday,
    required this.hasEvent,
  });
  final int hijriDay;
  final DateTime greg;
  final bool isToday;
  final bool hasEvent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday
            ? cs.primary
            : (hasEvent ? Brand.gold.withValues(alpha: 0.18) : null),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$hijriDay',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: isToday ? cs.onPrimary : cs.onSurface,
            ),
          ),
          Text(
            '${greg.day}',
            style: TextStyle(
              fontSize: 10.5,
              color: (isToday ? cs.onPrimary : cs.onSurface).withValues(
                alpha: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
