import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/auth/account.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/prayer_streak.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'leaderboard_screen.dart';

/// The streak, its points, and a calendar of the prayers prayed and missed.
class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key, this.clock = DateTime.now});

  /// The current time; tests pass a fixed one.
  final DateTime Function() clock;

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  late DateTime _day;
  late DateTime _month;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    final now = widget.clock();
    _day = DateTime(now.year, now.month, now.day);
    _month = DateTime(now.year, now.month);
  }

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final now = widget.clock();
    final history = PrayerHistory(s, now);
    final streak = prayerStreakAt(s, now);
    final length = DateTime(_month.year, _month.month + 1, 0).day;
    final month = {
      for (var d = 1; d <= length; d++)
        DateTime(_month.year, _month.month, d): history.marksOf(
          DateTime(_month.year, _month.month, d),
        ),
    };
    final isLastMonth =
        _month.year == history.today.year &&
        _month.month == history.today.month;

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Prayer streak')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            Text(
              streak.label.isEmpty ? 'No streak' : streak.label,
              style: text.headlineMedium?.copyWith(
                color: streak.days > 0
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
            const SizedBox(height: Gap.xs),
            Text(
              'A day with all five prayers gives 1 point and adds 1 day to the streak.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.lg),
            _Figures(
              children: [
                _figure(context, 'Points', '${history.points}'),
                _figure(
                  context,
                  'Longest streak',
                  history.longest == 1 ? '1 day' : '${history.longest} days',
                ),
              ],
            ),
            if (context.watch<Account>().enabled) ...[
              const SizedBox(height: Gap.md),
              const RowGroup(children: [LeaderboardRow()]),
            ],
            const SizedBox(height: Gap.lg),
            Row(
              children: [
                AppIconButton(
                  tooltip: 'Previous month',
                  flush: AppIconButton.toStart,
                  onPressed: () => _shift(-1),
                  icon: chevStart(context),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${monthNames[_month.month - 1]} ${_month.year}',
                        textAlign: TextAlign.center,
                        style: text.titleSmall,
                      ),
                      Text(
                        _summary(month.values.expand((m) => m)),
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                AppIconButton(
                  tooltip: 'Next month',
                  flush: AppIconButton.toEnd,
                  onPressed: isLastMonth ? null : () => _shift(1),
                  icon: chevEnd(context),
                ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            Row(
              children: [
                for (final d in _weekdays)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                        child: Text(d, style: text.bodySmall),
                      ),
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
                mainAxisExtent: kTouchTarget,
              ),
              children: [
                for (var i = 1; i < _month.weekday; i++)
                  const SizedBox.shrink(),
                for (final MapEntry(key: day, value: marks) in month.entries)
                  _DayCell(
                    day: day,
                    marks: marks,
                    selected: day == _day,
                    onTap: day.isAfter(history.today)
                        ? null
                        : () => setState(() => _day = day),
                  ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            const _Legend(),
            _dayTitle(context, history),
            RowGroup(
              children: [
                for (final key in prayerKeys)
                  _prayerRow(s, key, history.markOf(_day, key)),
              ],
            ),
            const SizedBox(height: Gap.md),
            Text(
              'A prayer counts as qaza when its time ends without a tick. If you prayed on time and forgot, choose the day and tick it.',
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _figure(BuildContext context, String title, String value) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: text.titleSmall?.copyWith(fontSize: 22, height: 1.4),
            ),
            Text(title, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _dayTitle(BuildContext context, PrayerHistory history) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: SectionTitle(_day == history.today ? 'Today' : fmtDate(_day)),
      ),
      const SizedBox(width: Gap.md),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(bottom: Gap.sm),
          child: Text(
            _summary(history.marksOf(_day)),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    ],
  );

  Widget _prayerRow(AppSettings s, String key, PrayerMark mark) {
    final prayed = mark == PrayerMark.prayed;
    return Semantics(
      checked: prayed,
      child: AppRow(
        title: '${key[0].toUpperCase()}${key.substring(1)}',
        subtitle: switch (mark) {
          PrayerMark.prayed => 'Prayed',
          PrayerMark.qaza => 'Qaza',
          PrayerMark.open => 'Time not over yet',
          PrayerMark.upcoming => 'Not started yet',
          PrayerMark.untracked => 'Not recorded',
        },
        trailing: mark == PrayerMark.upcoming
            ? const SizedBox.shrink()
            : PrayerCheck(value: prayed),
        onTap: mark == PrayerMark.upcoming
            ? null
            : () => s.togglePrayed(_day, key),
      ),
    );
  }
}

/// Two numbers side by side in one group.
class _Figures extends StatelessWidget {
  const _Figures({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RowGroup(
    children: [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                const VerticalDivider(
                  width: 1,
                  indent: Gap.md,
                  endIndent: Gap.md,
                ),
              Expanded(child: child),
            ],
          ],
        ),
      ),
    ],
  );
}

int _count(Iterable<PrayerMark> marks, PrayerMark mark) =>
    marks.where((m) => m == mark).length;

String _summary(Iterable<PrayerMark> marks) =>
    '${_count(marks, PrayerMark.prayed)} prayed, ${_count(marks, PrayerMark.qaza)} qaza';

/// A day with one dot for each prayer. All five fill the cell with green.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.marks,
    required this.selected,
    required this.onTap,
  });
  final DateTime day;
  final List<PrayerMark> marks;
  final bool selected;

  /// Null for a day that has not come yet.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final full = marks.every((m) => m == PrayerMark.prayed);
    final ink = full
        ? scheme.onPrimary
        : onTap == null
        ? AppColors.of(context).muted
        : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Semantics(
        button: onTap != null,
        selected: selected,
        excludeSemantics: true,
        onTap: onTap,
        label: onTap == null
            ? context.tr(fmtDate(day))
            : '${context.tr(fmtDate(day))}, ${context.tr(_summary(marks))}',
        child: Container(
          // The gap keeps the ring visible around a green day.
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Corner.control),
            border: Border.all(
              width: 2,
              color: selected ? scheme.onSurface : Colors.transparent,
            ),
          ),
          child: Material(
            color: full ? scheme.primary : Colors.transparent,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(Corner.control - 3),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(2),
                // Large system fonts shrink to the cell instead of spilling over.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final m in marks)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1,
                              ),
                              child: _Dot(m, onFill: full),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Filled when prayed, a ring when qaza, and empty space otherwise.
class _Dot extends StatelessWidget {
  const _Dot(this.mark, {this.onFill = false});
  final PrayerMark mark;
  final bool onFill;

  static const double _size = 5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: _size,
      child: switch (mark) {
        PrayerMark.prayed => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: onFill ? scheme.onPrimary : scheme.primary,
          ),
        ),
        PrayerMark.qaza => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: scheme.error),
          ),
        ),
        _ => null,
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(PrayerMark mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(mark),
        const SizedBox(width: Gap.sm),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: Gap.lg,
        runSpacing: Gap.xs,
        children: [
          item(PrayerMark.prayed, 'Prayed'),
          item(PrayerMark.qaza, 'Qaza'),
        ],
      ),
    );
  }
}
