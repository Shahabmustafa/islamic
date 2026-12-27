import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:testing_project/core/audio_controller.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/data/names.dart';
import 'package:testing_project/data/reciters.dart';
import 'package:testing_project/features/tools/names_screen.dart';

import 'support/fake_player.dart';
import 'support/harness.dart';

/// Moves through the names without the audio plugin.
class _FakeNames extends FakeAudio {
  _FakeNames() {
    namesActive = true;
    playing = true;
  }
  final tapped = <int>[];
  bool stopped = false;

  void show(int? i) {
    nameIndex = i;
    notifyListeners();
  }

  @override
  Future<void> playName(int index) async => tapped.add(index);
  @override
  Future<void> stopNames() async => stopped = true;
}

/// Stands in for the recordings, so that playback is tested without them.
void _fakeRecordings() => TestDefaultBinaryMessengerBinding
    .instance
    .defaultBinaryMessenger
    .setMockMessageHandler('flutter/assets', (message) async {
      final key = Uri.decodeFull(utf8.decode(message!.buffer.asUint8List()));
      if (key.startsWith('assets/names/')) return ByteData(2000);
      final file = File('${Platform.environment['UNIT_TEST_ASSETS']}/$key');
      return file.existsSync()
          ? ByteData.sublistView(file.readAsBytesSync())
          : null;
    });

Future<void> _settle() => Future.delayed(const Duration(milliseconds: 60));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  _fakeRecordings();
  final repo = loadRepo();

  test('the player is on exactly when every name has a recording', () {
    final recorded = [
      for (var i = 0; i < divineNames.length; i++)
        if (File(nameAudioAsset(i)) case final f
            when f.existsSync() && f.lengthSync() > 1000)
          i,
    ];
    expect(recorded.length, nameRecordingsReady ? divineNames.length : 0);
    expect(
      File('pubspec.yaml').readAsLinesSync().contains('    - assets/names/v1/'),
      nameRecordingsReady,
    );
  });

  testWidgets('without recordings the screen only lists the names', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const NamesScreen(canPlay: false),
        settings: await makeSettings(),
        repo: repo,
      ),
    );
    expect(find.byType(MiniPlayer), findsNothing);
    expect(
      tester.widgetList<NameRow>(find.byType(NameRow)).map((r) => r.onTap),
      everyElement(isNull),
    );
  });

  group('playback', () {
    late FakePlayerPlatform platform;
    late QuranAudio audio;
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('names');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => dir.path,
          );
      JustAudioPlatform.instance = platform = FakePlayerPlatform();
      audio = QuranAudio();
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('the play button recites all names in order', () async {
      await audio.toggleNames();
      await _settle();
      expect(platform.loads.last.length, 99);
      expect(platform.loads.last.first, endsWith('001.mp3'));
      expect(platform.loads.last.last, endsWith('099.mp3'));
      expect(audio.nameIndex, 0);
      platform.players.last.emit(ProcessingStateMessage.ready, 41);
      await _settle();
      expect(audio.nameIndex, 41);
      platform.players.last.emit(ProcessingStateMessage.completed, 98);
      await _settle();
      expect(audio.nameIndex, isNull);
      expect(audio.playing, false);
    });

    test('a tapped name plays alone, then play goes on from it', () async {
      await audio.playName(6);
      await _settle();
      expect(platform.loads.last.single, endsWith('007.mp3'));
      expect(audio.nameIndex, 6);
      platform.players.last.emit(ProcessingStateMessage.completed, 0);
      await _settle();
      expect(audio.nameIndex, 6);
      await audio.toggleNames();
      await _settle();
      expect(platform.loads.last.length, 99);
      expect(platform.starts.last, 6);
      expect(audio.nameIndex, 6);
    });

    test('a tap during the whole list jumps there', () async {
      await audio.playNames();
      await _settle();
      final loads = platform.loads.length;
      await audio.playName(50);
      await _settle();
      expect(platform.loads.length, loads);
      expect(audio.nameIndex, 50);
    });

    test('next and previous stay inside the list', () async {
      await audio.playName(98);
      await audio.stepName(1);
      expect(audio.nameIndex, 98);
      await audio.stepName(-1);
      expect(audio.nameIndex, 97);
    });

    test('quick taps end on the last tapped name, without an error', () async {
      final taps = [for (var i = 0; i < 8; i++) audio.playName(i)];
      await Future.wait(taps);
      await _settle();
      expect(audio.nameIndex, 7);
      expect(platform.loads.last.single, endsWith('008.mp3'));
      expect(audio.error, isNull);
    });

    test('a surah and the names replace each other on one player', () async {
      await audio.playNames();
      await audio.play(repo.surah(112), 0, reciters.first);
      await _settle();
      expect(audio.namesActive, false);
      expect(audio.nameIndex, isNull);
      expect(audio.surah?.number, 112);
      await audio.stopNames(); // leaving the names screen
      expect(audio.surah?.number, 112);
      await audio.playNames();
      expect(audio.surah, isNull);
      expect(platform.players.length, 1);
    });
  });

  test('names started while a surah reconnects end the retry', () async {
    final platform = JustAudioPlatform.instance = FakePlayerPlatform();
    final audio = QuranAudio(null, const [Duration(milliseconds: 80)]);
    await audio.play(repo.surah(112), 0, reciters.first);
    await _settle();
    platform.players.last.emit(ProcessingStateMessage.idle, 1, error: 1);
    await _settle();
    await audio.playName(4);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(audio.namesActive, true);
    expect(audio.nameIndex, 4);
    expect(audio.surah, isNull);
    expect(audio.error, isNull);
    expect(platform.loads.last.single, endsWith('005.mp3'));
  });

  testWidgets('the name being recited is marked and scrolled into view', (
    tester,
  ) async {
    await loadFonts();
    setScreen(tester, const Size(360, 780));
    final audio = _FakeNames();
    await tester.pumpWidget(
      app(
        const NamesScreen(canPlay: true),
        settings: await makeSettings(),
        repo: repo,
        audio: audio,
      ),
    );
    for (final i in [0, 1, 45, 98]) {
      audio.show(i);
      await tester.pumpAndSettle();
      final row = tester
          .widgetList<NameRow>(find.byType(NameRow))
          .where((r) => r.selected)
          .single;
      expect(row.number, i + 1);
      expect(
        tester.getRect(find.byWidget(row)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(MiniPlayer)).top),
      );
      expect(
        tester.widget<MiniPlayer>(find.byType(MiniPlayer)).title,
        divineNames[i].transliteration,
      );
    }
    await tester.tap(find.text('As-Saboor').first);
    expect(audio.tapped, [98]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(audio.stopped, true);
    expect(tester.takeException(), isNull);
    L10n.lang = AppLang.en;
  });
}
