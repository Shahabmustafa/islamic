import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/data/names.dart';
import 'package:testing_project/features/tools/names_screen.dart';

import 'support/harness.dart';

void main() {
  testWidgets('the 99 names are a plain list, from the first to the last', (
    tester,
  ) async {
    await loadFonts();
    setScreen(tester, const Size(360, 780));
    await tester.pumpWidget(
      app(
        const NamesScreen(),
        settings: await makeSettings(),
        repo: loadRepo(),
      ),
    );
    expect(find.byType(MiniPlayer), findsNothing);
    expect(find.text(divineNames.first.transliteration), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(divineNames.last.transliteration),
      600,
      maxScrolls: 100,
    );
    expect(find.text('99'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
