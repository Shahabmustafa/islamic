import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/features/dua/dua_screen.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/masjid/masjid_screen.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';
import 'package:testing_project/features/more/settings_screen.dart';
import 'package:testing_project/features/onboarding/onboarding_screen.dart';
import 'package:testing_project/features/prayer/city_picker.dart';
import 'package:testing_project/features/prayer/fasting_times_screen.dart';
import 'package:testing_project/features/prayer/location_sheet.dart';
import 'package:testing_project/features/prayer/masjid_times_screen.dart';
import 'package:testing_project/features/prayer/prayer_ends_sheet.dart';
import 'package:testing_project/features/prayer/prayer_screen.dart';
import 'package:testing_project/features/qibla/qibla_screen.dart';
import 'package:testing_project/features/quran/audio_bar.dart';
import 'package:testing_project/features/quran/now_playing_screen.dart';
import 'package:testing_project/features/quran/quran_screen.dart';
import 'package:testing_project/features/quran/reader_screen.dart';
import 'package:testing_project/features/shell.dart';
import 'package:testing_project/features/tools/hijri_screen.dart';
import 'package:testing_project/features/tools/names_screen.dart';
import 'package:testing_project/features/tools/tasbih_bead_picker.dart';
import 'package:testing_project/features/tools/tasbih_bead_styles.dart';
import 'package:testing_project/features/tools/tasbih_screen.dart';
import 'package:testing_project/features/tools/zakat_screen.dart';

import 'support/harness.dart';

/// Every screen, on small and wide phones, with large fonts, in both languages
/// and themes. A RenderFlex overflow fails the test by itself.
void main() {
  final repo = loadRepo();
  final overpass = FakeOverpass(
    File('test/fixtures/overpass_karachi.json').readAsStringSync(),
  );
  setUpAll(loadFonts);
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
    'home': () => tab(HomeScreen(onNavigate: (_) {})),
    'prayer': () => tab(const PrayerScreen()),
    'qibla': () => tab(const QiblaScreen()),
    'masjid': () =>
        tab(MasjidScreen(service: MasjidService(client: overpass.client))),
    'quran': () => tab(const QuranScreen()),
    'reader': () => ReaderScreen(surah: repo.surah(2)),
    'now playing': () => const NowPlayingScreen(),
    'names': () => const NamesScreen(),
    'hijri': () => const HijriScreen(),
    'settings': () => const SettingsScreen(),
    'tasbih': () => const TasbihScreen(),
    'zakat': () => const ZakatScreen(),
    'duas': () => const DuaScreen(),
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
    'bead sheet': () =>
        sheet((c) => showBeadPicker(c, beadStyles.first)),
    'reciter sheet': () => sheet(showReciterPicker),
  };

  const variants = <(Size, double)>[
    (Size(320, 568), 1),
    (Size(320, 568), 1.3),
    (Size(320, 568), 2),
    (Size(360, 780), 1),
    (Size(640, 360), 1.3),
  ];

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name fits every screen size, font size and language', (
      tester,
    ) async {
      mockPlugins();
      for (final lang in AppLang.values) {
        for (final translation in [false, if (name == 'reader') true]) {
          for (final (size, scale) in variants) {
            setScreen(tester, size);
            final settings = await makeSettings({
              'lang': lang.code,
              'theme': lang == AppLang.en ? 1 : 2,
              'prayerAlerts': true,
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
              'lastAyah': 1,
              'translationView': translation,
              'locName': 'Dera Ismail Khan, Pakistan',
              'locLat': 31.83,
              'locLon': 70.9,
            });
            await tester.pumpWidget(
              app(
                build(),
                settings: settings,
                repo: repo,
                audio: FakeAudio(repo.surah(3)),
                textScale: scale,
              ),
            );
            await tester.pump(const Duration(milliseconds: 500));
            if (find.byKey(const Key('open')).evaluate().isNotEmpty) {
              await tester.tap(find.byKey(const Key('open')));
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 500));
            }
            final reason = '$name ${lang.code} $size x$scale';
            expect(tester.takeException(), isNull, reason: reason);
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
