import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/app_icon.dart';

void main() {
  final files = Directory('assets/icons').listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).toList();

  test('every icon file is a real SVG with a shape', () {
    expect(files.length, 70);
    for (final f in files) {
      final s = f.readAsStringSync();
      expect(s.startsWith('<svg'), true, reason: f.path);
      expect(RegExp(r'<(path|circle|rect|line|polyline|polygon|ellipse)\b').hasMatch(s), true, reason: f.path);
    }
  });

  testWidgets('every icon renders without errors', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Wrap(children: [for (final f in files) AppIcon(f.path, size: 24, color: Colors.green)]),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SvgPicture), findsNWidgets(files.length));
  });
}
