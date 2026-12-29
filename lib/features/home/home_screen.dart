import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/prayer_service.dart';
import '../../core/prayer_streak.dart';
import '../../core/qaza_log.dart';
import '../../core/quran_texts.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/duas.dart';
import '../dua/dua_screen.dart';
import '../hadith/hadith_books_screen.dart';
import '../namaz/namaz_screen.dart';
import '../more/alert_check_screen.dart';
import '../more/settings_screen.dart';
import '../prayer/fasting_times_screen.dart';
import '../prayer/location_sheet.dart';
import '../quran/ayah_meaning.dart';
import '../quran/edition_text.dart';
import '../shell.dart';
import '../tools/hijri_screen.dart';
import '../tools/leaderboard_screen.dart';
import '../tools/names_screen.dart';
import '../tools/qaza_screen.dart';
import '../tools/streak_screen.dart';
import '../tools/tasbih_screen.dart';
import '../tools/zakat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    this.clock = DateTime.now,
  });
  final ValueChanged<int> onNavigate;

  /// The current time; tests pass a fixed one.
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Timer _timer;
  late DateTime _now = widget.clock();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = widget.clock());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _push(Widget w) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final qaza = context.select<QazaLog, int>((q) => q.total);
    final repo = context.read<QuranRepo>();
    final text = Theme.of(context).textTheme;
    final h = hijriFor(_now, s.hijriOffset);
    final today = computePrayerDay(s, _now);
    final next = nextPrayerFrom(s, _now);
    final (vs, va) = repo.ayahOfTheDay(_now);
    final events = upcomingEvents(_now, s.hijriOffset, count: 1);
    final dayOfYear = _now.difference(DateTime(_now.year)).inDays;
    final dua = duas[dayOfYear % duas.length];

    final leaderboard = context.watch<Account>().enabled;
    final comingUp = [
      ?_fastingRow(s),
      if (_now.weekday == DateTime.friday)
        AppRow(
          title: "Jumu'ah Mubarak",
          subtitle: 'Send blessings upon the Prophet ﷺ, read Surah Al-Kahf',
          onTap: () => openSurah(context, repo.surah(18)),
        ),
      for (final e in events)
        AppRow(
          title: e.event.name,
          subtitle: switch (e.daysAway) {
            0 => 'Today',
            1 => 'Tomorrow',
            _ => '${fmtDate(e.date)}, in ${e.daysAway} days',
          },
          onTap: () => _push(const HijriScreen()),
        ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        Gap.page,
        Gap.lg,
        Gap.page,
        Gap.xl + bottomInset(context),
      ),
      children: [
        // ── Dates
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assalamu alaikum', style: text.bodyMedium),
                  Text(
                    '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear}',
                    style: text.headlineMedium,
                  ),
                  Text(
                    '${weekdayNames[_now.weekday - 1]}, ${_now.day} ${monthNames[_now.month - 1]} ${_now.year}',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            AppIconButton(
              tooltip: 'Settings',
              icon: AppIcons.settings,
              flush: AppIconButton.toEnd,
              onPressed: () => _push(const SettingsScreen()),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),

        _NextPrayer(
          next: next,
          now: _now,
          place: s.location.name.split(',').first,
          jamaat: jamaatFor(s, next.wall, next.key),
          alertOn: s.prayerAlerts && s.alertPrayers.contains(next.key),
          onTap: () => widget.onNavigate(2),
          onAlertTap: () => _push(const SettingsScreen()),
        ),

        if (!s.hasLocation)
          AppRow(
            horizontalPadding: 0,
            title: 'Choose your city',
            subtitle: 'These prayer times are for Karachi',
            onTap: () => showLocationSheet(context),
          ),
        if (s.prayerAlerts) const AlertProblemNotice(),
        _Tracker(
          day: today,
          now: _now,
          next: next,
          settings: s,
          leaderboard: leaderboard,
          qaza: qaza,
        ),

        // ── Tools
        const SectionTitle('Tools'),
        ToolGrid(
          items: [
            _tool(
              AppIcons.prayerMat,
              'Learn namaz',
              () => const NamazScreen(),
            ),
            _tool(
              AppIcons.volunteerActivism,
              'Masnoon duas',
              () => const DuaScreen(),
            ),
            _tool(
              AppIcons.autoStories,
              'Hadith',
              () => const HadithBooksScreen(),
            ),
            _tool(AppIcons.touchApp, 'Tasbih', () => const TasbihScreen()),
            _tool(AppIcons.autoAwesome, '99 Names', () => const NamesScreen()),
            _tool(
              AppIcons.restartAlt,
              'Qaza prayers',
              () => const QazaScreen(),
            ),
            _tool(
              AppIcons.calendarMonth,
              'Hijri calendar',
              () => const HijriScreen(),
            ),
            _tool(
              AppIcons.wbTwilight,
              'Sehri and iftar',
              () => FastingTimesScreen(month: _now),
            ),
            _tool(
              AppIcons.handCoin,
              'Zakat calculator',
              () => const ZakatScreen(),
            ),
            if (leaderboard)
              _tool(
                AppIcons.leaderboard,
                'Leaderboard',
                () => const LeaderboardScreen(),
              ),
          ],
        ),

        // ── Coming up
        if (comingUp.isNotEmpty) ...[
          const SectionTitle('Coming up'),
          RowGroup(children: comingUp),
        ],

        // ── Continue reading
        if (s.lastSurah != null) ...[
          const SectionTitle('Continue reading'),
          Builder(
            builder: (context) {
              final sur = repo.surah(s.lastSurah!);
              final ay = s.lastAyah ?? 1;
              return RowGroup(
                children: [
                  AppRow(
                    leading: NumberMark(sur.number),
                    title: sur.englishName,
                    subtitle: 'Ayah $ay of ${sur.ayahs.length}',
                    onTap: () => openSurah(context, sur, ayah: ay),
                  ),
                ],
              );
            },
          ),
        ],

        // ── Verse of the day
        const SectionTitle('Verse of the day'),
        _Verse(surah: vs, ayah: va),
        const SizedBox(height: Gap.md),
        const Divider(),

        // ── Dua of the day
        const SectionTitle('Dua of the day'),
        _DuaOfTheDay(dua: dua, onTap: () => _push(const DuaScreen())),
      ],
    );
  }

  /// Sehri and iftar on a day of Ramadan. After iftar it shows the next day, so
  /// the first sehri is there on the evening before Ramadan.
  Widget? _fastingRow(AppSettings s) {
    final iftarPassed = !computePrayerDay(
      s,
      _now,
    ).byKey('maghrib').instant.isAfter(_now);
    final day = DateTime(
      _now.year,
      _now.month,
      _now.day + (iftarPassed ? 1 : 0),
    );
    if (hijriFor(day, s.hijriOffset).hMonth != 9) return null;
    final limits = computePrayerLimits(s, day);
    return AppRow(
      title: iftarPassed ? 'Tomorrow’s fast' : 'Today’s fast',
      subtitle:
          'Sehri ends ${fmtTime(limits.sehriEnds)}, iftar ${fmtTime(limits.iftar)}',
      onTap: () => _push(FastingTimesScreen(month: day)),
    );
  }

  ToolItem _tool(String icon, String label, Widget Function() page) =>
      ToolItem(icon: icon, label: label, onTap: () => _push(page()));
}

class _NextPrayer extends StatelessWidget {
  const _NextPrayer({
    required this.next,
    required this.now,
    required this.place,
    required this.jamaat,
    required this.alertOn,
    required this.onTap,
    required this.onAlertTap,
  });
  final PrayerEntry next;
  final DateTime now;
  final String place;
  final JamaatTime? jamaat;
  final bool alertOn;
  final VoidCallback onTap;
  final VoidCallback onAlertTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.brandCard,
      borderRadius: BorderRadius.circular(Corner.group),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Gap.lg,
            Gap.xs,
            Gap.xs,
            Gap.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    // Room above and below when a large font takes two lines.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
                      child: Text(
                        'Next prayer in $place',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: colors.onBrandCardMuted,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onAlertTap,
                    constraints: const BoxConstraints.tightFor(
                      width: kTouchTarget,
                      height: kTouchTarget,
                    ),
                    tooltip: context.tr(alertOn ? 'Alert on' : 'Alert off'),
                    icon: Icon(
                      alertOn
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_off_outlined,
                      size: 22,
                      color: alertOn ? Colors.white : colors.onBrandCardMuted,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Gap.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        next.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineMedium?.copyWith(
                          fontSize: 34,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    Text(
                      fmtTime(next.wall),
                      style: text.titleSmall?.copyWith(
                        fontSize: 22,
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                fmtUntil(next.instant.difference(now)),
                style: text.bodyMedium?.copyWith(color: colors.goldOnBrandCard),
              ),
              if (jamaat case final j? when j.fits)
                Text(
                  '${j.isJumuah ? 'Jumu’ah' : 'Jamaat'} ${fmtTime(j.wall)}',
                  style: text.bodyMedium?.copyWith(
                    color: colors.onBrandCardMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The five prayers with their times; tap a started prayer to tick it off.
class _Tracker extends StatelessWidget {
  const _Tracker({
    required this.day,
    required this.now,
    required this.next,
    required this.settings,
    required this.leaderboard,
    required this.qaza,
  });
  final PrayerDay day;
  final DateTime now;
  final PrayerEntry next;
  final AppSettings settings;

  /// False while login, which the leaderboard needs, is not set up.
  final bool leaderboard;

  /// Prayers left to make up.
  final int qaza;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final count = settings.prayedCount(now);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(child: SectionTitle("Today's prayers")),
            const SizedBox(width: Gap.sm),
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: Text('$count of 5 prayed', style: text.bodySmall),
            ),
          ],
        ),
        RowGroup(
          children: [
            Padding(
              padding: const EdgeInsets.all(Gap.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in day.fard) Expanded(child: _cell(context, e)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Gap.lg,
                vertical: Gap.sm,
              ),
              child: HonestyNote(),
            ),
            _Streak(
              streak: prayerStreakAt(settings, now),
              total: settings.prayed.length,
              allPrayed: count == prayerKeys.length,
              onMarkIsha: () => settings.markPrayed(yesterday, ['isha']),
              onOpenYesterday: () => _openStreak(context, yesterday),
              onOpen: () => _openStreak(context),
            ),
            if (leaderboard) const LeaderboardRow(),
            if (qaza > 0)
              AppRow(
                leading: AppIcon(
                  AppIcons.restartAlt,
                  color: AppColors.of(context).muted,
                ),
                title: 'Qaza prayers',
                subtitle: '${fmtCount(qaza)} left to make up',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const QazaScreen()),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, PrayerEntry e) {
    final scheme = Theme.of(context).colorScheme;
    final muted = AppColors.of(context).muted;
    final started = !e.instant.isAfter(now);
    final done = settings.isPrayed(now, e.key);
    final isNext = !started && e.key == next.key;
    // The next prayer is the strongest, prayers that have begun step back.
    final color = isNext
        ? scheme.primary
        : started
        ? muted
        : scheme.onSurface;
    final weight = isNext ? FontWeight.w600 : FontWeight.w400;
    return Semantics(
      button: started,
      checked: done,
      child: InkWell(
        borderRadius: BorderRadius.circular(Corner.control),
        onTap: started ? () => settings.togglePrayed(now, e.key) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  e.name,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: weight,
                    color: color,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  fmtClock(e.wall),
                  semanticsLabel: fmtTime(e.wall),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: weight,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: Gap.sm),
              PrayerCheck(value: done),
            ],
          ),
        ),
      ),
    );
  }
}

void _openStreak(BuildContext context, [DateTime? day]) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => StreakScreen(day: day)));

/// The prayer streak, and what keeps it going or broke it.
class _Streak extends StatelessWidget {
  const _Streak({
    required this.streak,
    required this.total,
    required this.allPrayed,
    required this.onMarkIsha,
    required this.onOpenYesterday,
    required this.onOpen,
  });
  final PrayerStreak streak;

  /// Every prayer ever marked.
  final int total;

  /// All five of today.
  final bool allPrayed;
  final VoidCallback onMarkIsha;
  final VoidCallback onOpenYesterday;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final (detail, action, onAction) = switch (streak.status) {
      StreakStatus.none => (
        'Mark one prayer in a day to start one.',
        null,
        null,
      ),
      StreakStatus.open => (
        'Mark one prayer today to make it ${streak.days + 1} days.',
        null,
        null,
      ),
      StreakStatus.counted => (
        allPrayed
            ? 'All five prayers done. Alhamdulillah!'
            : 'Today is counted in your streak.',
        null,
        null,
      ),
      StreakStatus.ishaOpen => (
        'No prayer is marked for yesterday. The time of Isha lasts until Fajr.',
        'Mark Isha',
        onMarkIsha,
      ),
      StreakStatus.broken => (
        'No prayer was marked yesterday. If you prayed, open the day and tick it.',
        'Open yesterday',
        onOpenYesterday,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.lg,
              vertical: Gap.sm,
            ),
            child: Row(
              children: [
                AppIcon(
                  AppIcons.flame,
                  color: streak.days > 0 ? scheme.primary : colors.muted,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        streak.label.isEmpty ? 'No streak' : streak.label,
                        style: text.titleSmall?.copyWith(
                          color: streak.days > 0 ? scheme.primary : null,
                        ),
                      ),
                      Text(detail, style: text.bodyMedium),
                      if (total > 0)
                        Text(
                          total == 1
                              ? '1 prayer in total'
                              : '${fmtCount(total)} prayers in total',
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.md),
                const Chev(),
              ],
            ),
          ),
        ),
        if (action != null)
          Padding(
            // Starts where the text above it starts.
            padding: const EdgeInsetsDirectional.only(
              start: Gap.lg + 24 + Gap.md,
              end: Gap.lg,
            ),
            child: SmallButton(label: action, onPressed: onAction),
          ),
      ],
    );
  }
}

class _Verse extends StatelessWidget {
  const _Verse({required this.surah, required this.ayah});
  final Surah surah;
  final Ayah ayah;

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettings>(); // a new language changes the translation
    final meaning = ayahMeaning(
      context.watch<QuranTexts>(),
      surah.number,
      ayah,
    );
    return InkWell(
      onTap: () => openSurah(context, surah, ayah: ayah.number),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArabicText(ayah.arabic, isQuran: true),
          const SizedBox(height: Gap.sm),
          if (meaning != null) ...[
            EditionText(meaning.text, code: meaning.code, size: 16),
            const SizedBox(height: Gap.sm),
          ],
          _Reference('${surah.englishName} ${surah.number}:${ayah.number}'),
        ],
      ),
    );
  }
}

class _DuaOfTheDay extends StatelessWidget {
  const _DuaOfTheDay({required this.dua, required this.onTap});
  final Dua dua;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ur = L10n.isUr;
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ur)
            UrduText(dua.urduTitle, size: 17)
          else
            Text(dua.title, style: text.bodyLarge),
          ArabicText(dua.arabic, size: 25),
          const SizedBox(height: Gap.sm),
          if (ur)
            UrduText(dua.urdu)
          else if (L10n.lang != AppLang.ar)
            Text(
              dua.english,
              textDirection: TextDirection.ltr,
              style: text.bodyLarge,
            ),
          const SizedBox(height: Gap.sm),
          _Reference(dua.reference),
        ],
      ),
    );
  }
}

class _Reference extends StatelessWidget {
  const _Reference(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.of(context).gold,
      fontWeight: FontWeight.w500,
    ),
  );
}
