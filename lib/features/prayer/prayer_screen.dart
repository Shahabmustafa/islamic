import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import 'location_sheet.dart';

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

  static const _wd = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _mo = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final p = context.pal;
    final day = computePrayerDay(s, _day);
    final next = nextPrayerFrom(s, _now);
    final current = _isToday ? day.current(_now) : null;
    final h = hijriFor(_day, s.hijriOffset);

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        PageTitle(
          'Prayer times',
          trailing: TextButton.icon(
            onPressed: () => showLocationSheet(context),
            icon: AppIcon(AppIcons.place, size: 16, color: p.accent),
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                s.location.name.split(',').first,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        if (_isToday)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  fmtCountdown(next.instant.difference(_now)),
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 52,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: p.accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'until ${next.name}',
                  style: TextStyle(fontSize: 16, color: p.muted),
                ),
              ],
            ),
          ),
        const Ornament(padding: EdgeInsets.fromLTRB(24, 14, 24, 4)),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(
                  () => _day = _day.subtract(const Duration(days: 1)),
                ),
                icon: AppIcon(chevStart(context), color: p.ink),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _day = DateTime.now()),
                  child: Column(
                    children: [
                      Text(
                        '${_wd[_day.weekday - 1]}, ${_day.day} ${_mo[_day.month - 1]} ${_day.year}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH',
                        style: TextStyle(
                          fontFamily: kSerif,
                          fontSize: 15,
                          color: p.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () =>
                    setState(() => _day = _day.add(const Duration(days: 1))),
                icon: AppIcon(chevEnd(context), color: p.ink),
              ),
            ],
          ),
        ),
        for (var i = 0; i < day.entries.length; i++)
          _PrayerRow(
            entry: day.entries[i],
            isCurrent: current?.key == day.entries[i].key,
            isNext:
                _isToday &&
                next.key == day.entries[i].key &&
                next.instant.day == day.entries[i].instant.day,
            last: i == day.entries.length - 1,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Text(
            '${methodLabels[s.method]} · ${s.hanafi ? 'Hanafi' : 'Standard'} Asr. Change in More → Settings. Times can differ from your local masjid by a few minutes.',
            style: TextStyle(color: p.muted, fontSize: 12.5, height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.entry,
    required this.isCurrent,
    required this.isNext,
    required this.last,
  });
  final PrayerEntry entry;
  final bool isCurrent;
  final bool isNext;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fard = entry.isFard;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isNext
              ? p.accent.withValues(alpha: p.dark ? 0.16 : 0.08)
              : p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isNext ? p.accent.withValues(alpha: 0.6) : p.line,
            width: isNext ? 1.4 : 1,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 15, 18, 15),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: AppIcon(
                entry.icon,
                size: 22,
                color: fard ? p.accent : p.muted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    entry.name,
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontSize: 23,
                      fontWeight: fard ? FontWeight.w700 : FontWeight.w400,
                      color: fard ? p.ink : p.muted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (!L10n.isUr)
                  Text(
                    entry.arabic,
                    style: TextStyle(
                      fontFamily: kArabicFont,
                      fontSize: 17,
                      color: p.gold,
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 10),
                    Text(
                      'NOW',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w800,
                        color: p.accent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              fmtTime(entry.wall),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: fard ? p.ink : p.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
