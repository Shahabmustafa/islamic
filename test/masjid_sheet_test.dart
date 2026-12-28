import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/features/masjid/masjid_screen.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  final body = File('test/fixtures/overpass_karachi.json').readAsStringSync();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  final scrollView = find.byType(CustomScrollView);
  final map = find.byType(FlutterMap);

  Future<void> open(
    WidgetTester tester, {
    String? answer,
    Size size = const Size(360, 780),
    double textScale = 1,
    Map<String, Object> settings = const {},
  }) async {
    mockPlugins();
    setScreen(tester, size);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MasjidScreen(
            service: MasjidService(client: FakeOverpass(answer ?? body).client),
          ),
        ),
        settings: await makeSettings(settings),
        repo: repo,
        textScale: textScale,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  double top(WidgetTester tester) => tester.getTopLeft(scrollView).dy;
  double mapTop(WidgetTester tester) => tester.getTopLeft(map).dy;

  Future<void> cover(WidgetTester tester) async {
    await tester.drag(scrollView, const Offset(0, -300));
    await settle(tester);
    expect(top(tester), moreOrLessEquals(mapTop(tester), epsilon: 0.5));
  }

  for (final (name, size, scale, settings) in [
    ('360dp', const Size(360, 780), 1.0, <String, Object>{}),
    ('320dp, large font', const Size(320, 568), 1.5, <String, Object>{}),
    (
      'dark Urdu',
      const Size(360, 780),
      1.0,
      <String, Object>{'lang': 'ur', 'theme': 2},
    ),
  ]) {
    testWidgets('scrolling up covers the map, pulling down shows it, $name', (
      tester,
    ) async {
      await open(tester, size: size, textScale: scale, settings: settings);
      final rest = top(tester);
      expect(rest, greaterThan(mapTop(tester) + 60));

      await cover(tester);
      // Then the list itself scrolls.
      await tester.drag(scrollView, const Offset(0, -300));
      await settle(tester);
      expect(top(tester), moreOrLessEquals(mapTop(tester), epsilon: 0.5));

      // Back to the start of the list, then on to the map.
      await tester.drag(scrollView, const Offset(0, 300));
      await settle(tester);
      await tester.drag(scrollView, const Offset(0, 300));
      await settle(tester);
      expect(top(tester), moreOrLessEquals(rest, epsilon: 0.5));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('it never stops half way', (tester) async {
    await open(tester);
    final rest = top(tester);
    await tester.timedDrag(
      scrollView,
      const Offset(0, -60),
      const Duration(seconds: 1),
    );
    await settle(tester);
    expect(
      [mapTop(tester), rest].any((y) => (y - top(tester)).abs() < 0.5),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('dragging the map moves the map, not the list', (tester) async {
    await open(tester);
    final rest = top(tester);
    final camera = MapCamera.of(tester.element(find.byType(CircleLayer)));
    await tester.dragFrom(
      Offset(60, mapTop(tester) + 150),
      const Offset(0, -80),
    );
    await settle(tester);
    expect(top(tester), rest);
    final moved = MapCamera.of(tester.element(find.byType(CircleLayer)));
    expect(moved.center, isNot(camera.center));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('choosing a masjid brings the map back', (tester) async {
    await open(tester);
    final rest = top(tester);
    await cover(tester);
    await tester.drag(scrollView, const Offset(0, -900));
    await settle(tester);
    await tester.tapAt(Offset(60, mapTop(tester) + 200));
    await settle(tester);
    expect(top(tester), moreOrLessEquals(rest, epsilon: 0.5));
    final list = tester.widget<CustomScrollView>(scrollView).controller!;
    expect(list.offset, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every masjid that was counted is in the list', (tester) async {
    await open(tester);
    final all = MasjidService.parse(body, 24.8607, 67.0011).length;
    expect(all, greaterThan(100));
    final delegate = tester
        .widget<SliverList>(find.byType(SliverList))
        .delegate;
    expect(delegate.estimatedChildCount, all);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the map comes back when nothing was found', (tester) async {
    await open(tester, answer: jsonEncode({'elements': <Object>[]}));
    final rest = top(tester);
    await cover(tester);
    await tester.drag(scrollView, const Offset(0, 300));
    await settle(tester);
    expect(top(tester), moreOrLessEquals(rest, epsilon: 0.5));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('turning the phone while the map is covered', (tester) async {
    await open(tester);
    await cover(tester);
    setScreen(tester, const Size(640, 360));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(top(tester), moreOrLessEquals(mapTop(tester), epsilon: 0.5));
    await tester.pumpWidget(const SizedBox());
  });
}
