import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/features/tools/tasbih_bead_picker.dart';
import 'package:testing_project/features/tools/tasbih_bead_renderer.dart';
import 'package:testing_project/features/tools/tasbih_bead_strand.dart';
import 'package:testing_project/features/tools/tasbih_bead_styles.dart';
import 'package:testing_project/features/tools/tasbih_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);

  Future<SharedPreferences> open(
    WidgetTester tester, [
    Map<String, Object> saved = const {},
  ]) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final settings = await makeSettings(saved);
    await tester.pumpWidget(
      app(const TasbihScreen(), settings: settings, repo: repo),
    );
    await tester.pump();
    return SharedPreferences.getInstance();
  }

  Offset side(WidgetTester tester, {required bool left}) {
    final r = tester.getRect(find.byType(BeadStrand));
    return Offset(left ? r.left + 40 : r.right - 40, r.bottom - 60);
  }

  testWidgets('a tap on either side counts one and is saved', (tester) async {
    final prefs = await open(tester);
    await tester.tapAt(side(tester, left: true));
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 1);
    await tester.tapAt(side(tester, left: false));
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 2);
    expect(find.text('31'), findsOneWidget); // Left
  });

  testWidgets('quick taps are all counted', (tester) async {
    final prefs = await open(tester);
    for (var i = 0; i < 40; i++) {
      await tester.tapAt(side(tester, left: true));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 40);
    expect(find.text('7'), findsOneWidget); // 40 - 33
  });

  testWidgets('one swipe moves one bead', (tester) async {
    final prefs = await open(tester);
    await tester.dragFrom(side(tester, left: true), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 1);
  });

  testWidgets('a screen reader can count', (tester) async {
    final handle = tester.ensureSemantics();
    final prefs = await open(tester);
    tester.semantics.tap(find.semantics.byLabel('Count one bead'));
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 1);
    handle.dispose();
  });

  testWidgets('old counts are kept and reset clears them', (tester) async {
    final prefs = await open(tester, {'tasbih_subhanallah': 45});
    expect(find.text('45'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await tester.tap(find.byTooltip('Reset'));
    await tester.pumpAndSettle();
    expect(prefs.getInt('tasbih_subhanallah'), 0);
  });

  testWidgets('the chosen beads are saved and shown', (tester) async {
    final prefs = await open(tester);
    await tester.tap(find.byType(BeadStyleButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ruby glass'));
    await tester.pumpAndSettle();
    expect(prefs.getString('tasbih_beads'), 'glass_ruby');
    expect(
      tester.widget<BeadStrand>(find.byType(BeadStrand)).style.id,
      'glass_ruby',
    );
  });

  test('beads never overlap or jump while one is crossing', () {
    const layout = StrandLayout(bead: 50, gap: 130);
    double? before;
    for (var p = -3.0; p < 3; p += 0.01) {
      for (var id = -8; id < 8; id++) {
        final space = layout.offsetOf(id, p) - layout.offsetOf(id + 1, p);
        expect(space, greaterThan(50 - 1e-6), reason: 'bead $id at $p');
      }
      final now = layout.offsetOf(0, p);
      if (before != null) expect((now - before).abs(), lessThan(1.5));
      before = now;
    }
  });

  test('there are 50 designs and each one draws a different bead', () {
    expect(beadStyles.length, 50);
    expect(beadStyles.map((s) => s.id).toSet().length, 50);
    expect(beadStyles.map((s) => s.name).toSet().length, 50);
    final seen = <int>{};
    for (final s in beadStyles) {
      final px = renderBead(s.material, s.base, s.accent, 24);
      expect(px[3], 0, reason: 'the corner is transparent');
      expect(px[(12 * 24 + 12) * 4 + 3], 255, reason: 'the middle is solid');
      seen.add(Object.hashAll(px));
    }
    expect(seen.length, 50);
  });

  test('an unknown saved design falls back to green marble', () {
    expect(beadStyleById('gone').id, 'marble_green');
    expect(beadStyleById(null).id, 'marble_green');
  });
}
