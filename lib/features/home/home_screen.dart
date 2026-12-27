import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/prayer_service.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/duas.dart';
import '../dua/dua_screen.dart';
import '../more/settings_screen.dart';
import '../shell.dart';
import '../tools/hijri_screen.dart';
import '../tools/names_screen.dart';
import '../tools/tasbih_screen.dart';
import '../tools/zakat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Timer _timer;
  DateTime _now = DateTime.now();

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

  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final repo = context.read<QuranRepo>();
    final p = context.pal;
    final h = hijriFor(_now, s.hijriOffset);
    final today = computePrayerDay(s, _now);
    final next = nextPrayerFrom(s, _now);
    final (vs, va) = repo.ayahOfTheDay(_now);
    final events = upcomingEvents(_now, s.hijriOffset, count: 1);
    final dayOfYear = _now.difference(DateTime(_now.year)).inDays;
    final dua = duas[dayOfYear % duas.length];

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        // ── Greeting + date
        FadeIn(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 22, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trUpper(_greeting(_now)), style: TextStyle(fontSize: 11.5, letterSpacing: 1.2, fontWeight: FontWeight.w700, color: p.muted)),
                      const SizedBox(height: 6),
                      Text('${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear}', style: TextStyle(fontFamily: kSerif, fontSize: 34, height: 1.15, fontWeight: FontWeight.w700, color: p.ink)),
                      const SizedBox(height: 2),
                      Text('${_weekdays[_now.weekday - 1]}, ${_now.day} ${_months[_now.month - 1]} ${_now.year}', style: TextStyle(fontSize: 14, color: p.gold, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => _push(const SettingsScreen()),
                  style: IconButton.styleFrom(backgroundColor: p.surface, side: BorderSide(color: p.line)),
                  icon: AppIcon(AppIcons.settings, size: 22, color: p.muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // ── Friday banner
        if (_now.weekday == DateTime.friday) ...[
          FadeIn(
            index: 1,
            child: Panel(
              highlight: true,
              onTap: () => openSurah(context, repo.surah(18)),
              child: Row(children: [
                AppIcon(AppIcons.starEight, size: 28, color: p.gold),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Jumu'ah Mubarak", style: TextStyle(fontFamily: kSerif, fontSize: 21, fontWeight: FontWeight.w700, color: p.ink)),
                    Text('Send blessings upon the Prophet ﷺ, read Surah Al-Kahf', style: TextStyle(fontSize: 13, height: 1.35, color: p.muted)),
                  ]),
                ),
                const Chev(),
              ]),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ── Next prayer hero
        FadeIn(
          index: 1,
          child: _NextPrayer(
            next: next,
            now: _now,
            today: today,
            place: s.location.name,
            alertOn: s.prayerAlerts && s.alertPrayers.contains(next.key),
            onTap: () => widget.onNavigate(2),
            onAlertTap: () => _push(const SettingsScreen()),
          ),
        ),
        const SizedBox(height: 14),

        // ── Today's prayers + tracker
        FadeIn(index: 2, child: _Tracker(day: today, now: _now, next: next, settings: s)),

        // ── Coming up
        if (events.isNotEmpty) ...[
          const SizedBox(height: 12),
          FadeIn(
            index: 3,
            child: Panel(
              onTap: () => _push(const HijriScreen()),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: p.gold.withValues(alpha: p.dark ? 0.2 : 0.14), borderRadius: BorderRadius.circular(14)),
                  alignment: Alignment.center,
                  child: AppIcon(AppIcons.event, size: 22, color: p.gold),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(trUpper('Coming up'), style: TextStyle(fontSize: 10.5, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: p.muted)),
                    const SizedBox(height: 2),
                    Text(events.first.event.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text(events.first.daysAway == 0 ? 'Today' : events.first.daysAway == 1 ? 'Tomorrow' : 'In ${events.first.daysAway} days', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.accent)),
              ]),
            ),
          ),
        ],

        // ── Continue reading
        if (s.lastSurah != null)
          FadeIn(
            index: 4,
            child: Builder(builder: (context) {
              final sur = repo.surah(s.lastSurah!);
              final ay = s.lastAyah ?? 1;
              final frac = (ay / sur.ayahs.length).clamp(0.0, 1.0);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SectionLabel('Continue reading'),
                Panel(
                  onTap: () => openSurah(context, sur, ayah: ay),
                  child: Column(children: [
                    Row(children: [
                      NumberMark(sur.number, size: 44),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(sur.englishName, style: TextStyle(fontFamily: kSerif, fontSize: 22, fontWeight: FontWeight.w700, color: p.ink)),
                          Text('Ayah $ay of ${sur.ayahs.length}', style: TextStyle(color: p.muted, fontSize: 13)),
                        ]),
                      ),
                      Text(sur.arabicName, style: TextStyle(fontFamily: kArabicFont, fontSize: 28, color: p.accent)),
                    ]),
                    const SizedBox(height: 14),
                    ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: frac, minHeight: 4, backgroundColor: p.line, color: p.accent)),
                  ]),
                ),
              ]);
            }),
          ),

        // ── Verse of the day
        const SectionLabel('Verse of the day'),
        FadeIn(index: 5, child: _Verse(surah: vs, ayah: va)),

        // ── Dua of the day
        const SectionLabel('Dua of the day'),
        FadeIn(index: 6, child: _DuaCard(dua: dua, onTap: () => _push(const DuaScreen()))),

        // ── Tools
        const SectionLabel('Tools'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            Row(children: [
              Expanded(child: _tool(AppIcons.volunteerActivism, 'Masnoon duas', 'Daily supplications', const DuaScreen())),
              const SizedBox(width: 12),
              Expanded(child: _tool(AppIcons.touchApp, 'Tasbih', 'Dhikr counter', const TasbihScreen())),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _tool(AppIcons.autoAwesome, '99 Names', 'Asma ul-Husna', const NamesScreen())),
              const SizedBox(width: 12),
              Expanded(child: _tool(AppIcons.calendarMonth, 'Hijri calendar', 'Islamic events', const HijriScreen())),
            ]),
            const SizedBox(height: 12),
            _tool(AppIcons.handCoin, 'Zakat calculator', 'Nisab and amount due', const ZakatScreen(), wide: true),
          ]),
        ),
      ],
    );
  }

  static String _greeting(DateTime t) {
    if (t.hour < 5) return 'Tahajjud time · Peace be with you';
    if (t.hour < 12) return 'Assalamu Alaikum · Good morning';
    if (t.hour < 17) return 'Assalamu Alaikum · Good afternoon';
    if (t.hour < 20) return 'Assalamu Alaikum · Good evening';
    return 'Assalamu Alaikum · Good night';
  }

  Widget _tool(String icon, String title, String sub, Widget page, {bool wide = false}) {
    final p = context.pal;
    final iconBox = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: p.accent.withValues(alpha: p.dark ? 0.18 : 0.10), borderRadius: BorderRadius.circular(13)),
      alignment: Alignment.center,
      child: AppIcon(icon, size: 22, color: p.accent),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 2),
        Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.muted)),
      ],
    );
    return Panel(
      margin: EdgeInsets.zero,
      onTap: () => _push(page),
      padding: const EdgeInsets.all(14),
      child: wide
          ? Row(children: [iconBox, const SizedBox(width: 14), Expanded(child: texts), const Chev()])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [iconBox, const SizedBox(height: 14), texts]),
    );
  }
}

class _NextPrayer extends StatelessWidget {
  const _NextPrayer({
    required this.next,
    required this.now,
    required this.today,
    required this.place,
    required this.onTap,
    this.alertOn = false,
    this.onAlertTap,
  });
  final PrayerEntry next;
  final DateTime now;
  final PrayerDay today;
  final String place;
  final VoidCallback onTap;
  final bool alertOn;
  final VoidCallback? onAlertTap;

  static String _left(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours, m = d.inMinutes % 60, sec = d.inSeconds % 60;
    return h > 0 ? '${h}h ${m}m ${sec}s' : '${m}m ${sec}s';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    // Same panel shape as the cards below; solid colour, no gradient or glow.
    final bg = p.dark ? const Color(0xFF16352B) : Brand.emerald;
    const fg = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.68);
    final gold = p.dark ? p.gold : const Color(0xFFE6C77A);

    // Day track: Fajr … Isha laid out by clock time, with a marker for "now".
    final fard = today.fard;
    final t0 = fard.first.instant.subtract(const Duration(minutes: 45));
    final t1 = fard.last.instant.add(const Duration(minutes: 45));
    final span = t1.difference(t0).inSeconds;
    double at(DateTime t) => span <= 0 ? 0 : (t.difference(t0).inSeconds / span).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('Next prayer', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: soft)),
                  const Spacer(),
                  if (onAlertTap != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onAlertTap,
                      tooltip: alertOn ? 'Alert on' : 'Alert off',
                      icon: Icon(alertOn ? Icons.notifications_active_outlined : Icons.notifications_off_outlined, size: 20, color: alertOn ? gold : soft),
                    ),
                ]),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Text(next.name, style: const TextStyle(fontFamily: kSerif, fontSize: 46, height: 1.1, fontWeight: FontWeight.w700, color: fg)),
                    const SizedBox(width: 12),
                    Text(next.arabic, style: TextStyle(fontFamily: kArabicFont, fontSize: 26, color: gold)),
                  ]),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Text(fmtTime(next.wall), style: const TextStyle(fontFamily: kSerif, fontSize: 24, fontWeight: FontWeight.w600, color: fg)),
                    Text('   ·   ', style: TextStyle(fontSize: 16, color: soft)),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(_left(next.instant.difference(now)), style: TextStyle(fontSize: 16, color: soft, fontFeatures: const [FontFeature.tabularFigures()])),
                    ),
                  ]),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: SizedBox(
                    height: 16,
                    child: LayoutBuilder(builder: (context, c) {
                      final w = c.maxWidth;
                      return Directionality(
                        textDirection: TextDirection.ltr,
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned(left: 0, right: 0, top: 7.5, child: Container(height: 1, color: Colors.white.withValues(alpha: 0.28))),
                          Positioned(left: 0, top: 7.5, child: Container(height: 1, width: w * at(now), color: gold)),
                          for (final e in fard)
                            Positioned(
                              left: w * at(e.instant) - 4,
                              top: 4,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: e.instant.isBefore(now) ? gold : bg,
                                  border: Border.all(color: e.key == next.key ? fg : (e.instant.isBefore(now) ? gold : soft), width: e.key == next.key ? 1.8 : 1.2),
                                ),
                              ),
                            ),
                        ]),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  AppIcon(AppIcons.place, size: 14, color: soft),
                  const SizedBox(width: 5),
                  Expanded(child: Text(place, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: soft))),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The five prayers with their times; tap a started prayer to tick it off. Shows today's count and the streak.
class _Tracker extends StatelessWidget {
  const _Tracker({required this.day, required this.now, required this.next, required this.settings});
  final PrayerDay day;
  final DateTime now;
  final PrayerEntry next;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final count = settings.prayedCount(now);
    final streak = settings.prayerStreak(now);
    return Panel(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              Expanded(child: Text("Today's prayers", style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: p.ink))),
              if (streak > 0)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: p.gold.withValues(alpha: p.dark ? 0.2 : 0.14), borderRadius: BorderRadius.circular(20)),
                  child: Text('$streak-day streak', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: p.gold)),
                ),
              Text('$count/5 prayed', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: count == 5 ? p.accent : p.muted)),
            ]),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final e in day.fard)
                Expanded(
                  child: Builder(builder: (_) {
                    final started = !e.instant.isAfter(now);
                    final done = settings.isPrayed(now, e.key);
                    final isNext = e.key == next.key && !started;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: started ? () => settings.togglePrayed(now, e.key) : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(color: isNext ? p.accent.withValues(alpha: p.dark ? 0.2 : 0.11) : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                        child: Column(children: [
                          Text(e.name, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: isNext ? p.accent : p.muted)),
                          const SizedBox(height: 3),
                          Text(fmtTime(e.wall).replaceAll(' ', '\u2009'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: started ? p.ink : p.muted.withValues(alpha: 0.7), fontFeatures: const [FontFeature.tabularFigures()])),
                          const SizedBox(height: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done ? p.accent : Colors.transparent,
                              border: Border.all(color: done ? p.accent : (started ? p.muted : p.line), width: 1.6),
                            ),
                            child: done ? Icon(Icons.check_rounded, size: 17, color: p.dark ? const Color(0xFF0B1511) : Colors.white) : null,
                          ),
                        ]),
                      ),
                    );
                  }),
                ),
            ],
          ),
          if (count == 5)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
              child: Text('All five prayers done. Alhamdulillah!', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.accent)),
            ),
        ],
      ),
    );
  }
}

class _Verse extends StatelessWidget {
  const _Verse({required this.surah, required this.ayah});
  final Surah surah;
  final Ayah ayah;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<AppSettings>();
    // The translation follows the chosen language (and the reader's translation switches).
    final showUr = s.showUrdu || (!s.showEnglish && s.lang == AppLang.ur);
    final showEn = s.showEnglish || (!s.showUrdu && s.lang == AppLang.en);
    return Panel(
      onTap: () => openSurah(context, surah, ayah: ayah.number),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        children: [
          Text(ayah.arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: kArabicFont, fontSize: 28, height: 2.0, color: p.ink)),
          const Ornament(padding: EdgeInsets.symmetric(vertical: 8)),
          if (showUr)
            Text(ayah.urdu, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: kUrduFont, fontSize: 16, height: 2.2, color: p.ink.withValues(alpha: 0.85))),
          if (showUr && showEn) const SizedBox(height: 10),
          if (showEn)
            Text(ayah.english, textAlign: TextAlign.center, style: TextStyle(fontFamily: kSerif, fontSize: 16.5, height: 1.4, fontStyle: FontStyle.italic, color: p.muted)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(border: Border.all(color: p.gold.withValues(alpha: 0.6)), borderRadius: BorderRadius.circular(20)),
            child: Text('${surah.englishName}  ${surah.number}:${ayah.number}', style: TextStyle(fontSize: 12, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: p.gold)),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua, required this.onTap});
  final Dua dua;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Localizations.localeOf(context);
    final ur = L10n.isUr;
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ur ? dua.urduTitle : dua.title, style: TextStyle(fontFamily: ur ? kUrduFont : kSerif, fontSize: ur ? 17 : 19, height: ur ? 2 : 1.3, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 6),
          Text(dua.arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: kArabicFont, fontSize: 24, height: 2.0, color: p.ink)),
          const SizedBox(height: 6),
          if (ur)
            Text(dua.urdu, textDirection: TextDirection.rtl, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUrduFont, fontSize: 14.5, height: 2.1, color: p.ink.withValues(alpha: 0.85)))
          else
            Text(dua.english, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kSerif, fontSize: 15.5, height: 1.4, fontStyle: FontStyle.italic, color: p.muted)),
          const SizedBox(height: 8),
          Text(dua.reference.toUpperCase(), textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: p.gold)),
        ],
      ),
    );
  }
}
