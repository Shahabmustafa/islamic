import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:testing_project/core/audio_controller.dart';
import 'package:testing_project/core/recitation_downloads.dart';
import 'package:testing_project/data/reciters.dart';

import 'support/fake_player.dart';
import 'support/harness.dart';

Future<void> _settle() => Future.delayed(const Duration(milliseconds: 60));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ikhlas = loadRepo().surah(112);
  final reciter = reciters.first;
  late Directory dir;
  late FakePlayerPlatform platform;
  late RecitationDownloads downloads;
  late QuranAudio audio;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('playback');
    JustAudioPlatform.instance = platform = FakePlayerPlatform();
    downloads = RecitationDownloads(
      root: () async => dir,
      client: MockClient(
        (_) async => http.Response.bytes([0x49, 0x44, 0x33, 1, 2], 200),
      ),
    );
    audio = QuranAudio(downloads);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  bool local(String uri) => uri.startsWith('file://');

  test('a downloaded surah plays only from files that exist', () async {
    await downloads.download(reciter, ikhlas);
    await audio.play(ikhlas, 0, reciter);
    expect(platform.loads.last.length, 5);
    for (final uri in platform.loads.last) {
      expect(local(uri), true, reason: uri);
      expect(File.fromUri(Uri.parse(uri)).existsSync(), true, reason: uri);
    }
  });

  test('without a download it streams as before', () async {
    await audio.play(ikhlas, 0, reciter);
    expect(platform.loads.last, [
      reciter.ayahUrl(1, 1),
      for (var i = 1; i <= 4; i++) reciter.ayahUrl(112, i),
    ]);
  });

  test('internet lost after downloading: carries on from the files', () async {
    await audio.play(ikhlas, 0, reciter); // streaming
    await downloads.download(reciter, ikhlas);
    platform.players.last.emit(ProcessingStateMessage.ready, 3); // ayah 3
    await _settle();
    expect(audio.ayahIndex, 2);
    platform.players.last.emit(ProcessingStateMessage.idle, 3, error: 1);
    await _settle();
    expect(audio.error, isNull);
    expect(platform.loads.last.length, 2); // ayahs 3 and 4
    expect(platform.loads.last.every(local), true);
  });

  test('internet lost without a download shows the error', () async {
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    final loads = platform.loads.length;
    platform.players.last.emit(ProcessingStateMessage.idle, 1, error: 1);
    await _settle();
    expect(audio.error, isNotNull);
    expect(audio.playing, false);
    expect(platform.loads.length, loads);
  });

  test('the end of the surah is reported', () async {
    await audio.play(ikhlas, 0, reciter);
    expect(audio.completed, false);
    platform.players.last.emit(ProcessingStateMessage.completed, 4);
    await _settle();
    expect(audio.completed, true);
  });
}
