import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/format.dart';
import 'package:testing_project/core/mushaf_layout.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/features/quran/mushaf_ornament.dart';
import 'package:testing_project/features/quran/mushaf_screen.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadFonts);
  final repo = loadRepo();
  final json = File('assets/data/mushaf_lines.json').readAsStringSync();
  final layout = MushafLayout.parse(repo, json);

  group('Quran text', () {
    test('no surah but Al-Fatihah starts its ayahs with the Bismillah', () {
      // First ayahs in the data that still carry it, whatever its spelling.
      final marks = RegExp('[\u064B-\u065F\u0670]');
      final opening = repo.bismillah.replaceAll(marks, '');
      for (final s in repo.surahs.skip(1)) {
        final first = s.ayahs.first.arabic;
        expect(first.trim(), isNotEmpty);
        expect(
          first.replaceAll(marks, '').startsWith(opening),
          false,
          reason: 'surah ${s.number}',
        );
      }
    });
  });

  group('Mushaf layout', () {
    test('604 pages of 15 lines, 8 on the two opening pages', () {
      expect(layout.pageCount, 604);
      for (var p = 1; p <= 604; p++) {
        expect(layout.page(p).length, p <= 2 ? 8 : 15, reason: 'page $p');
      }
    });

    test('every word of every ayah appears once and in order', () {
      final words = [
        for (var p = 1; p <= 604; p++)
          for (final l in layout.page(p).whereType<TextLine>()) ...l.words,
      ];
      var i = 0;
      for (final s in repo.surahs) {
        for (final a in s.ayahs) {
          final expected = MushafLayout.wordsOf(a.arabic);
          for (final (n, w) in expected.indexed) {
            expect(words[i].text, w, reason: '${s.number}:${a.number}');
            expect(words[i].ayah, same(a));
            expect(words[i].endsAyah, n == expected.length - 1);
            i++;
          }
        }
      }
      expect(i, words.length);
    });

    test('every surah has a title and, except two, a Bismillah', () {
      var bismillahs = 0;
      final titles = <int>[];
      for (var p = 1; p <= 604; p++) {
        final lines = layout.page(p);
        for (final (i, l) in lines.indexed) {
          if (l is SurahTitleLine) {
            titles.add(l.surah.number);
            // A title at the foot of a page would be cut off from its surah.
            expect(i, lessThan(lines.length - 1), reason: 'page $p');
          }
          if (l is BismillahLine) bismillahs++;
        }
      }
      expect(titles, [for (var i = 1; i <= 114; i++) i]);
      expect(bismillahs, 112);
    });

    test('well-known places are on their pages of the Madinah mushaf', () {
      const pages = {
        (1, 1): 1,
        (2, 1): 2,
        (2, 142): 22,
        (2, 255): 42,
        (3, 1): 50,
        (18, 1): 293,
        (36, 1): 440,
        (55, 1): 531,
        (67, 1): 562,
        (78, 1): 582,
        (112, 1): 604,
        (114, 6): 604,
      };
      pages.forEach((at, page) {
        expect(layout.pageOf(at.$1, at.$2), page, reason: '$at');
      });
    });

    test('data that does not fit the text is refused', () {
      expect(
        () => MushafLayout.parse(repo, '{"words":77429,"pages":[[0]]}'),
        throwsStateError,
      );
    });
  });

  testWidgets('no line has to shrink to an unreadable size', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    var smaller = 0, all = 0;
    for (var p = 1; p <= 604; p++) {
      for (final l in layout.page(p).whereType<TextLine>()) {
        final text = [
          for (final w in l.words)
            w.endsAyah
                ? '${w.text}\u00A0\u06DD${arabicDigits(w.ayah.number)}'
                : w.text,
        ].join(' ');
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: ArabicText.style(context, size: 20, height: 1.7),
          ),
          textDirection: TextDirection.rtl,
          locale: const Locale('ar'),
          textAlign: TextAlign.left,
        )..layout();
        final width = painter.width / 20;
        painter.dispose();
        all++;
        if (width > MushafPageView.lineWidth) smaller++;
        expect(width, lessThan(MushafPageView.lineWidth * 1.4), reason: 'p$p');
      }
    }
    expect(smaller / all, lessThan(0.3));
  });

  // A lost word is the worst fault a mushaf can have, so all pages are drawn.
  // Split by width, as fonts round differently at every size.
  for (final width in const [320.0, 360.0, 393.0, 412.0, 780.0]) {
    testWidgets('all words are drawn on every page at $width', (tester) async {
      setScreen(tester, Size(width, 700));
      final settings = await makeSettings({});
      final shown = ValueNotifier(1);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, p, _) => MushafPageView(
                key: ValueKey(p),
                lines: layout.page(p),
                top: layout.top(p),
                number: p,
                playing: null,
                onAyah: (_) {},
              ),
            ),
          ),
          settings: settings,
          repo: repo,
        ),
      );
      for (var p = 1; p <= 604; p++) {
        shown.value = p;
        await tester.pump();
        expect(tester.takeException(), isNull);
        final lines = layout.page(p).whereType<TextLine>().toList();
        final drawn = tester
            .widgetList<CustomPaint>(find.byKey(const Key('mushaf line')))
            .map((w) => w.painter! as MushafLinePainter)
            .toList();
        expect(drawn.length, lines.length);
        for (final (i, d) in drawn.indexed) {
          final reason = 'page $p line $i';
          final text = d.text.plainText;
          for (final w in lines[i].words) {
            expect(text, contains(w.text), reason: reason);
          }
          expect(d.text.computeLineMetrics().length, 1, reason: reason);
          expect(d.text.didExceedMaxLines, false, reason: reason);
          // Every letter has a box, and all of them are inside the margins.
          final boxes = d.text.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          );
          for (final b in boxes) {
            expect(b.left + d.dx, greaterThan(-1), reason: reason);
            expect(b.right + d.dx, lessThan(width - 39), reason: reason);
          }
          // The end of the line; an ayah number is one glyph with its sign.
          final last = d.text.getBoxesForSelection(
            TextSelection(
              baseOffset: text.lastIndexOf(RegExp('[ \u00A0]')) + 1,
              extentOffset: text.length,
            ),
          );
          expect(last, isNotEmpty, reason: reason);
        }
        // The border goes around the text and stays on the screen.
        final border = tester.getRect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is MushafFramePainter,
          ),
        );
        expect(border.left, greaterThanOrEqualTo(0), reason: 'page $p');
        expect(border.right, lessThanOrEqualTo(width), reason: 'page $p');
        final inside = border.deflate(MushafOrnament.band);
        for (final e in find.byKey(const Key('mushaf line')).evaluate()) {
          final line = tester.getRect(find.byElementPredicate((x) => x == e));
          expect(inside.contains(line.topLeft), true, reason: 'page $p');
          expect(inside.contains(line.bottomRight), true, reason: 'page $p');
          // Lower rows would put waqf signs above the ruled line, where they
          // seem to belong to the line before.
          final text =
              ((e.widget as CustomPaint).painter! as MushafLinePainter).text;
          expect(
            line.height / text.text!.style!.fontSize!,
            greaterThanOrEqualTo(2.29),
            reason: 'page $p',
          );
        }
        for (final e in find.byType(RichText).evaluate()) {
          final box = e.renderObject! as RenderParagraph;
          final height = box.getFullHeightForCaret(
            const TextPosition(offset: 0),
          );
          expect(box.size.height, lessThan(height * 1.9), reason: 'title p$p');
        }
      }
    });
  }

  group('Mushaf screen', () {
    Future<FakeAudio> open(
      WidgetTester tester, {
      (int, int)? at,
      Map<String, Object> saved = const {},
      FakeAudio? audio,
    }) async {
      mockPlugins();
      setScreen(tester, const Size(360, 780));
      final a = audio ?? FakeAudio();
      final settings = await makeSettings(saved);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          app(
            MushafScreen(at: at),
            settings: settings,
            repo: repo,
            audio: a,
          ),
        );
        // The page layout loads in real time, which varies with the machine.
        for (var i = 0; i < 200; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
          if (find.byType(MushafPageView).evaluate().isNotEmpty) break;
        }
      });
      await tester.pumpAndSettle();
      return a;
    }

    int page(WidgetTester tester) =>
        tester.widget<MushafPageView>(find.byType(MushafPageView).first).number;

    testWidgets('opens at the ayah, else at the page read last', (
      tester,
    ) async {
      await open(tester, at: (2, 255));
      expect(page(tester), 42);
      await tester.pumpWidget(const SizedBox());
      await open(tester, saved: {'mushafPage': 300});
      expect(page(tester), 300);
    });

    testWidgets('turns like a mushaf and stays there', (tester) async {
      final audio = await open(tester, saved: {'mushafPage': 300});
      // The next page comes in from the left.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await tester.pumpAndSettle();
      expect(page(tester), 301);

      // Rebuilds, minutes of waiting and turning the phone do not move it.
      audio.notifyListeners();
      await tester.pump(const Duration(minutes: 10));
      expect(page(tester), 301);
      setScreen(tester, const Size(780, 360));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(page(tester), 301);
      setScreen(tester, const Size(360, 780));
      await tester.pumpAndSettle();
      expect(page(tester), 301);
    });

    testWidgets('follows the recitation only from the page that is open', (
      tester,
    ) async {
      final baqarah = repo.surah(2);
      int lastOn(int page) => baqarah.ayahs
          .lastWhere((a) => layout.pageOf(2, a.number) == page)
          .number;
      final audio = FakeAudio(baqarah)..ayahIndex = lastOn(5) - 1;
      await open(tester, at: (2, lastOn(5)), audio: audio);
      expect(page(tester), 5);

      audio.ayahIndex = audio.ayahIndex! + 1;
      audio.notifyListeners();
      await tester.pumpAndSettle();
      expect(page(tester), 6);

      // Now the reader looks something up on another page.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await tester.pumpAndSettle();
      expect(page(tester), 8);
      for (var n = lastOn(6) - 1; n <= lastOn(7) + 1; n++) {
        audio.ayahIndex = n;
        audio.notifyListeners();
        await tester.pumpAndSettle();
        expect(page(tester), 8);
      }
    });

    testWidgets('go to page checks the number', (tester) async {
      await open(tester, saved: {'mushafPage': 10});
      await tester.tap(find.text('Page 10'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '605');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a page from 1 to 604'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '604');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(page(tester), 604);
    });

    testWidgets('a tap on a line opens the actions of that ayah', (
      tester,
    ) async {
      await open(tester, at: (112, 1));
      final line = find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.label ?? '').isNotEmpty,
      );
      expect(line, findsWidgets);
      await tester.tapAt(tester.getCenter(find.byType(MushafPageView)));
      await tester.pumpAndSettle();
      expect(find.text('Tafseer'), findsOneWidget);
    });
  });
}
