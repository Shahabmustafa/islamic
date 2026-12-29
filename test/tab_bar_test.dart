import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/ui/app_theme.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/features/masjid/masjid_screen.dart';
import 'package:noorvia/features/masjid/masjid_service.dart';
import 'package:noorvia/features/shell.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  const screen = Size(360, 780);

  Future<void> open(
    WidgetTester tester, {
    Size size = screen,
    bool playing = false,
    Map<String, Object> values = const {},
    double textScale = 1,
  }) async {
    mockPlugins();
    setScreen(tester, size);
    await tester.pumpWidget(
      app(
        const AppShell(),
        settings: await makeSettings(values),
        repo: repo,
        audio: FakeAudio(playing ? repo.surah(3) : null),
        textScale: textScale,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> drag(WidgetTester tester, double dy) async {
    await tester.dragFrom(const Offset(180, 400), Offset(0, dy));
    await settle(tester);
  }

  Rect bar(WidgetTester tester) => tester.getRect(find.byType(NavigationBar));
  bool shown(WidgetTester tester) => bar(tester).bottom <= screen.height;

  testWidgets('floats inside the page margins', (tester) async {
    await open(tester);
    final r = bar(tester);
    expect(r.left, Gap.page + Gap.xs);
    expect(r.right, screen.width - Gap.page - Gap.xs);
    expect(r.bottom, screen.height - Gap.md);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hides on the way down and returns on the way up', (
    tester,
  ) async {
    await open(tester);
    await drag(tester, -300);
    expect(bar(tester).top, greaterThanOrEqualTo(screen.height));
    await drag(tester, 100);
    expect(shown(tester), true);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the player takes the place of the hidden bar', (tester) async {
    await open(tester, playing: true);
    final player = find.byType(MiniPlayer);
    expect(find.byTooltip('Previous ayah'), findsOneWidget);
    expect(tester.getRect(player).bottom, lessThan(bar(tester).top));
    await drag(tester, -300);
    expect(tester.getRect(player).bottom, screen.height - Gap.md);
    // Its buttons still work where they are drawn now.
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('returns when a new list opens at its top', (tester) async {
    await open(tester);
    await tester.tap(find.text('Quran'));
    await settle(tester);
    await drag(tester, -300);
    expect(shown(tester), false);
    await tester.tap(find.text('Juz'));
    await settle(tester);
    expect(shown(tester), true);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stays for screen readers', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    await drag(tester, -300);
    expect(shown(tester), true);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the end of a page clears the bar', (tester) async {
    await open(tester);
    for (final tab in ['Home', 'Quran', 'Prayer', 'Qibla']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await settle(tester);
      final list = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .where((s) => s.position.axis == Axis.vertical)
          .last;
      expect(
        (list.context.findRenderObject()! as RenderBox).size.height,
        greaterThan(500),
      );
      expect(
        MediaQuery.paddingOf(list.context).bottom,
        greaterThanOrEqualTo(screen.height - bar(tester).top),
        reason: tab,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hides while the masjid list slides up over the map', (
    tester,
  ) async {
    mockPlugins();
    setScreen(tester, screen);
    final server = FakeOverpass(
      File('test/fixtures/overpass_karachi.json').readAsStringSync(),
    );
    await tester.pumpWidget(
      app(
        AppShell(
          masjid: MasjidScreen(service: MasjidService(client: server.client)),
        ),
        settings: await makeSettings(),
        repo: repo,
      ),
    );
    await tester.tap(find.text('Masjid'));
    await settle(tester);
    final header = find.textContaining('masajid within');
    await tester.dragFrom(tester.getCenter(header), const Offset(0, -250));
    await settle(tester);
    expect(shown(tester), false);
    await tester.dragFrom(tester.getCenter(header), const Offset(0, 300));
    await settle(tester);
    expect(shown(tester), true);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no tab label is cut or wrapped in any language at 320dp', (
    tester,
  ) async {
    for (final lang in AppLang.values) {
      await open(
        tester,
        size: const Size(320, 640),
        values: {'lang': lang.code},
        textScale: 1.3,
      );
      for (final tab in ['Home', 'Quran', 'Prayer', 'Qibla', 'Masjid']) {
        final label = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tr(tab)),
        );
        expect(
          tester.getSize(label.first).width,
          lessThanOrEqualTo((320 - 2 * Gap.page) / 5),
          reason: '$lang $tab',
        );
        expect(
          tester.getSize(label.first).height,
          lessThan(28),
          reason: '$lang $tab',
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
