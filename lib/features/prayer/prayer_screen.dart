import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/format.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'fasting_times_screen.dart';
import 'location_sheet.dart';
import 'masjid_times_screen.dart';
import 'prayer_ends_sheet.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late final Timer _timer;
  DateTime _now = DateTime.now();
  DateTime _day = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  bool get _isToday =>
      _day.year == _now.year &&
      _day.month == _now.month &&
      _day.day == _now.day;

  void _push(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  static String? _jamaatLabel(JamaatTime? j) => j == null
      ? null
      : '${j.isJumuah ? 'Jumu’ah' : 'Jamaat'} ${fmtTime(j.wall)}';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final day = computePrayerDay(s, _day);
    final limits = computePrayerLimits(s, _day);
    final next = nextPrayerFrom(s, _now);
    final current = _isToday ? day.current(_now) : null;
    final h = hijriFor(_day, s.hijriOffset);
    final jamaats = {for (final k in fardKeys) k: jamaatFor(s, _day, k)};

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        TabHeader(
          title: 'Prayer times',
          locationName: s.location.name.split(',').first,
          onLocationTap: () => showLocationSheet(context),
        ),
        if (_isToday)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.page,
              vertical: Gap.sm,
            ),
            child: Wrap(
              spacing: Gap.sm,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  fmtCountdown(next.instant.difference(_now)),
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.xs),
                  child: Text('until ${next.name}', style: text.bodyMedium),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          child: Row(
            children: [
              _DayButton(
                label: 'Previous day',
                icon: chevStart(context),
                onPressed: () => setState(
                  () => _day = DateTime(_day.year, _day.month, _day.day - 1),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _day = DateTime.now()),
                  child: Column(
                    children: [
                      Text(
                        '${weekdayNames[_day.weekday - 1]}, ${fmtDate(_day)}',
                        textAlign: TextAlign.center,
                        style: text.titleSmall,
                      ),
                      Text(
                        '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              _DayButton(
                label: 'Next day',
                icon: chevEnd(context),
                onPressed: () => setState(
                  () => _day = DateTime(_day.year, _day.month, _day.day + 1),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: PrayerTimesList(
            entries: [
              for (final e in day.entries)
                PrayerRowData(
                  ends: switch (limits.ends[e.key]) {
                    final end? when end.isAfter(e.wall) =>
                      'Ends ${fmtTime(end)}',
                    _ => null,
                  },
                  jamaat: _jamaatLabel(jamaats[e.key]),
                  jamaatFits: jamaats[e.key]?.fits ?? true,
                  name: e.name,
                  time: fmtTime(e.wall),
                  // Already in Arabic letters in a right-to-left language.
                  arabicName: L10n.lang.isRtl || !e.isFard ? null : e.arabic,
                  isPrayer: e.isFard,
                  isCurrent: current?.key == e.key,
                  isPast:
                      _isToday &&
                      !e.instant.isAfter(_now) &&
                      current?.key != e.key,
                  isNext:
                      _isToday &&
                      next.key == e.key &&
                      next.instant.isAtSameMomentAs(e.instant),
                ),
            ],
          ),
        ),
        if (jamaats.values.any((j) => j != null && !j.fits))
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, 0),
            child: Text(
              'A jamaat time in red is outside the time of its prayer. Check your masjid’s new time.',
              style: text.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Sehri and iftar'),
              RowGroup(
                children: [
                  _FastTime('Sehri ends', limits.sehriEnds),
                  _FastTime('Iftar', limits.iftar),
                  AppRow(
                    title: 'Whole year',
                    subtitle: 'Sehri and iftar for every day',
                    onTap: () => _push(FastingTimesScreen(month: _day)),
                  ),
                ],
              ),
              const SizedBox(height: Gap.xl),
              RowGroup(
                children: [
                  AppRow(
                    title: 'Match my masjid',
                    subtitle: s.prayerShift.isEmpty
                        ? 'Move prayer times, add jamaat and Jumu’ah'
                        : 'You moved some prayer times',
                    onTap: () => _push(const MasjidTimesScreen()),
                  ),
                  AppRow(
                    title: 'When each prayer ends',
                    subtitle: 'The rule used here, with sources',
                    onTap: () => showPrayerEndsSheet(context, limits.midnight),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, 0),
          child: Text(
            '${methodLabels[s.method]} · ${s.hanafi ? 'Hanafi' : 'Standard'} Asr. Change in Settings. Times can differ from your local masjid by a few minutes.',
            style: text.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _FastTime extends StatelessWidget {
  const _FastTime(this.label, this.time);
  final String label;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: Gap.md,
        children: [
          Text(label, style: text.bodyLarge),
          Text(
            fmtTime(time),
            style: text.titleSmall?.copyWith(
              fontSize: 17,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
    child: IconButton(
      tooltip: context.tr(label),
      constraints: const BoxConstraints.tightFor(
        width: kTouchTarget,
        height: kTouchTarget,
      ),
      onPressed: onPressed,
      icon: AppIcon(icon),
    ),
  );
}
