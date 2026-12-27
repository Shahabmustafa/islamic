import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/notification_service.dart';
import 'package:testing_project/data/takbir_voices.dart';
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

  testWidgets('Settings shows the chosen voice while alerts are on', (
    tester,
  ) async {
    setScreen(tester, const Size(360, 3000));
    for (final on in [true, false]) {
      await tester.pumpWidget(
        app(
          SettingsScreen(key: UniqueKey()),
          settings: await makeSettings({
            'prayerAlerts': on,
            'takbirVoice': 'allahu_akbar_egypt',
          }),
          repo: loadRepo(),
        ),
      );
      await tester.pump();
      expect(
        find.text('Allahu Akbar voice'),
        on ? findsOneWidget : findsNothing,
      );
    }
  });
}
