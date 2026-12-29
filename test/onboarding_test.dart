import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/settings.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/data/countries.dart';
import 'package:noorvia/features/dua/dua_screen.dart';
import 'package:noorvia/features/hadith/hadith_books_screen.dart';
import 'package:noorvia/features/more/settings_screen.dart';
import 'package:noorvia/features/onboarding/onboarding_screen.dart';
import 'package:noorvia/features/quran/editions_screen.dart';
import 'package:noorvia/features/quran/reader_screen.dart';
import 'package:noorvia/features/quran/tafseer_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Future<AppSettings> open(
    WidgetTester tester,
    Widget home, {
    Map<String, Object> values = const {},
    String? body,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    mockPlugins();
    setScreen(tester, size);
    final s = await makeSettings(values);
    await tester.pumpWidget(
      app(
        home,
        settings: s,
        repo: repo,
        texts: FakeTexts(repo, body: body),
        textScale: textScale,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    return s;
  }

  bool canContinue(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  group('first launch', () {
    testWidgets('goes on only after a country and a language', (tester) async {
      final s = await open(tester, const OnboardingScreen());
      expect(find.text('Choose your country'), findsOneWidget);
      expect(canContinue(tester), false);
      await tap(tester, find.text('Pakistan'));
      expect(canContinue(tester), true);
      await tap(tester, find.byType(FilledButton));

      // English is not chosen just because it is the start value.
      expect(find.text('Choose your language'), findsOneWidget);
      expect(canContinue(tester), false);
      await tap(tester, find.text('اردو'));
      expect(canContinue(tester), true);
      expect(s.lang, AppLang.ur);
      await tap(tester, find.byType(FilledButton));
      expect(find.text(tr('Choose your city')), findsOneWidget);
      expect(s.onboarded, false);
      await tap(tester, find.byType(TextButton).last);
      expect([s.onboarded, s.countryCode, s.lang], [true, 'PK', AppLang.ur]);
    });

    testWidgets('skipping the country leaves the app in English', (
      tester,
    ) async {
      // A language left from an earlier, unfinished start.
      final s = await open(
        tester,
        const OnboardingScreen(),
        values: {'lang': 'ur'},
      );
      await tap(tester, find.text(tr('Skip for now')));
      expect([s.onboarded, s.countryCode, s.lang], [true, null, AppLang.en]);
    });

    testWidgets('skipping the language keeps the country', (tester) async {
      final s = await open(tester, const OnboardingScreen());
      await tap(tester, find.text('Pakistan'));
      await tap(tester, find.byType(FilledButton));
      await tap(tester, find.text('اردو'));
      await tap(tester, find.text(tr('Skip for now')));
      expect(find.text('Choose your city'), findsOneWidget);
      await tap(tester, find.text('Use Islamabad for now'));
      expect([s.onboarded, s.countryCode, s.lang], [true, 'PK', AppLang.en]);
    });

    testWidgets('the back button goes one step back', (tester) async {
      await open(tester, const OnboardingScreen());
      await tap(tester, find.text('Pakistan'));
      await tap(tester, find.byType(FilledButton));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Choose your country'), findsOneWidget);
      expect(canContinue(tester), true);
    });

    testWidgets('the language step fits every size and language', (
      tester,
    ) async {
      for (final (size, scale) in [
        (const Size(320, 568), 1.0),
        (const Size(320, 568), 2.0),
        (const Size(640, 360), 1.3),
      ]) {
        for (final lang in AppLang.values) {
          await open(
            tester,
            const OnboardingScreen(),
            values: {'lang': lang.code},
            size: size,
            textScale: scale,
          );
          // The list may start below the edge of a small screen.
          for (var i = 0; i < 20; i++) {
            if (find.byType(CountryFlag).hitTestable().evaluate().isNotEmpty) {
              break;
            }
            await tester.drag(find.byType(ListView), const Offset(0, -60));
            await tester.pump();
          }
          await tap(tester, find.byType(CountryFlag).hitTestable().first);
          await tap(tester, find.byType(FilledButton));
          expect(find.byType(CountryFlag), findsNothing);
          expect(tester.takeException(), isNull, reason: '${lang.code} $size');
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  });

  test('a country is found by its name in any language', () {
    expect(searchCountries('پاک').map((c) => c.code), ['PK']);
    expect(searchCountries('Almanya').map((c) => c.code), ['DE']);
  });

  group('only Settings has a choice of language', () {
    final names = [
      for (final l in AppLang.values) ...{l.native, l.english},
    ];

    testWidgets('no other screen lists languages', (tester) async {
      for (final screen in [
        const DuaScreen(),
        const HadithBooksScreen(),
        TafseerScreen(surah: repo.surah(1), ayah: 1),
        ReaderScreen(surah: repo.surah(1)),
      ]) {
        await open(tester, screen, values: {'lang': 'tr'}, body: 'metin');
        if (screen is ReaderScreen) {
          await tester.tap(find.byTooltip(tr('Display settings')));
          await tester.pump(const Duration(seconds: 1));
        }
        for (final n in names) {
          expect(find.text(n), findsNothing, reason: '$screen $n');
        }
        expect(find.byType(Switch), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the offline screen has only the language of the app', (
      tester,
    ) async {
      await open(tester, const EditionsScreen(), values: {'lang': 'hi'});
      expect(find.text(tr('Hindi')), findsNWidgets(2));
      expect(find.byType(Switch), findsNothing);
      expect(find.byType(SmallButton), findsNWidgets(2));
    });

    testWidgets('a new language in Settings changes the translation', (
      tester,
    ) async {
      final s = await open(
        tester,
        const SettingsScreen(),
        size: const Size(360, 5000),
        body: 'परीक्षण',
      );
      expect(find.text('Urdu translation'), findsNothing);
      await tap(tester, find.text('Language'));
      await tap(tester, find.text('हिन्दी'));
      expect(s.lang, AppLang.hi);
      expect(find.text('परीक्षण'), findsOneWidget);
    });
  });

  group('the reader', () {
    final english = repo.surah(112).ayahs.first.english;
    final urdu = repo.surah(112).ayahs.first.urdu;
    Future<void> read(WidgetTester tester, String lang, {String? body}) => open(
      tester,
      ReaderScreen(surah: repo.surah(112)),
      // Switches of an older version have no effect any more.
      values: {
        'lang': lang,
        'translationView': true,
        'showUrdu': true,
        'showEnglish': true,
        'extraTranslations': ['pashto_rwwad'],
      },
      body: body,
      size: const Size(360, 3000),
    );

    testWidgets('shows one translation, the one of the app', (tester) async {
      await read(tester, 'ur');
      expect(find.text(urdu), findsOneWidget);
      expect(find.text(english), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await read(tester, 'hi', body: 'परीक्षण');
      expect(find.text('परीक्षण'), findsNWidgets(4));
      expect(find.text(english), findsNothing);
      expect(find.text(urdu), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await read(tester, 'ms');
      expect(find.text(english), findsOneWidget);
    });

    testWidgets('shows English while the translation cannot be loaded', (
      tester,
    ) async {
      await read(tester, 'hi');
      expect(find.text(english), findsOneWidget);
      expect(find.text(tr('Try again')), findsOneWidget);
    });

    testWidgets('has no translation tab in Arabic', (tester) async {
      await read(tester, 'ar');
      expect(find.text(tr('Translation')), findsNothing);
      expect(find.text(english), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
