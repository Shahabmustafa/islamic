import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:testing_project/core/quran_texts.dart';
import 'package:testing_project/data/quran_editions.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  final edition = translationEditions.first;
  late Directory dir;
  late List<String> asked;
  var version = '1.0.1';
  var online = true;
  List<Map<String, Object?>> Function(List<Map<String, Object?>>)? damage;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('texts');
    asked = [];
    version = '1.0.1';
    online = true;
    damage = null;
  });
  tearDown(() => dir.deleteSync(recursive: true));

  http.Response json(Object body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), 200);

  QuranTexts make() => QuranTexts(
    repo,
    root: () async => dir,
    client: MockClient((r) async {
      if (!online) throw http.ClientException('offline');
      asked.add(r.url.path);
      if (r.url.path.endsWith('/updates')) return json({'version': version});
      final surah = int.parse(r.url.pathSegments.last);
      final rows = [
        for (final a in repo.surah(surah).ayahs)
          <String, Object?>{
            'sura': '$surah',
            'aya': '${a.number}',
            'translation': 'v$version text $surah:${a.number}',
            'footnotes': a.number == 1 ? '[1] note' : null,
          },
      ];
      return json({'result': damage?.call(rows) ?? rows});
    }),
  );

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 300 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), true);
  }

  test('each ayah gets its own text, and it is kept for offline', () async {
    var texts = make()..ensure(edition, 112);
    await until(() => texts.text(edition, 112) != null);
    final t = texts.text(edition, 112)!;
    expect(t.version, '1.0.1');
    expect(t.ayahs, [for (var i = 1; i <= 4; i++) 'v1.0.1 text 112:$i']);
    expect(t.footnotes, ['[1] note', '', '', '']);

    online = false;
    texts = make()..ensure(edition, 112);
    await until(() => texts.text(edition, 112) != null);
    expect(texts.text(edition, 112)!.ayahs, t.ayahs);
  });

  test('offline without a saved copy fails, and retry works', () async {
    online = false;
    final texts = make()..ensure(edition, 112);
    await until(() => texts.failed(edition, 112));
    online = true;
    texts.retry(edition, 112);
    await until(() => texts.text(edition, 112) != null);
    expect(texts.failed(edition, 112), false);
  });

  test('a missing, repeated or misplaced ayah is refused', () async {
    for (final d
        in <List<Map<String, Object?>> Function(List<Map<String, Object?>>)>[
          (rows) => rows.sublist(1),
          (rows) => [rows[0], rows[0], rows[2], rows[3]],
          (rows) => rows.reversed.toList(),
        ]) {
      damage = d;
      final texts = make()..ensure(edition, 112);
      await until(() => texts.failed(edition, 112));
      expect(texts.savedSurahs(edition), 0);
    }
  });

  test('a new version replaces the saved one', () async {
    var texts = make()..ensure(edition, 112);
    await until(() => texts.savedSurahs(edition) == 1);
    version = '1.0.2';
    // The version is asked again after a week.
    File(
      '${dir.path}/${edition.key}/version',
    ).setLastModifiedSync(DateTime.now().subtract(const Duration(days: 8)));
    texts = make()..ensure(edition, 112);
    await until(() => texts.text(edition, 112)?.version == '1.0.2');
    expect(texts.text(edition, 112)!.ayahs.first, startsWith('v1.0.2'));
  });

  test('a damaged file is fetched again', () async {
    var texts = make()..ensure(edition, 112);
    await until(() => texts.savedSurahs(edition) == 1);
    File('${dir.path}/${edition.key}/112.json').writeAsStringSync('{"ver');
    texts = make()..ensure(edition, 112);
    await until(() => texts.text(edition, 112) != null);
  });

  test(
    'a whole edition downloads, survives a restart and is removed',
    () async {
      var texts = make();
      await texts.download(edition);
      expect(texts.downloaded(edition), true);
      expect(texts.downloadFailed(edition), false);

      online = false;
      texts = make();
      await texts.ready;
      expect(texts.downloaded(edition), true);

      await texts.remove(edition);
      expect(texts.savedSurahs(edition), 0);
      expect(Directory('${dir.path}/${edition.key}').existsSync(), false);
    },
  );

  test('a stopped download carries on where it was', () async {
    final texts = make();
    texts.addListener(() {
      if (texts.savedSurahs(edition) == 5) texts.cancelDownload(edition);
    });
    await texts.download(edition);
    expect(texts.savedSurahs(edition), 5);
    asked.clear();
    await make().download(edition);
    expect(asked.where((p) => p.contains('/sura/')).length, 109);
  });
}
