import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/app_icon.dart';
import 'package:noorvia/core/app_icons.dart';
import 'package:noorvia/core/ayah_times.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/ui/app_theme.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/data/reciters.dart';
import 'package:noorvia/features/onboarding/onboarding_screen.dart';
import 'package:noorvia/features/quran/audio_bar.dart';
import 'package:noorvia/features/quran/now_playing_screen.dart';
import 'package:noorvia/features/tools/zakat_screen.dart';

import 'support/harness.dart';

/// Five recordings of 20 seconds: the Bismillah and four ayahs.
class _SurahAudio extends FakeAudio {
  _SurahAudio(super.s) {
    timeline = SurahTimeline(List.filled(5, const Duration(seconds: 20)));
  }
  final asked = <Duration>[];

  @override
  int? ayahAtTime(Duration time) => timeline!.at(time).$1 - 1;

  @override
  Future<void> seekSurah(Duration time) async => asked.add(time);
}

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Finder icon(String asset) =>
      find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

  testWidgets('player controls are on screen on a small phone, large font', (
    tester,
  ) async {
    mockPlugins();
    for (final (size, scale) in [
      (const Size(320, 568), 2.0),
      (const Size(320, 640), 1.5),
      (const Size(360, 780), 1.0),
    ]) {
      setScreen(tester, size);
      await tester.pumpWidget(
        app(
          const NowPlayingScreen(),
          settings: await makeSettings(),
          repo: repo,
          audio: FakeAudio(repo.surah(3)),
          textScale: scale,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      for (final a in [
        AppIcons.skipPreviousRounded,
        AppIcons.pause,
        AppIcons.skipNextRounded,
        AppIcons.download,
      ]) {
        final r = tester.getRect(icon(a));
        expect(r.bottom <= size.height && r.top > 0, true, reason: '$a $size');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('dragging the seek bar moves in the surah on release', (
    tester,
  ) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final audio = _SurahAudio(repo.surah(112));
    await tester.pumpWidget(
      app(
        const NowPlayingScreen(),
        settings: await makeSettings(),
        repo: repo,
        audio: audio,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1:40'), findsOneWidget); // the whole surah

    final bar = tester.getRect(find.byType(Slider));
    final finger = await tester.startGesture(bar.centerLeft);
    await finger.moveTo(bar.center);
    await tester.pump();
    expect(find.text('0:50'), findsOneWidget);
    expect(find.text('2 / 4'), findsOneWidget); // the ayah it would land on
    expect(audio.asked, isEmpty);
    await finger.up();
    await tester.pump();
    expect(audio.asked.single.inSeconds, closeTo(50, 1));
  });

  testWidgets('player fits on a phone on its side', (tester) async {
    mockPlugins();
    for (final scale in [1.0, 1.5]) {
      setScreen(tester, const Size(640, 360));
      await tester.pumpWidget(
        app(
          const NowPlayingScreen(),
          settings: await makeSettings(),
          repo: repo,
          audio: FakeAudio(repo.surah(3)),
          textScale: scale,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('mini player gives "previous" up only where the title needs it', (
    tester,
  ) async {
    Future<void> show(Size size, double scale) async {
      setScreen(tester, size);
      await tester.pumpWidget(
        app(
          const Scaffold(bottomNavigationBar: AudioBar()),
          settings: await makeSettings(),
          repo: repo,
          audio: FakeAudio(repo.surah(3)),
          textScale: scale,
        ),
      );
      await tester.pump();
    }

    await show(const Size(360, 780), 1);
    expect(icon(AppIcons.skipPreviousRounded), findsOneWidget);
    await show(const Size(320, 640), 1.5);
    expect(icon(AppIcons.skipPreviousRounded), findsNothing);
    expect(icon(AppIcons.skipNextRounded), findsOneWidget);
    expect(icon(AppIcons.pauseCircleFilled), findsOneWidget);
  });

  testWidgets('choices in one row share one text size', (tester) async {
    setScreen(tester, const Size(320, 568));
    const labels = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    await tester.pumpWidget(
      app(
        Scaffold(
          body: ChoiceRow(labels: labels, selected: const {0}, onTap: (_) {}),
        ),
        settings: await makeSettings(),
        repo: repo,
        textScale: 1.3,
      ),
    );
    final heights = {
      for (final l in labels) tester.getRect(find.text(l)).height.round(),
    };
    expect(heights, hasLength(1));
  });

  testWidgets('each language is listed under its own name', (tester) async {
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
      await tester.tap(find.byType(CountryFlag).first);
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('English'), findsOneWidget, reason: lang.code);
      expect(find.text('اردو'), findsOneWidget, reason: lang.code);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('zakat amounts line up at the end of the summary', (
    tester,
  ) async {
    setScreen(tester, const Size(360, 2000));
    await tester.pumpWidget(
      app(const ZakatScreen(), settings: await makeSettings(), repo: repo),
    );
    await tester.enterText(find.byType(TextField).at(0), '350');
    await tester.enterText(find.byType(TextField).at(2), '1250000');
    await tester.pump();
    final ends = {
      for (final t in ['0.00', '214,326.00', '1,250,000.00'])
        tester.getRect(find.text(t).last).right.round(),
    };
    expect(ends, {360 - 20 - 16}); // page margin and group padding
  });

  test('two recordings of one reciter keep different Urdu names', () {
    final names = [for (final r in reciters) r.label(AppLang.ur)];
    expect(names.toSet(), hasLength(reciters.length));
  });

  test('status bar icons are dark on cream and light on the dark page', () {
    expect(
      AppTheme.systemBars(Brightness.light).statusBarIconBrightness,
      Brightness.dark,
    );
    expect(
      AppTheme.systemBars(Brightness.dark).statusBarIconBrightness,
      Brightness.light,
    );
    expect(AppTheme.systemBars(Brightness.dark), isA<SystemUiOverlayStyle>());
  });
}
