import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/qaza_log.dart';

import 'package:noorvia/core/notification_service.dart';
import 'package:noorvia/core/prayer_alarms.dart';
import 'package:noorvia/features/account/account_screen.dart';
import 'package:noorvia/features/account/login_screen.dart';
import 'package:noorvia/core/auth/account.dart';
import 'package:noorvia/features/dua/dua_screen.dart';
import 'package:noorvia/features/home/home_screen.dart';
import 'package:noorvia/features/masjid/masjid_screen.dart';
import 'package:noorvia/features/masjid/masjid_service.dart';
import 'package:noorvia/features/more/azan_screen.dart';
import 'package:noorvia/features/more/privacy_screen.dart';

import 'package:noorvia/features/more/alert_check_screen.dart';
import 'package:noorvia/features/more/settings_screen.dart';
import 'package:noorvia/features/more/takbir_sheet.dart';
import 'package:noorvia/features/onboarding/onboarding_screen.dart';
import 'package:noorvia/features/prayer/city_picker.dart';
import 'package:noorvia/features/prayer/fasting_times_screen.dart';
import 'package:noorvia/features/prayer/location_sheet.dart';
import 'package:noorvia/features/prayer/masjid_times_screen.dart';
import 'package:noorvia/features/prayer/prayer_ends_sheet.dart';
import 'package:noorvia/features/prayer/prayer_screen.dart';
import 'package:noorvia/features/qibla/qibla_screen.dart';
import 'package:noorvia/features/quran/audio_bar.dart';
import 'package:noorvia/features/quran/editions_screen.dart';
import 'package:noorvia/features/quran/juz_quarters_sheet.dart';
import 'package:noorvia/features/quran/mushaf_screen.dart';
import 'package:noorvia/features/quran/now_playing_screen.dart';
import 'package:noorvia/features/quran/quran_screen.dart';
import 'package:noorvia/features/quran/reader_screen.dart';
import 'package:noorvia/features/quran/tafseer_screen.dart';
import 'package:noorvia/features/shell.dart';
import 'package:noorvia/core/hadith_repo.dart';
import 'package:noorvia/data/hadith_books.dart';
import 'package:noorvia/features/hadith/hadith_book_screen.dart';
import 'package:noorvia/features/hadith/hadith_books_screen.dart';
import 'package:noorvia/features/hadith/hadith_screen.dart';
import 'package:noorvia/features/tools/hijri_screen.dart';
import 'package:noorvia/features/tools/leaderboard_screen.dart';
import 'package:noorvia/features/tools/my_event_sheet.dart';
import 'package:noorvia/features/tools/names_screen.dart';
import 'package:noorvia/features/tools/qaza_screen.dart';
import 'package:noorvia/features/tools/streak_screen.dart';
import 'package:noorvia/features/tools/tasbih_bead_picker.dart';
import 'package:noorvia/features/tools/tasbih_bead_styles.dart';
import 'package:noorvia/features/tools/tasbih_feedback_sheet.dart';
import 'package:noorvia/features/tools/tasbih_history_screen.dart';
import 'package:noorvia/features/tools/tasbih_screen.dart';
import 'package:noorvia/features/tools/tasbih_store.dart';
import 'package:noorvia/features/tools/tasbih_target_sheet.dart';
import 'package:noorvia/features/tools/zakat_screen.dart';

import 'support/harness.dart';

/// Not a hadith: words of the length that the longest titles have.
final longHadith = Hadith(
  id: 12345,
  title: 'title ' * 60,
  arabic: 'كلمة ' * 200,
  text: 'word ' * 300,
  explanation: '${'word ' * 200}\n\n${'word ' * 200}',
  lessons: '${'word ' * 60}\n${'word ' * 60}',
  grade: 'word ' * 30,
  attribution: 'word ' * 60,
  books: const {HadithBook.tirmidhi: '3050, 3051', HadithBook.ahmad: null},
  version: '1.36.0',
  searchKey: '',
);

/// Every screen, on small and wide phones, with large fonts, in every language
/// and themes. A RenderFlex overflow fails the test by itself.
void main() {
  final repo = loadRepo();
  final hadiths = HadithRepo(); // keeps each language after the first screen
  final overpass = FakeOverpass(
    File('test/fixtures/overpass_karachi.json').readAsStringSync(),
  );
  setUpAll(loadFonts);
  // The longest texts: everything is wrong, on a phone with two long steps.
  setUp(
    () => NotificationService.instance.status.value = const AlertStatus(
      notifications: false,
      channel: false,
      volume: false,
      exact: false,
      battery: false,
      manufacturer: 'Xiaomi',
    ),
  );
  tearDown(() => L10n.lang = AppLang.en);

  Widget tab(Widget child) => Scaffold(
    body: SafeArea(child: child),
    bottomNavigationBar: const AudioBar(addBottomInset: true),
  );
  Widget sheet(Future<void> Function(BuildContext) open) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        key: const Key('open'),
        onPressed: () => open(context),
        child: const SizedBox.square(dimension: 48),
      ),
    ),
  );

  final screens = <String, Widget Function()>{
    'shell': () => const AppShell(),
    'alert check': () => const AlertCheckScreen(),
    'home': () => tab(HomeScreen(onNavigate: (_) {})),
    'prayer': () => tab(const PrayerScreen()),
    'qibla': () => tab(const QiblaScreen()),
    'masjid': () =>
        tab(MasjidScreen(service: MasjidService(client: overpass.client))),
    'quran': () => tab(const QuranScreen()),
    'reader': () => ReaderScreen(surah: repo.surah(2)),
    'mushaf': () => const MushafScreen(at: (2, 255)),
    'mushaf opening page': () => const MushafScreen(at: (1, 1)),
    'mushaf last page': () => const MushafScreen(at: (112, 1)),
    'tafseer': () => TafseerScreen(surah: repo.surah(2), ayah: 255),
    'tafseer offline': () => TafseerScreen(surah: repo.surah(2), ayah: 255),
    'editions': () => const EditionsScreen(),
    'quran search': () => tab(const QuranScreen()),
    'now playing': () => const NowPlayingScreen(),
    'names': () => const NamesScreen(),
    'hijri': () => const HijriScreen(),
    'settings': () => const SettingsScreen(),
    'login': () => const LoginScreen(feature: LoginFeature.masjid),
    'account': () => const AccountScreen(),
    'masjid login': () => tab(const MasjidScreen()),
    'privacy': () => const PrivacyScreen(),
    'event sheet': () =>
        sheet((c) => showMyEventSheet(c, year: 1448, month: 6, day: 30)),
    'tasbih': () => const TasbihScreen(),
    'zakat': () => const ZakatScreen(),
    'duas': () => const DuaScreen(),
    'hadith books': () => const HadithBooksScreen(),
    'hadith search': () => const HadithBooksScreen(),
    'hadith list': () => const HadithBookScreen(book: HadithBook.tirmidhi),
    'hadith': () => HadithScreen(hadiths: [longHadith], index: 0),
    'qaza': () => const QazaScreen(),
    'streak': () => const StreakScreen(),
    'leaderboard logged out': () => const LeaderboardScreen(),
    'onboarding': () => const OnboardingScreen(),
    'city picker': () => tab(
      CityPicker(
        header: const SizedBox(),
        countryCode: 'PK',
        selected: null,
        onCity: (_) {},
        onGps: (_) {},
      ),
    ),
    'masjid times': () => const MasjidTimesScreen(),
    'fasting times': () => FastingTimesScreen(month: DateTime(2027, 2)),
    'prayer ends sheet': () =>
        sheet((c) => showPrayerEndsSheet(c, DateTime(2026, 12, 27, 23, 24))),
    'location sheet': () => sheet(showLocationSheet),
    'tasbih history': () => TasbihHistoryScreen(
      days: [
        for (var i = 0; i < 9; i++)
          TasbihDay(DateTime(2026, 12, 27 - i), [
            for (final d in dhikrs) (d, 99999),
          ]),
      ],
    ),
    'empty tasbih history': () => const TasbihHistoryScreen(days: []),
    'tasbih sound sheet': () => sheet(
      (c) => showTasbihFeedback(
        c,
        sound: true,
        vibrate: false,
        onSound: (_) {},
        onVibrate: (_) {},
      ),
    ),
    'juz sheet': () => sheet((c) => showJuzQuarters(c, repo, 14)),
    'target sheet': () => sheet((c) => showTargetSheet(c, 70)),
    'bead sheet': () => sheet((c) => showBeadPicker(c, beadStyles.first)),
    'reciter sheet': () => sheet(showReciterPicker),
    'takbir sheet': () => sheet(showTakbirPicker),
    'prayer azan sheet': () =>
        sheet((c) => showTakbirPicker(c, prayer: (key: 'fajr', name: 'Fajr'))),
    'azan screen': () => const AzanScreen(),
  };

  // Longer than any note on the site, with the notes as the site writes them.
  final note = List.filled(60, 'یہ آزمائشی متن ہے جو صرف لمبائی دیکھتا ہے۔');
  final typed = {'quran search': 'patience', 'hadith search': 'a'};
  final loadsAssets = {
    ...typed.keys,
    for (final n in screens.keys)
      if (n.startsWith('mushaf') || n.startsWith('hadith')) n,
  };

  const variants = <(Size, double)>[
    (Size(320, 568), 1),
    (Size(320, 568), 1.3),
    (Size(320, 568), 2),
    (Size(360, 780), 1),
    (Size(640, 360), 1.3),
  ];

  const tightest = <(Size, double)>[(Size(320, 568), 2), (Size(640, 360), 1.3)];

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name fits every screen size, font size and language', (
      tester,
    ) async {
      mockPlugins();
      for (final lang in AppLang.values) {
        for (final translation in [false, if (name == 'reader') true]) {
          // The newer languages only on the tightest screens: 15 languages on
          // every size would take minutes.
          final all = lang == AppLang.en || lang == AppLang.ur;
          for (final (size, scale) in all ? variants : tightest) {
            setScreen(tester, size);
            final settings = await makeSettings({
              'lang': lang.code,
              'theme': lang == AppLang.en ? 1 : 2,
              'prayerAlerts': true,
              'myEvents':
                  '[{"id":1,"title":"Khandan ki salana dawat aur milad ki mehfil","month":6,"day":30,"remind":true},{"id":2,"title":"Umrah","month":1,"day":2,"year":1448}]',
              'quranReminder': true,
              'showUrdu': true,
              'shift_dhuhr': -5,
              'shift_isha': 10,
              'jamaat_fajr': 23 * 60, // outside its time
              'jamaat_dhuhr': 13 * 60 + 30,
              'jamaat_maghrib': 5,
              'jamaat_isha': 20 * 60 + 15,
              'jamaat_jumuah': 13 * 60 + 45,
              'lastSurah': 3,
              for (final q in QazaPrayer.values) 'qaza_${q.name}': 12345,
              'qaza_made_up': 1234,
              'lastAyah': 1,
              'translationView': translation,
              'extraTranslations': ['pashto_zakaria', 'english_rwwad'],
              'locName': 'Dera Ismail Khan, Pakistan',
              'locLat': 31.83,
              'locLon': 70.9,
            });
            if (name.startsWith('hadith')) {
              await tester.runAsync(() => hadiths.load(lang.code));
            }
            await tester.pumpWidget(
              app(
                build(),
                settings: settings,
                repo: repo,
                audio: FakeAudio(repo.surah(3)),
                hadiths: hadiths,
                texts: FakeTexts(
                  repo,
                  body: name.endsWith('offline') ? null : note.join(' '),
                  notes: '[1] ${note.join(' ')}\n[2] ${note.first}',
                ),
                auth: switch (name) {
                  // With login the leaderboard is on Home.
                  'login' ||
                  'masjid login' ||
                  'shell' ||
                  'home' ||
                  'streak' ||
                  'leaderboard logged out' => FakeAuth(),
                  'account' || 'settings' => FakeAuth(user: FakeAuth.ali),
                  _ => null,
                },
                textScale: scale,
              ),
            );
            await tester.pump(const Duration(milliseconds: 500));
            if (find.byKey(const Key('open')).evaluate().isNotEmpty) {
              await tester.tap(find.byKey(const Key('open')));
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 500));
            }
            if (typed[name] case final text?) {
              await tester.enterText(find.byType(TextField), text);
            }
            if (loadsAssets.contains(name)) {
              for (var i = 0; i < 4; i++) {
                await tester.runAsync(
                  () => Future<void>.delayed(const Duration(milliseconds: 100)),
                );
                await tester.pump(const Duration(milliseconds: 300));
              }
            }
            final reason = '$name ${lang.code} $size x$scale';
            expect(tester.takeException(), isNull, reason: reason);
            if (loadsAssets.contains(name)) {
              expect(
                find.byType(CircularProgressIndicator),
                findsNothing,
                reason: '$reason is still loading',
              );
            }
            final lists = find.byType(Scrollable).evaluate().where((e) {
              final w = e.widget as Scrollable;
              return w.axisDirection == AxisDirection.down;
            }).toList();
            if (lists.isNotEmpty) {
              final state =
                  (lists.last as StatefulElement).state as ScrollableState;
              for (var i = 1; i <= 8 && state.position.hasPixels; i++) {
                state.position.jumpTo(
                  (i * size.height * 0.6).clamp(
                    0,
                    state.position.maxScrollExtent,
                  ),
                );
                await tester.pump(const Duration(milliseconds: 50));
                expect(tester.takeException(), isNull, reason: reason);
              }
            }
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    });
  }
}
