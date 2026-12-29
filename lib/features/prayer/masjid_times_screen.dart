import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Moves each prayer by a few minutes and keeps the masjid's jamaat times.
class MasjidTimesScreen extends StatelessWidget {
  const MasjidTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final day = computePrayerDay(s, now);
    const max = AppSettings.maxPrayerShift;

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Match my masjid')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            const SectionTitle('Prayer times', first: true),
            Text(
              'Move a time by up to 30 minutes. Alerts and the home screen widget follow it.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.md),
            RowGroup(
              children: [
                for (final e in day.fard)
                  _Row(
                    title: e.name,
                    lines: [
                      fmtTime(e.wall),
                      if (s.prayerShift.containsKey(e.key))
                        'Calculated ${fmtTime(e.calculated)}',
                    ],
                    control: _shiftStepper(s, e.key, max),
                  ),
              ],
            ),
            if (s.prayerShift.values.any((m) => m < 0)) ...[
              const SizedBox(height: Gap.sm),
              Text(
                'A prayer offered before its time does not count. Go earlier only if your masjid’s timetable does.',
                style: text.bodySmall,
              ),
            ],
            if (s.prayerShift.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: s.resetPrayerShifts,
                  child: const Text('Back to calculated times'),
                ),
              ),

            const SectionTitle('Jamaat times'),
            Text(
              'Masajid change these through the year, so update them when yours does.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.md),
            RowGroup(
              children: [
                for (final e in day.fard)
                  if (e.key == 'maghrib')
                    _maghribJamaat(s)
                  else
                    _JamaatRow(
                      storeKey: e.key,
                      title: e.name,
                      // Dhuhr on any day but Friday.
                      jamaat: jamaatFor(s, _notFriday(now), e.key),
                      suggestion: e.wall,
                    ),
                _JamaatRow(
                  storeKey: jumuahKey,
                  title: 'Jumu’ah',
                  jamaat: jumuahOn(s, now),
                  suggestion: day.byKey('dhuhr').wall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static DateTime _notFriday(DateTime d) => d.weekday == DateTime.friday
      ? DateTime(d.year, d.month, d.day + 1)
      : d;

  Widget _shiftStepper(AppSettings s, String key, int max) {
    final value = s.prayerShift[key] ?? 0;
    return ValueStepper(
      label: signed(value),
      numberWidth: 36,
      onMinus: value > -max ? () => s.setPrayerShift(key, value - 1) : null,
      onPlus: value < max ? () => s.setPrayerShift(key, value + 1) : null,
    );
  }

  /// Its jamaat follows the sunset, so it is a wait and not a clock time.
  Widget _maghribJamaat(AppSettings s) {
    final value = s.jamaat['maghrib'];
    return _Row(
      title: 'Maghrib',
      lines: [
        value == null
            ? 'Not set'
            : value == 0
            ? 'Right after the azan'
            : '$value min after the azan',
      ],
      control: ValueStepper(
        label: value == null ? '–' : '$value',
        numberWidth: 36,
        onMinus: value == null
            ? null
            : () => s.setJamaat('maghrib', value == 0 ? null : value - 1),
        onPlus: value != null && value >= 30
            ? null
            : () => s.setJamaat('maghrib', value == null ? 0 : value + 1),
      ),
    );
  }
}

/// Text with a control at the end, or below the text when the font is large.
class _Row extends StatelessWidget {
  const _Row({required this.title, required this.lines, required this.control});
  final String title;
  final List<String> lines;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.bodyLarge),
        for (final l in lines) Text(l, style: text.bodyMedium),
      ],
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Gap.lg,
        Gap.sm,
        Gap.sm,
        Gap.sm,
      ),
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: control,
                ),
              ],
            )
          : Row(
              children: [
                Expanded(child: label),
                control,
              ],
            ),
    );
  }
}

class _JamaatRow extends StatelessWidget {
  const _JamaatRow({
    required this.storeKey,
    required this.title,
    required this.jamaat,
    required this.suggestion,
  });
  final String storeKey;
  final String title;
  final JamaatTime? jamaat;

  /// Where the clock starts when no time is set.
  final DateTime suggestion;

  Future<void> _pick(BuildContext context) async {
    final s = context.read<AppSettings>();
    final from = jamaat?.wall ?? suggestion;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: from.hour, minute: from.minute),
    );
    if (t != null) s.setJamaat(storeKey, t.hour * 60 + t.minute);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final j = jamaat;
    return InkWell(
      onTap: () => _pick(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Gap.lg,
            Gap.sm,
            Gap.sm,
            Gap.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.bodyLarge),
                    Text(
                      j == null ? 'Not set' : fmtTime(j.wall),
                      style: text.bodyMedium,
                    ),
                    if (j != null && !j.fits)
                      Text(
                        'Outside today’s time for this prayer. Please check it.',
                        style: text.bodySmall?.copyWith(color: scheme.error),
                      ),
                  ],
                ),
              ),
              if (j == null)
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: Gap.sm),
                  child: Chev(),
                )
              else
                IconButton(
                  tooltip: context.tr('Remove time'),
                  constraints: const BoxConstraints.tightFor(
                    width: kTouchTarget,
                    height: kTouchTarget,
                  ),
                  onPressed: () =>
                      context.read<AppSettings>().setJamaat(storeKey, null),
                  icon: AppIcon(
                    AppIcons.close,
                    size: 20,
                    color: AppColors.of(context).muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
