import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/recitation_downloads.dart';
import 'package:noorvia/data/reciters.dart';
import 'package:noorvia/features/quran/now_playing_screen.dart';

import 'support/harness.dart';

final _mp3 = [0x49, 0x44, 0x33, ...List.filled(500, 1)];

void main() {
  final repo = loadRepo();
  final reciter = reciters.first;
  final ikhlas = repo.surah(112); // Bismillah + 4 ayahs
  final fatiha = repo.surah(1);
  late Directory dir;
  late List<String> requests;

  setUpAll(loadFonts);
  setUp(() {
    dir = Directory.systemTemp.createTempSync('recitations');
    requests = [];
  });
  tearDown(() {
    L10n.lang = AppLang.en;
    dir.deleteSync(recursive: true);
  });

  RecitationDownloads make(http.Response Function(String path) answer) =>
      RecitationDownloads(
        root: () async => dir,
        client: MockClient((r) async {
          requests.add(r.url.path);
          return answer(r.url.path);
        }),
      );
  http.Response ok(String _) => http.Response.bytes(_mp3, 200);

  List<String> onDisk() => [
    for (final f in dir.listSync(recursive: true).whereType<File>())
      f.uri.pathSegments.last,
  ]..sort();

  test('a surah is saved with its Bismillah and found after a restart', () async {
    final d = make(ok);
    expect(d.status(reciter, ikhlas), DownloadStatus.none);
    final job = d.download(reciter, ikhlas);
    expect(d.status(reciter, ikhlas), DownloadStatus.downloading);
    await job;
    expect(d.status(reciter, ikhlas), DownloadStatus.done);
    expect(onDisk(), [
      '001001.mp3', '112001.mp3', '112002.mp3', '112003.mp3', '112004.mp3', //
    ]);

    final again = make((_) => fail('nothing to download'));
    await again.ready;
    expect(again.status(reciter, ikhlas), DownloadStatus.done);
    final path = again.localPath(reciter, 112, 2)!;
    expect(File(path).readAsBytesSync(), _mp3);
    expect(again.localPath(reciters[1], 112, 2), isNull);
    expect(again.localPath(reciter, 113, 1), isNull);
  });

  test('a failed download keeps complete ayahs and resumes', () async {
    var online = false;
    final d = make(
      (p) => online || !p.endsWith('112003.mp3')
          ? ok(p)
          : http.Response('', 503),
    );
    await d.download(reciter, ikhlas);
    expect(d.status(reciter, ikhlas), DownloadStatus.failed);
    expect(onDisk().any((f) => f.endsWith('.part')), false);
    final kept = onDisk().length;

    online = true;
    requests.clear();
    await d.download(reciter, ikhlas);
    expect(d.status(reciter, ikhlas), DownloadStatus.done);
    expect(requests.length, 5 - kept);
  });

  test('a Wi-Fi login page is not saved as audio', () async {
    final d = make((_) => http.Response('<html>Log in</html>', 200));
    await d.download(reciter, ikhlas);
    expect(d.status(reciter, ikhlas), DownloadStatus.failed);
    expect(onDisk(), isEmpty);
  });

  test('cancel frees the space', () async {
    final d = make(ok);
    final job = d.download(reciter, ikhlas);
    d.cancel(reciter, ikhlas);
    await job;
    expect(d.status(reciter, ikhlas), DownloadStatus.none);
    expect(onDisk(), isEmpty);
  });

  test('the shared Bismillah stays while another surah needs it', () async {
    final d = make(ok);
    await d.download(reciter, ikhlas);
    await d.download(reciter, fatiha);
    await d.remove(reciter, fatiha);
    expect(d.status(reciter, ikhlas), DownloadStatus.done);
    await d.remove(reciter, ikhlas);
    expect(onDisk(), isEmpty);
  });

  test('the list has every saved, cut off and running download', () async {
    var online = true;
    final d = make((p) => online ? ok(p) : http.Response('', 503));
    expect(d.opening, true);
    await d.ready;
    expect((d.opening, d.unavailable), (false, false));
    expect(d.all, isEmpty);
    await d.download(reciters[1], ikhlas);
    // Its Bismillah is 1:1, which alone is not a download of Al-Fatihah.
    expect(d.all, [(reciters[1], 112)]);

    final job = d.download(reciter, fatiha);
    expect(d.all, [(reciter, 1), (reciters[1], 112)]);
    await job;
    online = false;
    await d.download(reciter, ikhlas);
    expect(d.all, [(reciter, 1), (reciter, 112), (reciters[1], 112)]);

    final again = make(ok);
    await again.ready;
    expect(again.all, [(reciter, 1), (reciters[1], 112)]);
    await again.remove(reciters[1], ikhlas);
    expect(again.all, [(reciter, 1)]);
  });

  test('the folder can be opened again after a failure', () async {
    var free = false;
    final d = RecitationDownloads(
      root: () async => free ? dir : throw const FileSystemException('Full'),
      client: MockClient((_) async => http.Response('', 404)),
    );
    await d.ready;
    expect(d.unavailable, true);
    free = true;
    await d.reopen();
    expect(d.unavailable, false);
  });

  test('half-written files from a closed app are cleaned up', () async {
    File('${dir.path}/${reciter.folder}/112001.mp3.x.part')
      ..createSync(recursive: true)
      ..writeAsBytesSync(_mp3);
    final d = make(ok);
    await d.ready;
    expect(onDisk(), isEmpty);
  });

  test('every credited reciter photo is bundled', () {
    for (final r in reciters) {
      final photo = r.photo;
      if (photo != null) expect(File(photo).existsSync(), true, reason: photo);
    }
  });

  for (final status in DownloadStatus.values) {
    testWidgets('player with download ${status.name} fits', (tester) async {
      mockPlugins();
      for (final lang in AppLang.values) {
        for (final (size, scale) in const [
          (Size(320, 568), 1.0),
          (Size(320, 568), 2.0),
          (Size(360, 780), 1.0),
        ]) {
          setScreen(tester, size);
          await tester.pumpWidget(
            app(
              const NowPlayingScreen(),
              settings: await makeSettings({
                'lang': lang.code,
                'theme': lang == AppLang.en ? 1 : 2,
              }),
              repo: repo,
              audio: FakeAudio(ikhlas),
              downloads: FakeDownloads(status),
              textScale: scale,
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull, reason: '$lang $size $scale');
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }
}
