import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/notification_service.dart';

void main() {
  const sound = NotificationService.prayerSound;
  final android = NotificationService.prayerDetails.android!;
  final ios = NotificationService.prayerDetails.iOS!;

  test('prayer alerts play the Allahu Akbar recording', () {
    expect(android.playSound, true);
    expect(
      (android.sound! as RawResourceAndroidNotificationSound).sound,
      sound,
    );
    expect(ios.presentSound, true);
    expect(ios.sound, '$sound.caf');
    // The old channel keeps the default sound on phones that already have it.
    expect(android.channelId, isNot('prayer_times'));
  });

  test('the recording ships with both apps', () {
    // A missing sound file makes the alert silent instead of failing loudly.
    const res = 'android/app/src/main/res/raw';
    final ogg = File('$res/$sound.ogg').readAsBytesSync();
    expect(String.fromCharCodes(ogg.take(4)), 'OggS');
    expect(
      File('$res/keep.xml').readAsStringSync(),
      contains('tools:keep="@raw/$sound"'),
    );

    final caf = File('ios/Runner/$sound.caf').readAsBytesSync();
    expect(String.fromCharCodes(caf.take(4)), 'caff');
    expect(
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
      contains('$sound.caf in Resources */,'),
    );
  });
}
