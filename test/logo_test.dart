import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/notification_service.dart';

void main() {
  const res = 'android/app/src/main/res';

  // The icon is only named from Dart: a wrong name crashes when a notification
  // shows, and a missing keep rule only breaks release builds.
  test('the notification icon exists and is kept in release builds', () {
    final icon = File('$res/drawable/$notificationIcon.xml');
    expect(icon.existsSync(), true);
    final fills = RegExp(r'fillColor="([^"]+)"')
        .allMatches(icon.readAsStringSync())
        .map((m) => m[1])
        .toSet();
    expect(fills, {'#FFFFFFFF'});
    expect(
      File('$res/raw/keep_logo.xml').readAsStringSync(),
      contains('@drawable/$notificationIcon'),
    );
  });

  test('the adaptive launcher icon points at files that exist', () {
    final xml = File('$res/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();
    final names = RegExp(r'@drawable/(\w+)')
        .allMatches(xml)
        .map((m) => m[1])
        .toList();
    expect(names, hasLength(2));
    for (final n in names) {
      expect(File('$res/drawable/$n.xml').existsSync(), true, reason: n);
    }
  });
}
