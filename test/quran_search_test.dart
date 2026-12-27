import 'package:flutter/material.dart' show Scaffold, Size, TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/quran_search.dart';
import 'package:testing_project/features/quran/quran_screen.dart';

import 'support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repo = loadRepo();
  late QuranSearch search;
  setUpAll(() async => search = await QuranSearch.load(repo));

  List<String> refs(String q) => [
    for (final m in search.find(q)) '${m.surah.number}:${m.ayah.number}',
  ];

  test('an ayah copied from the app is found, marks or no marks', () {
    final marks = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED]');
    for (final (s, a) in [(1, 2), (2, 255), (36, 1), (55, 13), (95, 1)]) {
      final ayah = repo.surah(s).ayahs[a - 1];
      expect(refs(ayah.arabic), contains('$s:$a'));
      final bare = ayah.arabic
          .replaceAll(marks, '')
          .replaceAll(RegExp(' +'), ' ');
      expect(refs(bare), contains('$s:$a'), reason: '$s:$a without marks');
    }
  });

  test('plain spelling from a normal keyboard finds the Uthmani text', () {
    // Everyday spelling: alif is written, the letters carry no marks.
    expect(refs('الرحمن الرحيم'), contains('1:3'));
    expect(refs('الصلاة').length, greaterThan(40));
    expect(refs('الكتاب').length, greaterThan(100));
    // The same word typed with Urdu letters.
    expect(refs('الکتاب'), refs('الكتاب'));
  });

  test('Urdu and English translations are searched too', () {
    final urdu = repo.surah(2).ayahs[152].urdu;
    expect(refs(urdu), contains('2:153'));
    final english = search.find('patience');
    expect(english, isNotEmpty);
    expect(english.every((m) => m.text == MatchedText.english), true);
    expect(refs('PATIENCE'), refs('patience'));
  });

  test('the whole phrase comes before scattered words', () {
    final found = search.find('lord of the worlds');
    final text = QuranSearch.normalize(found.first.ayah.english);
    expect(text, contains('lord of the worlds'));
  });

  test('marked words are the words that were searched', () {
    for (final m in search.find('patience').take(20)) {
      final words = m.ayah.english.split(' ');
      expect(m.words, isNotEmpty);
      for (final i in m.words) {
        expect(words[i].toLowerCase(), contains('patience'));
      }
    }
  });

  test('ayah numbers', () {
    String? ref(String q) {
      final r = QuranSearch.reference(repo, q);
      return r == null ? null : '${r.$1.number}:${r.$2.number}';
    }

    expect(ref('2:255'), '2:255');
    expect(ref(' 2 255 '), '2:255');
    expect(ref('۲:۲۵۵'), '2:255');
    expect(ref('2:287'), isNull);
    expect(ref('115:1'), isNull);
    expect(ref('36'), isNull);
  });

  test('one letter or only marks is not a search', () {
    expect(search.find('ا'), isEmpty);
    expect(search.find('  '), isEmpty);
    expect(search.find('zzqqxx'), isEmpty);
  });

  testWidgets('typing words on the Quran screen lists ayahs', (tester) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final settings = await makeSettings({});
    await tester.pumpWidget(
      app(const Scaffold(body: QuranScreen()), settings: settings, repo: repo),
    );
    await tester.pump();
    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextField), text);
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await type('patience');
    expect(find.textContaining('2:', findRichText: true), findsWidgets);
    await type('zzqqxx');
    expect(find.text('Nothing found for "zzqqxx"'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
