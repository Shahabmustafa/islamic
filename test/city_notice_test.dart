import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/features/home/home_screen.dart';

import 'support/harness.dart';

/// Skipping the first-launch questions leaves the times on Karachi. Home says
/// so until a city is chosen.
void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Widget home() => Scaffold(body: HomeScreen(onNavigate: (_) {}));

  testWidgets('Home asks for a city until one is chosen', (tester) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final s = await makeSettings();
    s.completeOnboarding();
    await tester.pumpWidget(app(home(), settings: s, repo: repo));
    await tester.pump();
    const notice = 'These prayer times are for Karachi';
    expect(find.text(notice), findsOneWidget);

    await tester.tap(find.text('Choose your city'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'pesh');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Peshawar, Pakistan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(s.location.name, 'Peshawar, Pakistan');
    expect(find.text(notice), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the notice fits small phones, large fonts and Urdu', (
    tester,
  ) async {
    mockPlugins();
    for (final lang in AppLang.values) {
      for (final theme in [1, 2]) {
        for (final scale in [1.0, 2.0]) {
          setScreen(tester, const Size(320, 568));
          final s = await makeSettings({'lang': lang.code, 'theme': theme});
          await tester.pumpWidget(
            app(home(), settings: s, repo: repo, textScale: scale),
          );
          await tester.pump();
          await tester.scrollUntilVisible(
            find.text(tr('These prayer times are for Karachi')),
            100,
          );
          expect(tester.takeException(), isNull, reason: '$lang $scale');
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });
}
