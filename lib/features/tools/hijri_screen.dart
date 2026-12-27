import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';

import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/format.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../core/app_icon.dart';
import '../more/notification_toggle.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cal = HijriCalendar();
    final len = cal.getDaysInMonth(_year, _month);
    // Gregorian date of day 1 (undo the user's day adjustment).
    final g = cal.hijriToGregorian(_year, _month, 1);
    final first = DateTime(g.year, g.month, g.day - s.hijriOffset);
    final last = DateTime(first.year, first.month, first.day + len - 1);
    final lead = first.weekday - 1;
    final today = hijriFor(DateTime.now(), s.hijriOffset);
    final upcoming = upcomingEvents(DateTime.now(), s.hijriOffset, count: 5);

    return Scaffold(
      appBar: AppBar(title: const Text('Hijri Calendar')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: context.tr('Previous month'),
                  onPressed: () => _shift(-1),
                  icon: AppIcon(chevStart(context)),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${hijriMonthsEn[_month - 1]} $_year AH',
                        textAlign: TextAlign.center,
                        style: text.titleSmall,
                      ),
                      Text(
                        _gregorianSpan(first, last),
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Next month'),
                  onPressed: () => _shift(1),
                  icon: AppIcon(chevEnd(context)),
                ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            Row(
              children: [
                for (final d in _days)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.tr(d), style: text.bodySmall),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 48,
              ),
              children: [
                for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                for (var d = 1; d <= len; d++)
                  _DayCell(
                    hijriDay: d,
                    greg: DateTime(first.year, first.month, first.day + d - 1),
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
            const SectionTitle('Upcoming events'),
            RowList(
              children: [
                const EventAlertsRow(horizontalPadding: 0),
                for (final u in upcoming)
                  AppRow(
                    horizontalPadding: 0,
                    title: u.event.name,
                    subtitle: u.event.isNight
                        ? fmtNight(u.date)
                        : fmtDate(u.date),
                    trailing: Text(
                      u.daysAway == 0
                          ? 'Today'
                          : u.daysAway == 1
                          ? 'Tomorrow'
                          : '${u.daysAway} days',
                      style: text.titleSmall?.copyWith(color: scheme.primary),
                    ),
                  ),
              ],
            ),
            const Divider(),
            const SizedBox(height: Gap.md),
            Text(
              'Hijri dates are calculated and can differ by a day from local moon sighting. Adjust in Settings → Hijri adjustment.',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  static String _gregorianSpan(DateTime a, DateTime b) {
    final end = '${monthNames[b.month - 1]} ${b.year}';
    if (a.month == b.month) return end;
    final start = monthNames[a.month - 1];
    return a.year == b.year ? '$start – $end' : '$start ${a.year} – $end';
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
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.all(1),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday
            ? scheme.primary
            : hasEvent
            ? colors.selectedRow
            : null,
        borderRadius: BorderRadius.circular(Corner.control),
      ),
      // Large system fonts shrink to the cell instead of spilling over.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$hijriDay',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 1.3,
                color: isToday ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
            Text(
              '${greg.day}',
              style: TextStyle(
                fontSize: 13,
                height: 1.3,
                color: isToday ? scheme.onPrimary : colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
