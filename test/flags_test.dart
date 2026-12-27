import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/data/countries.dart';
import 'package:testing_project/features/onboarding/onboarding_screen.dart';

import 'support/harness.dart';

void main() {
  test('every country has its own flag file, and no file is unused', () {
    final files = Directory('assets/flags')
        .listSync()
        .map((f) => f.path)
        .where((p) => p.endsWith('.svg'))
        .toSet();
    expect({for (final c in countries) c.flagAsset}, files);
    expect(files.length, countries.length);
  });

  test('flags use only SVG features that flutter_svg draws', () {
    for (final c in countries) {
      final svg = File(c.flagAsset).readAsStringSync();
      expect(svg, contains('viewBox="0 0 640 480"'), reason: c.name);
      // flutter_svg skips these silently, which would leave a wrong flag.
      expect(
        RegExp(r'<(marker|style|filter|foreignObject|image|text)\b')
            .hasMatch(svg),
        isFalse,
        reason: c.name,
      );
    }
  });

  testWidgets('the country step shows SVG flags in English and Urdu', (
    tester,
  ) async {
    final repo = loadRepo();
    for (final lang in [AppLang.en, AppLang.ur]) {
      setScreen(tester, const Size(320, 3000));
      final settings = await makeSettings({'lang': lang.code});
      await tester.pumpWidget(
        app(
          OnboardingScreen(key: ValueKey(lang)),
          settings: settings,
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CountryFlag), findsNWidgets(countries.length));
      expect(
        find.descendant(
          of: find.byType(CountryFlag),
          matching: find.byType(SvgPicture),
        ),
        findsNWidgets(countries.length),
      );
      expect(
        tester.getSize(find.byType(CountryFlag).first),
        const Size(CountryFlag.width, CountryFlag.height),
      );
    }
  });
}
