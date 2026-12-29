import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/l10n/words.dart';
import 'package:testing_project/core/quran_repo.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/data/countries.dart';
import 'package:testing_project/data/duas.dart';
import 'package:testing_project/data/names.dart';
import 'package:testing_project/data/quran_editions.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/onboarding/onboarding_screen.dart';

import 'support/harness.dart';

/// Texts that stay in English: names of people and editions, in languages with
/// Latin letters.
const properNames = {
  'Fateh Muhammad Jalandhry',
  'Sahih International',
  'Abu Zakaria Abdussalam',
  'Muhammad Junagarhi',
  'Aaqib Azeez',
};

const bismillah =
    'In the name of Allah, the Entirely Merciful, the Especially Merciful.';

void main() {
  tearDown(() => L10n.lang = AppLang.en);

  group('words', () {
    // Published translations of the names' meanings are only there in Urdu.
    final meanings = {for (final n in divineNames) n.meaning};
    // Languages without Arabic letters show the surah names as they are.
    final surahNames = {for (final s in loadRepo().surahs) s.englishName};
    final slots = RegExp(r'\{(\d)(?::([^}]*))?\}');

    for (final lang in AppLang.values.skip(1)) {
      final words = wordsByLanguage[lang.code] ?? const {};

      test('${lang.english} has every text of the app', () {
        final missing = {
          for (final k in wordsByLanguage['ur']!.keys)
            if (!words.containsKey(k)) k,
        };
        expect(
          missing.difference({
            ...meanings,
            ...properNames,
            ...surahNames,
            bismillah,
          }),
          isEmpty,
        );
        expect(words.values.where((v) => v.isEmpty), isEmpty);
      });

      test('${lang.english} keeps the values inside each text', () {
        for (final MapEntry(:key, :value) in words.entries) {
          Set<String> used(String s) => {
            for (final m in slots.allMatches(s))
              if (m[2] == null) m[1]!,
          };
          expect(used(value), used(key), reason: key);
          expect('%s'.allMatches(value).length, '%s'.allMatches(key).length);
          for (final m in slots.allMatches(value)) {
            if (m[2] case final forms?) {
              expect(
                forms.split('|'),
                hasLength(lang == AppLang.ar ? 3 : 2),
                reason: key,
              );
            }
          }
        }
      });
    }

    test('the titles of the duas are translated', () {
      for (final lang in AppLang.values.skip(1)) {
        final words = wordsByLanguage[lang.code]!;
        expect(words.keys, containsAll([for (final d in duas) d.title]));
      }
    });
  });

  test('a number picks the form of the word next to it', () {
    L10n.lang = AppLang.de;
    expect(tr('1 days'), '1 Tag');
    expect(tr('5 days'), '5 Tage');
    L10n.lang = AppLang.fr;
    expect(tr('1 ayah'), '1 verset');
    expect(tr('286 ayahs'), '286 versets');
    L10n.lang = AppLang.ar;
    expect(tr('3 days'), '3 أيام');
    expect(tr('11 days'), '11 يومًا');
    expect(tr('103 days'), '103 أيام');
  });

  test('dates are translated once', () {
    // "May" is the start of the Turkish word for it.
    L10n.lang = AppLang.tr;
    expect(tr('Last updated 3 May 2026'), contains('3 Mayıs 2026'));
    L10n.lang = AppLang.id;
    expect(tr('Monday, 27 December 2026'), 'Senin, 27 Desember 2026');
    L10n.lang = AppLang.fa;
    expect(tr('18 Rajab 1448'), '18 رجب 1448');
  });

  test('surah names are in Arabic letters where the language uses them', () {
    final surahs = loadRepo().surahs;
    for (final lang in [AppLang.ar, AppLang.fa, AppLang.ps, AppLang.ur]) {
      L10n.lang = lang;
      for (final s in surahs) {
        expect(tr(s.englishName), isNot(s.englishName));
      }
    }
    L10n.lang = AppLang.ar;
    expect(tr('Al-Baqara 2:255'), 'البقرة 2:255');
    expect(tr('Al-Baqara • Ayah 2'), 'البقرة • الآية 2');
    expect(tr('Al-Baqara, ayah 2'), 'البقرة، الآية 2');
    L10n.lang = AppLang.ur;
    expect(tr('Al-Baqara 2:255'), 'البقرۃ 2:255');
    L10n.lang = AppLang.hi;
    expect(tr('Al-Baqara 2:255'), 'Al-Baqara 2:255');
  });

  test('what the user typed is not translated', () {
    L10n.lang = AppLang.de;
    expect(tr('Nothing found for "12 May"'), contains('"12 May"'));
  });

  test('capitals are only for English headings', () {
    expect(trUpper('Next prayer'), 'NEXT PRAYER');
    L10n.lang = AppLang.tr;
    expect(trUpper('Next'), tr('Next'));
  });

  group('countries', () {
    test('every language is the language of a country, and the other way', () {
      final used = {for (final c in countries) c.lang};
      // Persian is also read in Afghanistan, Tamil in Sri Lanka.
      expect(AppLang.values.toSet().difference(used), {AppLang.ta});
    });

    test('are found by their translated name in any case', () {
      L10n.lang = AppLang.fr;
      expect(searchCountries('allem').map((c) => c.code), ['DE']);
    });
  });

  group('the Quran translation follows the language', () {
    Future<AppSettings> fresh([Map<String, Object> values = const {}]) async {
      SharedPreferences.setMockInitialValues(values);
      return AppSettings(await SharedPreferences.getInstance());
    }

    test('one translation is on, the one of the language', () async {
      final s = await fresh();
      for (final lang in [...AppLang.values, AppLang.en]) {
        s.setLang(lang);
        final edition = editionForLanguage(lang.code);
        expect(edition?.languageCode ?? lang.code, lang.code);
        expect(s.showUrdu, lang == AppLang.ur, reason: lang.code);
        expect(
          s.showEnglish,
          lang == AppLang.en || lang == AppLang.ms,
          reason: lang.code,
        );
        expect(s.extraTranslations, [?edition?.key], reason: lang.code);
      }
    });

    test('a translation the user added stays on, and all is saved', () async {
      final s = await fresh({
        'extraTranslations': ['english_rwwad'],
      });
      s.setLang(AppLang.hi);
      s.setLang(AppLang.hi);
      s.setLang(AppLang.tr);
      s.completeOnboarding();
      final again = AppSettings(await SharedPreferences.getInstance());
      expect(again.lang, AppLang.tr);
      expect(again.extraTranslations, ['english_rwwad', 'turkish_rwwad']);
    });
  });

  group('screens', () {
    setUpAll(loadFonts);
    final repo = loadRepo();

    testWidgets('open in every language, in its direction', (tester) async {
      mockPlugins();
      setScreen(tester, const Size(360, 780));
      for (final lang in AppLang.values) {
        await tester.pumpWidget(
          app(
            const OnboardingScreen(),
            settings: await makeSettings({'lang': lang.code}),
            repo: repo,
          ),
        );
        await tester.pump();
        final context = tester.element(find.byType(OnboardingScreen));
        expect(Localizations.localeOf(context), lang.locale);
        expect(
          Directionality.of(context),
          lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
          reason: lang.code,
        );
        // Flutter's own texts are there too, also for Hausa and Pashto.
        expect(MaterialLocalizations.of(context).okButtonLabel, isNotEmpty);
        expect(tester.takeException(), isNull, reason: lang.code);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the verse on Home is in the language of the app', (
      tester,
    ) async {
      mockPlugins();
      Future<void> open(AppLang lang, String? body) async {
        setScreen(tester, const Size(360, 4000));
        final settings = await makeSettings();
        settings.setLang(lang);
        await tester.pumpWidget(
          app(
            Scaffold(body: HomeScreen(onNavigate: (_) {})),
            settings: settings,
            repo: repo,
            texts: FakeTexts(repo, body: body),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
      }

      final english = find.byWidgetPredicate(
        (w) => w is RichText && _englishAyahs(repo).contains(w.text.toPlainText()),
      );
      await open(AppLang.hi, 'परीक्षण');
      expect(find.text('परीक्षण'), findsOneWidget);
      expect(english, findsNothing);
      await tester.pumpWidget(const SizedBox());

      // Without internet the first time, the bundled English one is shown.
      await open(AppLang.hi, null);
      expect(english, findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      // Arabic needs no translation of the ayah.
      await open(AppLang.ar, null);
      expect(english, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}

Set<String>? _english;
Set<String> _englishAyahs(QuranRepo repo) => _english ??= {
  for (final s in repo.surahs)
    for (final a in s.ayahs) a.english,
};
