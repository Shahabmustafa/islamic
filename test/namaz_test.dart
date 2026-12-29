import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/hadith_repo.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/l10n/words.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/data/namaz_guide.dart';
import 'package:noorvia/data/namaz_recitations.dart';
import 'package:noorvia/features/hadith/hadith_screen.dart';
import 'package:noorvia/features/namaz/namaz_screen.dart';
import 'package:noorvia/features/namaz/namaz_step_screen.dart';

import 'support/harness.dart';

final _files = {
  for (final lang in AppLang.values)
    lang.code: File('assets/hadith/${lang.code}.bin').readAsBytesSync(),
};

/// Every hadith of the assets in one language.
String _all(String code) {
  final file = jsonDecode(utf8.decode(gzip.decode(_files[code]!))) as Map;
  return [
    for (final r in (file['hadiths'] as List).cast<List<dynamic>>())
      '${r[2]}\n${r[3]}',
  ].join('\n');
}

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  final recited = [
    for (final step in namazSteps)
      for (final words in step.words)
        if (words is SaidWords) words.recitation,
  ];

  group('data', () {
    test('the words are in the hadiths of the app, unchanged', () {
      // Only in the Musannaf; tool/build_namaz_texts.py compares these.
      const elsewhere = [
        Recitations.sana,
        Recitations.taawwudh,
        Recitations.ruku,
        Recitations.sajda,
        Recitations.qunoot,
      ];
      final arabic = _all('ar');
      for (final r in recited) {
        if (!elsewhere.contains(r)) expect(arabic, contains(r.arabic));
      }
      for (final code in _files.keys) {
        final all = _all(code);
        for (final r in recited) {
          if (r == Recitations.qunoot) continue;
          for (final line in r.meanings[code]?.split('\n') ?? const []) {
            expect(all, contains(line), reason: code);
          }
        }
      }
    });

    test('there is always an English meaning', () {
      for (final r in recited) {
        expect(r.meanings['en'], isNotEmpty);
      }
    });

    test('every hadith is in every language, with the books named', () {
      final references = [
        for (final step in namazSteps) ...step.references,
        ...rakatSources,
      ].whereType<HadithReference>();
      for (final code in ['ar', 'en']) {
        final all = {
          for (final h in parseHadiths((
            arabic: _files['ar']!,
            shown: [(code, _files[code]!)],
          )))
            h.id: h,
        };
        for (final r in references) {
          expect(all[r.id]?.books, r.books, reason: '$code ${r.id}');
        }
      }
    });

    test('the rakats of a day', () {
      expect([for (final p in dailyRakats) p.total], [4, 12, 8, 5, 17]);
      expect(rakatsPerDay(RakatKind.farz), 17);
      expect(rakatsPerDay(RakatKind.sunnah), 12);
      expect(rakatsPerDay(RakatKind.witr), 3);
    });

    test('every text of the guide is translated', () {
      final texts = {
        for (final (part, steps) in namazParts) ...[
          part,
          for (final s in steps) ...[
            s.title,
            s.instruction,
            ?s.after,
            ?s.women,
            ?s.behindImam,
          ],
        ],
        for (final k in RakatKind.values) ...[k.title, k.explanation],
        fridayRakats.name,
        fridayRakats.note!,
      };
      for (final lang in AppLang.values.skip(1)) {
        expect(wordsByLanguage[lang.code]!.keys, containsAll(texts));
      }
    });
  });

  group('screens', () {
    Future<void> open(
      WidgetTester tester,
      Widget screen, {
      String lang = 'en',
      String theme = 'light',
      Size size = const Size(360, 780),
      double textScale = 1,
      HadithRepo? hadiths,
    }) async {
      mockPlugins();
      setScreen(tester, size);
      await tester.pumpWidget(
        app(
          screen,
          settings: await makeSettings({
            'lang': lang,
            'theme': theme == 'dark' ? 2 : 1,
          }),
          repo: repo,
          textScale: textScale,
          hadiths: hadiths,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('goes through the steps and their edges', (tester) async {
      await open(tester, const NamazScreen());
      await tester.tap(find.text('1. Takbeer'));
      await tester.pumpAndSettle();
      expect(find.text(Recitations.takbeer.arabic), findsOneWidget);
      expect(find.text('Allah is the Greatest'), findsOneWidget);
      await tester.tap(find.byTooltip('Next step'));
      await tester.pumpAndSettle();
      expect(find.text('Sana'), findsOneWidget);
      expect(find.text('\u20662 / 15\u2069'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous step'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Previous step'));
      await tester.pumpAndSettle();
      expect(find.text('\u20661 / 15\u2069'), findsOneWidget);
    });

    testWidgets('says when a meaning is only there in English', (tester) async {
      Future<int> notes(String lang, String title) async {
        final i = namazSteps.indexWhere((s) => s.title == title);
        await open(tester, NamazStepScreen(index: i), lang: lang);
        final n = find
            .text(
              tr(
                'Shown in English, because the source has no translation in your language.',
              ),
            )
            .evaluate()
            .length;
        await tester.pumpWidget(const SizedBox());
        return n;
      }

      expect(await notes('ur', 'Ruku'), 1);
      expect(await notes('ur', 'Sana'), 0);
      expect(await notes('en', 'Ruku'), 0);
      expect(await notes('ar', 'Ruku'), 0);
    });

    testWidgets('a source opens its hadith', (tester) async {
      final hadiths = HadithRepo(
        read: (asset) async =>
            ByteData.sublistView(File(asset).readAsBytesSync()),
      );
      await open(
        tester,
        const NamazStepScreen(index: 0),
        size: const Size(360, 2000),
        hadiths: hadiths,
      );
      await tester.tap(find.textContaining('803'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      // Isolates need the real clock.
      final spinner = find.byType(CircularProgressIndicator);
      for (var i = 0; i < 250 && spinner.evaluate().isNotEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      final screen = tester.widget<HadithScreen>(find.byType(HadithScreen));
      expect(screen.hadiths[screen.index].id, 65098);
      expect(screen.hadiths, hasLength(2));
    });

    testWidgets('a failed load has a way back', (tester) async {
      await open(
        tester,
        const NamazStepScreen(index: 0),
        size: const Size(360, 2000),
        hadiths: HadithRepo(read: (_) async => throw Exception('gone')),
      );
      await tester.tap(find.textContaining('803'));
      await tester.pumpAndSettle();
      expect(find.byType(StateMessage), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });

    for (final lang in AppLang.values) {
      testWidgets('fits a small screen and a large font: ${lang.english}', (
        tester,
      ) async {
        // One height shows whole pages, so that every row is laid out.
        const size = Size(320, 9000);
        await open(
          tester,
          const NamazScreen(),
          lang: lang.code,
          size: size,
          textScale: 1.5,
        );
        await tester.tap(find.text(tr('Rakats')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (var i = 0; i < namazSteps.length; i++) {
          await open(
            tester,
            NamazStepScreen(key: ValueKey(i), index: i),
            lang: lang.code,
            theme: 'dark',
            size: size,
            textScale: 1.5,
          );
          expect(tester.takeException(), isNull, reason: '$i');
        }
      });
    }
  });
}
