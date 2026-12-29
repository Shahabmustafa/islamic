import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/hadith_repo.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/settings.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/data/hadith_books.dart';
import 'package:noorvia/features/hadith/hadith_book_screen.dart';
import 'package:noorvia/features/hadith/hadith_books_screen.dart';
import 'package:noorvia/features/hadith/hadith_screen.dart';
import 'package:noorvia/features/quran/edition_text.dart';

import 'support/harness.dart';

Uint8List _file(String code) =>
    File('assets/hadith/$code.bin').readAsBytesSync();

List<Hadith> _parse(String code) =>
    parseHadiths((arabic: _file('ar'), shown: [(code, _file(code))]));

/// What the app shows in this language.
Future<List<Hadith>> _shown(String code) => HadithRepo(
  read: (asset) async => ByteData.sublistView(File(asset).readAsBytesSync()),
).load(code);

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  group('data', () {
    for (final lang in AppLang.values) {
      test('${lang.english} has text, grade, source and book everywhere', () {
        final all = _parse(lang.code);
        expect(all, isNotEmpty);
        expect({for (final h in all) h.id}, hasLength(all.length));
        final arabic = RegExp('[\u0600-\u06FF]');
        final broken = [
          for (final h in all)
            if (h.title.isEmpty ||
                h.text.isEmpty ||
                h.grade.isEmpty ||
                h.attribution.isEmpty ||
                h.books.isEmpty ||
                !h.arabic.contains(arabic) ||
                '${h.arabic}${h.text}'.contains('\uFFFD'))
              h.id,
        ];
        expect(broken, isEmpty);
      });
    }

    test('the books are those that the Arabic source line names', () {
      final all = {for (final h in _parse('ar')) h.id: h};
      final names = {
        HadithBook.bukhari: 'البخاري',
        HadithBook.muslim: 'مسلم',
        HadithBook.abuDawud: 'داود',
        HadithBook.tirmidhi: 'رمذي',
        HadithBook.nasai: 'النسائي',
        HadithBook.ibnMajah: 'ابن ماجه',
        HadithBook.malik: 'مالك',
        HadithBook.ahmad: 'أحمد',
        HadithBook.darimi: 'الدارمي',
      };
      for (final h in all.values) {
        for (final b in h.books.keys) {
          final name = names[b];
          if (name == null) continue;
          final both = b == HadithBook.bukhari || b == HadithBook.muslim;
          expect(
            h.attribution.contains(name) ||
                both && h.attribution.contains('متفق علي'),
            true,
            reason: '${h.id} $b: ${h.attribution}',
          );
        }
        // Sunan al-Kubra is another book than Sunan an-Nasai.
        if (h.attribution == 'رواه النسائي في الكبرى') {
          expect(h.books.keys, [HadithBook.others]);
        }
      }
      expect(all[2752]!.books, {HadithBook.muslim: null});
    });

    test('numbers in the books are those that the source gives', () {
      final all = {for (final h in _parse('ur')) h.id: h};
      expect(all[2758]!.books, {
        HadithBook.bukhari: '1521',
        HadithBook.muslim: '1350',
      });
      expect(all[1751]!.books, {
        HadithBook.bukhari: '1258-1259',
        HadithBook.muslim: '939',
      });
      final number = RegExp(r'^\d+(-\d+)?(, \d+(-\d+)?)*$');
      for (final h in all.values) {
        for (final n in h.books.values.nonNulls) {
          expect(n, matches(number), reason: '${h.id}');
        }
        expect(h.books[HadithBook.others], isNull);
      }
      expect(all[1751]!.lessons.split('\n').length, greaterThan(3));
      expect(all[1751]!.version, matches(RegExp(r'^\d+\.\d+\.\d+$')));
    });
  });

  test('search ignores vowel signs, capitals and keyboard letters', () {
    final urdu = _parse('ur'), french = _parse('fr'), hindi = _parse('hi');
    bool finds(List<Hadith> all, String q, int id) =>
        searchHadiths(all, q).any((h) => h.id == id);
    expect(finds(urdu, 'رباط يوم وليلة', 2752), true);
    expect(finds(urdu, 'پہرے داری', 2752), true);
    expect(searchHadiths(urdu, '2752').first.id, 2752);
    // Number 1521 in Sahih al-Bukhari.
    expect(finds(urdu, '1521', 2758), true);
    expect(searchHadiths(urdu, 'xyzxyz'), isEmpty);
    expect(searchHadiths(urdu, ' '), hasLength(urdu.length));
    expect(searchHadiths(french, 'PRIÈRE'), isNotEmpty);
    expect(searchHadiths(hindi, 'नमाज़'), isNotEmpty);
  });

  test('what is not translated yet comes last, in English', () async {
    final english = {for (final h in _parse('en')) h.id: h};
    for (final code in ['ur', 'de', 'ms']) {
      final own = _parse(code), all = await _shown(code);
      expect(all.length, english.length, reason: code);
      expect({for (final h in all) h.id}, english.keys.toSet());
      expect([for (final h in all.take(own.length)) h.text], [
        for (final h in own) h.text,
      ]);
      for (final h in all.skip(own.length)) {
        expect(h.language, 'en');
        expect(h.text, english[h.id]!.text);
        expect(h.version, english[h.id]!.version);
      }
    }
    final arabic = await _shown('ar');
    expect(arabic, hasLength(_parse('ar').length));
    expect({for (final h in arabic) h.language}, {'ar'});
  });

  /// Lets files and isolates, which the fake clock does not run, finish.
  Future<void> loaded(WidgetTester tester) async {
    final spinner = find.byType(CircularProgressIndicator);
    for (var i = 0; i < 250 && spinner.evaluate().isNotEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(spinner, findsNothing);
  }

  Future<AppSettings> open(
    WidgetTester tester,
    Widget home, {
    HadithRepo? hadiths,
    Map<String, Object> settings = const {},
  }) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final s = await makeSettings(settings);
    await tester.pumpWidget(
      app(home, settings: s, repo: repo, hadiths: hadiths),
    );
    await tester.pump();
    await loaded(tester);
    return s;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('from the books to a hadith, the next one and a copy', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester, const HadithBooksScreen());
    await tester.tap(find.text('Sahih Muslim'));
    await settle(tester);
    await loaded(tester);
    expect(find.byType(HadithBookScreen), findsOneWidget);

    final list = [
      for (final h in _parse('en'))
        if (h.books.containsKey(HadithBook.muslim)) h,
    ];
    await tester.tap(find.text(list.first.title));
    await settle(tester);
    expect(find.byType(HadithScreen), findsOneWidget);
    expect(find.textContaining('1 / ${list.length}'), findsOneWidget);
    await tester.tap(find.byTooltip('Next hadith'));
    await tester.pump();
    expect(find.textContaining('2 / ${list.length}'), findsOneWidget);

    await tester.tap(find.byTooltip('Copy'));
    await tester.pump();
    final h = list[1];
    expect(copied, contains(h.arabic));
    expect(copied, contains(h.text));
    expect(copied, contains(h.attribution));
    expect(copied, endsWith('https://hadeethenc.com/en/browse/hadith/${h.id}'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a search without results can be cleared', (tester) async {
    await open(tester, const HadithBooksScreen());
    await tester.enterText(find.byType(TextField), 'xyzxyz');
    await tester.pump();
    expect(find.text('No hadith found'), findsOneWidget);
    await tester.tap(find.text('Clear search'));
    await tester.pump();
    expect(find.text('Sahih al-Bukhari'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed load can be tried again', (tester) async {
    var broken = true;
    final hadiths = HadithRepo(
      read: (asset) async => broken
          ? throw const FileSystemException('damaged')
          : ByteData.sublistView(File(asset).readAsBytesSync()),
    );
    await open(tester, const HadithBooksScreen(), hadiths: hadiths);
    expect(find.text('Could not load the hadiths'), findsOneWidget);
    broken = false;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await loaded(tester);
    expect(find.byType(RowGroup), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the hadiths follow the app, without a choice of their own', (
    tester,
  ) async {
    final s = await open(
      tester,
      const HadithBooksScreen(),
      settings: {'lang': 'de', 'hadithLang': 'ur'},
    );
    expect(find.text(tr('Hadith')), findsOneWidget);
    expect(find.text('اردو'), findsNothing);
    s.setLang(AppLang.fr);
    await tester.pump();
    await loaded(tester);
    await tester.enterText(find.byType(TextField), 'prière');
    await tester.pump();
    expect(
      tester.widgetList<EditionText>(find.byType(EditionText)).first.code,
      'fr',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
