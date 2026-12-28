import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:testing_project/core/audio_controller.dart';
import 'package:testing_project/core/ayah_times.dart';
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
    audio = QuranAudio(downloads, const [
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
    ]);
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
    expect(platform.loads.last.length, 5);
    expect(platform.starts.last, 3); // ayah 3, after the Bismillah
    expect(platform.loads.last.every(local), true);
  });

  test('a short loss of signal carries on from the same ayah', () async {
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    platform.players.last.emit(ProcessingStateMessage.ready, 3); // ayah 3
    await _settle();
    platform.players.last.emit(ProcessingStateMessage.idle, 3, error: 1);
    await _settle();
    expect(audio.error, isNull);
    expect(audio.ayahIndex, 2);
    expect(audio.playing, true);
    expect(platform.starts.last, 3);
  });

  test('internet lost for good shows the error after the attempts', () async {
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    final loads = platform.loads.length;
    platform.failing = true;
    platform.players.last.emit(ProcessingStateMessage.idle, 1, error: 1);
    await _settle();
    expect(audio.error, isNotNull);
    expect(audio.playing, false);
    expect(platform.loads.length, loads + 2);

    // Play again picks up the same ayah once there is internet.
    platform.failing = false;
    await audio.toggle();
    await _settle();
    expect(audio.error, isNull);
    expect(audio.playing, true);
    expect(platform.loads.last.length, 5);
  });

  test('stop ends the attempts', () async {
    audio = QuranAudio(downloads, const [Duration(milliseconds: 100)]);
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    final loads = platform.loads.length;
    platform.players.last.emit(ProcessingStateMessage.idle, 1, error: 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await audio.stop();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(platform.loads.length, loads);
    expect(audio.surah, isNull);
  });

  test('a recitation that never started shows the error at once', () async {
    platform.failing = true;
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    expect(audio.error, isNotNull);
  });

  test(
    'the longest surah is queued whole, in order, without repeats',
    () async {
      final baqarah = loadRepo().surah(2);
      await audio.play(baqarah, 0, reciter);
      expect(platform.loads.last, [
        reciter.ayahUrl(1, 1),
        for (var i = 1; i <= 286; i++) reciter.ayahUrl(2, i),
      ]);
      for (var i = 1; i <= 286; i++) {
        platform.players.last.emit(ProcessingStateMessage.ready, i);
        await Future<void>.delayed(Duration.zero);
        expect(audio.ayahIndex, i - 1);
      }
    },
  );

  test('the end of the surah is reported', () async {
    await audio.play(ikhlas, 0, reciter);
    expect(audio.completed, false);
    platform.players.last.emit(ProcessingStateMessage.completed, 4);
    await _settle();
    expect(audio.completed, true);
  });

  test('from the middle, the ayahs before it can still be reached', () async {
    await audio.play(ikhlas, 2, reciter);
    expect(platform.loads.last.length, 5);
    expect(platform.starts.last, 3);
    expect(audio.ayahIndex, 2);
    await audio.previous();
    await _settle();
    expect(audio.ayahIndex, 1);
  });

  test('one seek bar covers the whole surah', () async {
    final baqarah = loadRepo().surah(2);
    await audio.play(baqarah, 0, reciter);
    await _settle();
    final times = audio.timeline!;
    // Alafasy takes a little over two hours.
    expect(times.total.inMinutes, inInclusiveRange(110, 140));

    const five = Duration(minutes: 5);
    final (index, offset) = times.at(five);
    await audio.seekSurah(five);
    await _settle();
    expect(platform.starts.last, index);
    expect(platform.seeks.last, offset);
    expect(audio.ayahIndex, index - 1); // after the Bismillah
    expect(audio.ayahAtTime(five), index - 1);
    expect(times.position(index, offset), five);
    expect(platform.loads.length, 1, reason: 'moving must not load again');
  });

  test('moving without internet loads the surah from that time', () async {
    platform.failing = true;
    await audio.play(ikhlas, 0, reciter);
    await _settle();
    expect(audio.error, isNotNull);
    platform.failing = false;
    final (index, _) = audio.timeline!.at(const Duration(seconds: 12));
    await audio.seekSurah(const Duration(seconds: 12));
    await _settle();
    expect(audio.error, isNull);
    expect(platform.starts.last, index);
  });

  test('moving back from the end shows the ayah again', () async {
    await audio.play(ikhlas, 0, reciter);
    platform.players.last.emit(ProcessingStateMessage.ready, 4);
    platform.players.last.emit(ProcessingStateMessage.completed, 4);
    await _settle();
    expect(audio.ayahIndex, isNull);
    await audio.seekSurah(audio.timeline!.total - const Duration(seconds: 1));
    await _settle();
    expect(audio.completed, false);
    expect(audio.ayahIndex, 3);
  });

  test('every reciter has the length of every ayah', () async {
    final repo = loadRepo();
    for (final r in reciters) {
      final file = File(SurahTimeline.asset(r));
      expect(file.lengthSync(), 6236 * 2, reason: r.id);
      final units = file.readAsBytesSync().buffer.asUint16List();
      // 0.6 seconds to 15 minutes.
      expect(units.every((u) => u > 30 && u < 45000), true, reason: r.id);
      final fatiha = (await SurahTimeline.load(repo.surah(1), r))!.total;
      expect(fatiha.inSeconds, inInclusiveRange(25, 200), reason: r.id);
    }
  });
}
