import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/l10n/words.dart';
import 'package:testing_project/features/tools/zakat_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  // The fields from top to bottom.
  const silverPrice = 0, goldPrice = 1, cash = 2, gold = 3, silver = 4;
  const stock = 5, owed = 6, debts = 7;

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(360, 780),
  }) async {
    setScreen(tester, size);
    await tester.pumpWidget(
      app(const ZakatScreen(), settings: await makeSettings(), repo: repo),
    );
  }

  Future<void> fill(WidgetTester tester, Map<int, String> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      await tester.enterText(find.byType(TextField).at(key), value);
    }
    await tester.pump();
  }

  testWidgets('counts everything, takes debts away and gives 2.5%', (
    tester,
  ) async {
    await open(tester);
    expect(
      find.text('Enter the silver price to see the nisab.'),
      findsOneWidget,
    );
    await fill(tester, {
      silverPrice: '350',
      goldPrice: '40000',
      cash: '1000000',
      gold: '10',
      silver: '100',
      stock: '200000',
      owed: '50000',
      debts: '85000',
    });
    expect(find.text('1,685,000.00'), findsOneWidget); // all wealth
    expect(find.text('-85,000.00'), findsOneWidget);
    expect(find.text('1,600,000.00'), findsOneWidget);
    expect(find.text('Zakat due (2.5%)'), findsOneWidget);
    expect(find.text('40,000.00'), findsOneWidget);
    // What the metals are worth.
    expect(find.text('\u200E= 400,000.00'), findsOneWidget);
    expect(find.text('\u200E= 35,000.00'), findsOneWidget);
  });

  testWidgets('the chosen nisab decides', (tester) async {
    await open(tester);
    await fill(tester, {
      silverPrice: '350',
      goldPrice: '40000',
      cash: '300000',
    });
    expect(find.text('Zakat due (2.5%)'), findsOneWidget);
    await tester.ensureVisible(find.text('Gold nisab'));
    await tester.tap(find.text('Gold nisab'));
    await tester.pump();
    expect(find.text('Below nisab. Zakat is not obligatory.'), findsOneWidget);
    expect(find.text('3,499,200.00'), findsNWidgets(2));
  });

  testWidgets('gold without a price says that it is not counted', (
    tester,
  ) async {
    await open(tester);
    const missing = 'Add the gold price above to count this.';
    expect(find.text(missing), findsNothing);
    await fill(tester, {gold: '10'});
    expect(find.text(missing), findsOneWidget);
    await fill(tester, {goldPrice: '40000'});
    expect(find.text(missing), findsNothing);
  });

  testWidgets('groups digits while typing and keeps the cursor in place', (
    tester,
  ) async {
    await open(tester);
    final field = find.byType(TextField).at(cash);
    await tester.ensureVisible(field);
    await tester.showKeyboard(field);
    TextEditingValue value() =>
        tester.widget<TextField>(field).controller!.value;
    void type(String text, int cursor) =>
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor),
          ),
        );

    type('1250000', 7);
    expect(value().text, '1,250,000');
    expect(value().selection.baseOffset, 9);
    type('1,9250,000', 3); // a 9 typed behind the first digit
    expect(value().text, '19,250,000');
    expect(value().selection.baseOffset, 2);
    type('19,250,000.5', 12);
    expect(value().text, '19,250,000.5');
    type('', 0);
    expect(value().text, '');
    type('123456789012345', 15);
    type('123,456,789,012,3456', 20); // one digit too many
    expect(value().text, '123,456,789,012,345');
  });

  testWidgets('the result stays above the keyboard', (tester) async {
    await open(tester, size: const Size(320, 568));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.showKeyboard(find.byType(TextField).at(debts));
    await tester.pumpAndSettle();
    final bar = tester.getRect(
      find.text('Enter the silver price to see the nisab.'),
    );
    final field = tester.getRect(find.byType(TextField).at(debts));
    expect(bar.bottom, lessThanOrEqualTo(568 - 260));
    expect(field.bottom, lessThanOrEqualTo(bar.top));
  });

  test('labels keep their note in brackets in every language', () {
    for (final MapEntry(key: lang, value: words) in wordsByLanguage.entries) {
      for (final k in const [
        'Silver nisab (612.36 g)',
        'Gold nisab (87.48 g)',
        'Business stock (market value)',
        'Money others owe you (sure to be returned)',
        'Debts you owe (due now)',
      ]) {
        expect(words[k], matches(r'^.+ \([^()]+\)$'), reason: '$lang: $k');
      }
    }
  });
}
