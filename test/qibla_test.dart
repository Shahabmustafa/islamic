import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/features/qibla/qibla_screen.dart';

import 'support/harness.dart';

/// Qibla from the test location is about 254 degrees.
void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Future<void> open(WidgetTester tester, {String lang = 'en'}) async {
    setScreen(tester, const Size(360, 780));
    final settings = await makeSettings({
      'lang': lang,
      'locName': 'Sardheri, Pakistan',
      'locLat': 34.13,
      'locLon': 71.77,
    });
    await tester.pumpWidget(
      app(
        const Scaffold(body: SafeArea(child: QiblaScreen())),
        settings: settings,
        repo: repo,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  void mockCompass(List<double>? event) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('hemanthraj/flutter_compass'),
          MockStreamHandler.inline(
            onListen: (_, sink) {
              if (event != null) sink.success(event);
            },
          ),
        );
  }

  testWidgets('says which way to turn', (tester) async {
    mockCompass([229, 0, 15]);
    await open(tester);
    expect(find.text('Turn right'), findsOneWidget);
    expect(find.text('25°'), findsOneWidget);
    expect(find.text('Compass accuracy is low'), findsNothing);
    await tester.pumpWidget(const SizedBox());

    mockCompass([300, 0, 45]);
    await open(tester);
    expect(find.text('Turn left'), findsOneWidget);
    expect(find.text('46°'), findsOneWidget);
    expect(find.text('Compass accuracy is low'), findsOneWidget);
  });

  testWidgets('takes the short way round when Android sends -180..180', (
    tester,
  ) async {
    mockCompass([-116, 0, 15]); // same as 244
    await open(tester);
    expect(find.text('Turn right'), findsOneWidget);
    expect(find.text('10°'), findsOneWidget);
  });

  testWidgets('says when the phone faces the Qibla', (tester) async {
    mockCompass([254, 0, 15]);
    await open(tester);
    expect(find.text('You are facing the Qibla'), findsOneWidget);
    expect(find.textContaining('Turn'), findsNothing);
  });

  testWidgets('stops waiting when the phone has no compass', (tester) async {
    mockCompass(null);
    await open(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('from true north'), findsOneWidget);
    expect(
      find.text('Compass sensor not available on this device.'),
      findsOneWidget,
    );
  });

  testWidgets('shows no English in Urdu', (tester) async {
    mockCompass([229, 0, 45]);
    await open(tester, lang: 'ur');
    for (final e in find.byType(RichText).evaluate()) {
      final s = (e.widget as RichText).text.toPlainText();
      if (s != 'Sardheri') expect(s, isNot(matches('[A-Za-z]')), reason: s);
    }
  });
}
