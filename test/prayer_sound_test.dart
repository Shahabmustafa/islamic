import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/notification_service.dart';
import 'package:testing_project/core/prayer_alarms.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/data/takbir_voices.dart';
import 'package:testing_project/features/more/azan_screen.dart';
import 'package:testing_project/features/more/settings_screen.dart';
import 'package:testing_project/features/more/takbir_sheet.dart';

import 'support/harness.dart';

/// Length of an Ogg Vorbis file: the last sample position over the rate.
double oggSeconds(Uint8List b) {
  final data = ByteData.sublistView(b);
  for (var i = b.length - 14; i >= 0; i--) {
    if (String.fromCharCodes(b.sublist(i, i + 4)) == 'OggS') {
      // The rate is 12 bytes into the first packet, which starts at byte 28.
      return data.getUint32(i + 6, Endian.little) /
          data.getUint32(40, Endian.little);
    }
  }
  throw const FormatException('not an Ogg file');
}

void main() {
  test('every voice ships with both apps', () {
    // A missing sound file makes the alert silent instead of failing loudly.
    const res = 'android/app/src/main/res/raw';
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    for (final v in TakbirVoice.values) {
      final ogg = File('$res/${v.file}.ogg').readAsBytesSync();
      expect(String.fromCharCodes(ogg.take(4)), 'OggS');
      // The buttons that silence an alert are watched for 7.5 seconds.
      expect(oggSeconds(ogg), inInclusiveRange(1, 7), reason: v.file);
      // The progress line in the picker runs for this long.
      expect(oggSeconds(ogg), closeTo(v.seconds, 0.05), reason: v.file);
      final caf = File('ios/Runner/${v.file}.caf').readAsBytesSync();
      expect(String.fromCharCodes(caf.take(4)), 'caff');
      expect(project, contains('/* ${v.file}.caf in Resources */,'));
      expect(NotificationService.prayerDetails(v).iOS!.sound, '${v.file}.caf');
    }
    expect(
      File('$res/keep.xml').readAsStringSync(),
      contains('tools:keep="@raw/allahu_akbar,@raw/allahu_akbar_*"'),
    );
  });

  test('the voice is saved, reschedules alerts and has a default', () async {
    final s = await makeSettings();
    expect(s.takbirVoice, TakbirVoice.morocco);
    var synced = 0;
    s.onScheduleChanged = () => synced++;
    s.setTakbirVoice(TakbirVoice.lebanon);
    expect(synced, 1);
    expect(
      (await makeSettings({'takbirVoice': 'allahu_akbar_lebanon'})).takbirVoice,
      TakbirVoice.lebanon,
    );
    expect(
      (await makeSettings({'takbirVoice': 'gone'})).takbirVoice,
      TakbirVoice.morocco,
    );
  });

  testWidgets('voices can be heard without choosing, or tapped to choose', (
    tester,
  ) async {
    final calls = <String>[];
    Completer<void>? playing;
    var broken = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('noor/takbir_preview'),
      (call) async {
        calls.add('${call.method} ${call.arguments ?? ''}'.trim());
        playing?.complete();
        playing = null;
        if (call.method == 'play') {
          if (broken) throw PlatformException(code: 'playback');
          await (playing = Completer<void>()).future;
        }
        return null;
      },
    );
    setScreen(tester, const Size(360, 1000));
    final s = await makeSettings({'prayerAlerts': true});
    await tester.pumpWidget(
      app(
        Builder(
          builder: (c) => TextButton(
            onPressed: () => showTakbirPicker(c),
            child: const Text('open'),
          ),
        ),
        settings: s,
        repo: loadRepo(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.byTooltip('Listen').first);
    await tester.pump();
    expect(calls, ['play allahu_akbar_aaqib']);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(s.takbirVoice, TakbirVoice.morocco);
    expect(find.byTooltip('Stop'), findsOneWidget);

    await tester.tap(find.text('Lebanon'));
    await tester.pump();
    await tester.pump();
    expect(calls.last, 'play allahu_akbar_lebanon');
    expect(s.takbirVoice, TakbirVoice.lebanon);
    // The first one ending must not show the second one as ended.
    expect(find.byTooltip('Stop'), findsOneWidget);
    playing!.complete();
    playing = null;
    await tester.pump();
    expect(find.byTooltip('Stop'), findsNothing);

    broken = true;
    await tester.tap(find.byTooltip('Listen').first);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('could not be played'), findsOneWidget);

    broken = false;
    await tester.tap(find.byTooltip('Listen').first);
    await tester.pump();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(calls.last, 'stop');
  });

  test('each prayer can have its own voice or none', () async {
    final s = await makeSettings({'prayerAlerts': true});
    s.setPrayerVoice('fajr', TakbirVoice.lebanon);
    s.setPrayerMuted('dhuhr', true);
    s.turnOffAlert('asr');

    Map<String, TakbirVoice?> voices(AppSettings s) => {
      for (final a in prayerAlertsFor(s, DateTime.now(), 3))
        a.prayer.key: a.voice,
    };
    const expected = {
      'fajr': TakbirVoice.lebanon,
      'dhuhr': null,
      'maghrib': TakbirVoice.morocco,
      'isha': TakbirVoice.morocco,
    };
    expect(voices(s), expected);
    s.reload();
    expect(voices(s), expected);

    final lines = PrayerAlarms.encode(
      prayerAlertsFor(s, DateTime.now(), 3),
    ).split('\n').map((l) => l.split('|').first.split(',').last).toSet();
    expect(lines, {'allahu_akbar_lebanon', 'mute', 'allahu_akbar'});
    final ios = NotificationService.prayerDetails(null).iOS!;
    expect(
      [ios.presentAlert, ios.presentSound, ios.sound],
      [true, false, null],
    );

    // One voice for all replaces the voices, and leaves muted prayers alone.
    s.setTakbirVoice(TakbirVoice.egypt);
    expect(voices(s), {
      'fajr': TakbirVoice.egypt,
      'dhuhr': null,
      'maghrib': TakbirVoice.egypt,
      'isha': TakbirVoice.egypt,
    });
    // Choosing a voice brings a muted prayer and one without alert back.
    s.setPrayerVoice('dhuhr', TakbirVoice.egypt);
    s.setPrayerVoice('asr', TakbirVoice.egypt);
    expect(voices(s).values.toSet(), {TakbirVoice.egypt});
    expect(voices(s).length, 5);
  });

  testWidgets('the azan screen mutes and changes one prayer', (tester) async {
    setScreen(tester, const Size(360, 1200));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('noor/takbir_preview'),
      (_) async => null,
    );
    final s = await makeSettings({'prayerAlerts': true});
    await tester.pumpWidget(
      app(const AzanScreen(), settings: s, repo: loadRepo()),
    );
    expect(find.text('Morocco'), findsNWidgets(6));

    await tester.tap(find.byTooltip('Mute').at(1));
    await tester.pump();
    expect(s.mutedPrayers, {'dhuhr'});
    expect(find.text('Muted'), findsOneWidget);
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pump();
    expect(s.mutedPrayers, isEmpty);

    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lebanon'));
    await tester.pumpAndSettle();
    expect(s.voiceFor('fajr'), TakbirVoice.lebanon);
    expect(s.voiceFor('isha'), TakbirVoice.morocco);
    await tester.tap(find.text('Alert off'));
    await tester.pumpAndSettle();
    expect(s.alertPrayers.contains('fajr'), false);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Different voices'), findsOneWidget);
    expect(find.text('Alert off'), findsOneWidget);
  });

  testWidgets('Settings opens the azan of each prayer while alerts are on', (
    tester,
  ) async {
    setScreen(tester, const Size(360, 3000));
    for (final on in [true, false]) {
      await tester.pumpWidget(
        app(
          SettingsScreen(key: UniqueKey()),
          settings: await makeSettings({'prayerAlerts': on}),
          repo: loadRepo(),
        ),
      );
      await tester.pump();
      expect(
        find.text('Azan for each prayer'),
        on ? findsOneWidget : findsNothing,
      );
    }
  });
}
