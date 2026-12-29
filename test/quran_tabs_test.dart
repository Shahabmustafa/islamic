import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/app_icon.dart';
import 'package:noorvia/core/app_icons.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/quran_repo.dart';
import 'package:noorvia/core/recitation_downloads.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/data/reciters.dart';
import 'package:noorvia/features/quran/audio_bar.dart';
import 'package:noorvia/features/quran/quran_screen.dart';

import 'support/harness.dart';

/// A list of downloads without files.
class _Downloads extends FakeDownloads {
  _Downloads(this.items, {this.opening = false, this.unavailable = false});
  final Map<(Reciter, int), DownloadStatus> items;
  final calls = <String>[];
  @override
  final bool opening;
  @override
  final bool unavailable;

  @override
  List<(Reciter, int)> get all => items.keys.toList();
  @override
  DownloadStatus status(Reciter r, Surah s) => items[(r, s.number)]!;
  @override
  int completed(Reciter r, Surah s) =>
      status(r, s) == DownloadStatus.done ? total(s) : 3;
  @override
  Future<void> download(Reciter r, Surah s) async =>
      calls.add('download ${s.number}');
  @override
  void cancel(Reciter r, Surah s) => calls.add('cancel ${s.number}');
  @override
  Future<void> remove(Reciter r, Surah s) async {
    calls.add('remove ${s.number}');
    items.remove((r, s.number));
    notifyListeners();
  }

  @override
  Future<void> reopen() async => calls.add('reopen');
}

class _Audio extends FakeAudio {
  _Audio([super.s]);
  final calls = <String>[];
  @override
  Future<void> play(Surah s, int startIndex, Reciter r) async =>
      calls.add('play ${s.number} $startIndex ${r.id}');
  @override
  Future<void> toggle() async => calls.add('toggle');
}

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Finder icon(String asset) =>
      find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

  _Downloads some() => _Downloads({
    (reciters[4], 36): DownloadStatus.done,
    (reciters[1], 55): DownloadStatus.done,
    (reciters[0], 56): DownloadStatus.downloading,
    (reciters[5], 67): DownloadStatus.failed,
    (reciters[2], 73): DownloadStatus.none,
  });

  Future<void> open(
    WidgetTester tester,
    int tab, {
    Map<String, Object> saved = const {},
    _Downloads? downloads,
    _Audio? audio,
    double scale = 1,
  }) async {
    mockPlugins();
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: SafeArea(child: QuranScreen()),
          bottomNavigationBar: AudioBar(addBottomInset: true),
        ),
        settings: await makeSettings(saved),
        repo: repo,
        downloads: downloads,
        audio: audio,
        textScale: scale,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    tester.widget<TextTabs>(find.byType(TextTabs)).onChanged(tab);
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('often read surahs show without any bookmark', (tester) async {
    setScreen(tester, const Size(400, 1000));
    await open(tester, 3);
    expect(
      [
        for (final r in tester.widgetList<SurahRow>(find.byType(SurahRow)))
          r.name,
      ],
      [for (final n in oftenReadSurahs) repo.surah(n).englishName],
    );
    expect(find.text('Your bookmarks'), findsNothing);
    expect(find.textContaining('Tap any ayah'), findsOneWidget);
  });

  testWidgets('own bookmarks come first and can be removed', (tester) async {
    setScreen(tester, const Size(400, 1000));
    await open(
      tester,
      3,
      saved: {
        'bookmarks': ['2:255'],
      },
    );
    expect(
      tester.getTopLeft(find.text('Your bookmarks')).dy,
      lessThan(tester.getTopLeft(find.text('Often read')).dy),
    );
    await tester.tap(icon(AppIcons.deleteOutline));
    await tester.pump();
    expect(find.text('Your bookmarks'), findsNothing);
    expect(find.byType(SurahRow), findsNWidgets(oftenReadSurahs.length));
  });

  testWidgets('downloads play, pause, stop, continue and go', (tester) async {
    setScreen(tester, const Size(400, 1000));
    final d = some();
    final a = _Audio(repo.surah(36)); // by reciters[4]
    await open(tester, 2, downloads: d, audio: a);
    String name(int n) => repo.surah(n).englishName;

    await tester.tap(find.text(name(55)));
    await tester.tap(find.text(name(36)));
    expect(a.calls, ['play 55 0 ${reciters[1].id}', 'toggle']);

    Finder button(int n) => find.descendant(
      of: find.widgetWithText(AppRow, name(n)),
      matching: find.byType(IconButton),
    );
    await tester.tap(button(56));
    await tester.tap(button(67));
    await tester.tap(button(73));
    await tester.pump();
    expect(d.calls, ['cancel 56', 'download 67', 'download 73']);

    await tester.tap(button(55));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Keep'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(d.calls, hasLength(3));
    await tester.tap(button(55));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Remove'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(d.calls.last, 'remove 55');
    expect(find.text(name(55)), findsNothing);
  });

  testWidgets('downloads loading, empty and error', (tester) async {
    await open(tester, 2, downloads: _Downloads({}, opening: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    final broken = _Downloads({}, unavailable: true);
    await open(tester, 2, downloads: broken);
    await tester.tap(find.text('Try again'));
    expect(broken.calls, ['reopen']);
    await tester.pumpWidget(const SizedBox());

    await open(tester, 2, downloads: _Downloads({}));
    await tester.tap(find.text('Open Quran'));
    await tester.pump();
    expect(find.byType(SearchField), findsOneWidget);
  });

  testWidgets('both tabs fit in every language', (tester) async {
    for (final lang in AppLang.values) {
      for (final (size, scale) in const [
        (Size(320, 568), 2.0),
        (Size(360, 780), 1.0),
      ]) {
        for (final (tab, downloads) in [
          (2, some()),
          (2, _Downloads({})),
          (2, _Downloads({}, unavailable: true)),
          (3, some()),
        ]) {
          setScreen(tester, size);
          await open(
            tester,
            tab,
            downloads: downloads,
            audio: _Audio(repo.surah(36)),
            scale: scale,
            saved: {
              'lang': lang.code,
              'theme': lang == AppLang.en ? 1 : 2,
              'bookmarks': ['2:255'],
            },
          );
          expect(tester.takeException(), isNull, reason: '$lang $size $tab');
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });
}
