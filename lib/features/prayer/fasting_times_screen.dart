import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Sehri and iftar for every day, one month at a time.
class FastingTimesScreen extends StatefulWidget {
  const FastingTimesScreen({super.key, required this.month});

  /// Any day of the month to open first.
  final DateTime month;

  @override
  State<FastingTimesScreen> createState() => _FastingTimesScreenState();
}

class _FastingTimesScreenState extends State<FastingTimesScreen> {
  late DateTime _month = DateTime(widget.month.year, widget.month.month);

  void _shift(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  /// The month in which the current or next Ramadan begins.
  void _goToRamadan(int hijriOffset) {
    final now = DateTime.now();
    for (var i = 0; i < 400; i++) {
      final d = DateTime(now.year, now.month, now.day + i);
      if (hijriFor(d, hijriOffset).hMonth == 9) {
        setState(() => _month = DateTime(d.year, d.month));
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final days = DateTime(_month.year, _month.month + 1, 0).day;

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Sehri and iftar')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
              child: Row(
                children: [
                  _arrow('Previous month', chevStart(context), -1),
                  Expanded(
                    child: Text(
                      '${monthNames[_month.month - 1]} ${_month.year}',
                      textAlign: TextAlign.center,
                      style: text.titleSmall,
                    ),
                  ),
                  _arrow('Next month', chevEnd(context), 1),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                // A new month starts at the top.
                key: ValueKey(_month),
                padding: const EdgeInsets.only(bottom: Gap.xl),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          s.location.name.split(',').first,
                          style: text.bodyMedium,
                        ),
                        TextButton(
                          // Ends where the times below it end.
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => _goToRamadan(s.hijriOffset),
                          child: const Text('Go to Ramadan'),
                        ),
                      ],
                    ),
                  ),
                  _DayRow(
                    date: Text('Date', style: text.bodySmall),
                    sehri: Text('Sehri ends', style: text.bodySmall),
                    iftar: Text('Iftar', style: text.bodySmall),
                  ),
                  for (var d = 1; d <= days; d++) ...[
                    const Divider(indent: Gap.page, endIndent: Gap.page),
                    _day(s, DateTime(_month.year, _month.month, d), now, text),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.page,
                      Gap.lg,
                      Gap.page,
                      0,
                    ),
                    child: Text(
                      'Times are calculated for your city. Stop eating a few minutes early. Hijri dates can differ by a day from local moon sighting.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(AppSettings s, DateTime date, DateTime now, TextTheme text) {
    final limits = computePrayerLimits(s, date);
    final h = hijriFor(date, s.hijriOffset);
    final time = text.bodyLarge?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return _DayRow(
      isToday:
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day,
      date: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${weekdayNames[date.weekday - 1].substring(0, 3)} ${date.day}',
            style: text.bodyLarge,
          ),
          Text(
            '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]}',
            style: text.bodySmall,
          ),
        ],
      ),
      sehri: Text(fmtTime(limits.sehriEnds), style: time),
      iftar: Text(fmtTime(limits.iftar), style: time),
    );
  }

  Widget _arrow(String label, String icon, int by) => IconButton(
    tooltip: context.tr(label),
    constraints: const BoxConstraints.tightFor(
      width: kTouchTarget,
      height: kTouchTarget,
    ),
    onPressed: () => _shift(by),
    icon: AppIcon(icon),
  );
}

/// Three columns that keep their width; long text in large fonts shrinks.
class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.date,
    required this.sehri,
    required this.iftar,
    this.isToday = false,
  });
  final Widget date;
  final Widget sehri;
  final Widget iftar;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child, int flex, AlignmentGeometry at) => Expanded(
      flex: flex,
      child: FittedBox(fit: BoxFit.scaleDown, alignment: at, child: child),
    );
    return MergeSemantics(
      child: Container(
        color: isToday ? AppColors.of(context).selectedRow : null,
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.page,
          vertical: Gap.sm,
        ),
        child: Row(
          children: [
            cell(date, 4, AlignmentDirectional.centerStart),
            const SizedBox(width: Gap.sm),
            cell(sehri, 3, AlignmentDirectional.centerEnd),
            const SizedBox(width: Gap.sm),
            cell(iftar, 3, AlignmentDirectional.centerEnd),
          ],
        ),
      ),
    );
  }
}
