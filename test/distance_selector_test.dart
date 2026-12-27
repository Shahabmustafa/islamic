import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/ui/app_theme.dart';
import 'package:testing_project/features/masjid/distance_selector.dart';
import 'package:testing_project/features/masjid/masjid_screen.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  final body = File(
    'test/fixtures/overpass_karachi.json',
  ).readAsStringSync();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Finder option(int km) => find.byKey(ValueKey('distance-$km'));

  testWidgets('20 and 30 km search that far and fit the circle on the map', (
    tester,
  ) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final server = FakeOverpass(body);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MasjidScreen(service: MasjidService(client: server.client)),
        ),
        settings: await makeSettings(),
        repo: repo,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    for (final km in [20, 30]) {
      await tester.tap(option(km));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(server.requests.last, contains('around:${km}000'));
      expect(find.textContaining('masajid within $km km'), findsOneWidget);

      final circle = tester
          .widget<CircleLayer>(find.byType(CircleLayer))
          .circles
          .single;
      expect(circle.radius, km * 1000);
      final camera = MapCamera.of(tester.element(find.byType(CircleLayer)));
      final metresPerPixel =
          156543.03 *
          0.9 / // cos(latitude) is about 0.9 in Pakistan
          (1 << camera.zoom.floor());
      final height = tester.getSize(find.byType(FlutterMap)).height;
      final diameter = 2 * km * 1000 / metresPerPixel;
      expect(diameter, lessThan(height));
      expect(diameter, greaterThan(height * 0.35));
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final lang in AppLang.values) {
    testWidgets('every choice is a labelled 48dp target at 320dp, $lang', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      setScreen(tester, const Size(320, 568));
      var selected = 2;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => DistanceSelector(
                kilometres: const [1, 2, 5, 10, 20, 30],
                selected: selected,
                onChanged: (km) => setState(() => selected = km),
              ),
            ),
          ),
          settings: await makeSettings({'lang': lang.code}),
          repo: repo,
          textScale: 2,
        ),
      );
      for (final km in [1, 2, 5, 10, 20, 30]) {
        final size = tester.getSize(option(km));
        expect(size.width, greaterThanOrEqualTo(kTouchTarget));
        expect(size.height, greaterThanOrEqualTo(kTouchTarget));
        // Tapping the drawn number picks that number.
        await tester.tapAt(tester.getCenter(find.text('$km')));
        await tester.pumpAndSettle();
        expect(selected, km);
        expect(
          tester.getSemantics(option(km)),
          containsSemantics(
            label: lang == AppLang.ur ? '$km کلومیٹر' : '$km km',
            isButton: true,
            isSelected: true,
            isInMutuallyExclusiveGroup: true,
            hasTapAction: true,
          ),
        );
      }
      // The scale starts on the reading side.
      final first = tester.getCenter(option(1)).dx;
      final last = tester.getCenter(option(30)).dx;
      expect(first < last, lang != AppLang.ur);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
