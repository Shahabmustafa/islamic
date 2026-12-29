import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/reciters.dart';
import 'quran_repo.dart';

enum DownloadStatus { none, downloading, failed, done }

/// Saves recitations on the device, one surah and reciter at a time, so that
/// they can be played without internet.
///
/// Each ayah is written to a temporary name and renamed once it is complete, so
/// a file that exists is always whole. A download that stops half way continues
/// from the missing ayahs.
class RecitationDownloads extends ChangeNotifier {
  RecitationDownloads({http.Client? client, Future<Directory> Function()? root})
    : _client = client ?? http.Client(),
      _root = root ?? _defaultRoot {
    ready = _scan();
  }

  static Future<Directory> _defaultRoot() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/recitations');
  }

  /// Browsers have no file system to keep recitations in.
  static const bool supported = !kIsWeb;

  static const _parallel = 4;
  static const _attempts = 2;
  static const _idleTimeout = Duration(seconds: 30);

  final http.Client _client;
  final Future<Directory> Function() _root;

  /// Completes when the files already on the device are known.
  late Future<void> ready;
  Directory? _dir;

  /// True until the first look at the files is over.
  bool get opening => _opening;
  bool _opening = true;

  /// True when the folder could not be opened, for example without free space.
  bool get unavailable => !_opening && _dir == null;
  bool _disposed = false;

  /// Complete files, as "folder/SSSAAA.mp3".
  final Set<String> _files = {};
  final Map<String, _Job> _jobs = {};
  final Set<String> _failed = {};

  /// Looks at the files again after [unavailable].
  Future<void> reopen() {
    if (_opening) return ready;
    _opening = true;
    _notify();
    return ready = _scan();
  }

  Future<void> _scan() async {
    if (!supported) {
      _opening = false;
      return;
    }
    try {
      final dir = await _root();
      await dir.create(recursive: true);
      await for (final f in dir.list(recursive: true)) {
        if (f is! File) continue;
        final parts = f.uri.pathSegments;
        if (parts.last.endsWith('.mp3')) {
          _files.add('${parts[parts.length - 2]}/${parts.last}');
        } else {
          await f.delete(); // left behind when the app was closed
        }
      }
      _dir = dir;
    } catch (e) {
      debugPrint('Recitation downloads are unavailable: $e');
    }
    _opening = false;
    _notify();
  }

  static String _key(Reciter r, Surah s) => '${r.id}-${s.number}';

  /// Everything needed to play the surah from its beginning.
  static List<(int, int)> _ayahs(Surah s) => [
    if (s.hasBismillah) (1, 1),
    for (final a in s.ayahs) (s.number, a.number),
  ];

  /// Path of a downloaded ayah, or null when it has to be streamed.
  String? localPath(Reciter r, int surah, int ayah) {
    final dir = _dir;
    final file = r.ayahFile(surah, ayah);
    return dir != null && _files.contains(file) ? '${dir.path}/$file' : null;
  }

  /// Every recitation with something on the device or on its way, by surah and
  /// then in the order of [reciters].
  List<(Reciter, int)> get all {
    final surahs = <String, Set<int>>{}; // by folder
    for (final f in _files) {
      final slash = f.lastIndexOf('/');
      final name = f.substring(slash + 1);
      final surah = int.tryParse(name.substring(0, 3));
      if (surah == null) continue;
      // 1:1 alone is the Bismillah of another surah, not Al-Fatihah.
      if (name == '001001.mp3') continue;
      (surahs[f.substring(0, slash)] ??= {}).add(surah);
    }
    return [
      for (var n = 1; n <= 114; n++)
        for (final r in reciters)
          if ((surahs[r.folder]?.contains(n) ?? false) ||
              _jobs.containsKey('${r.id}-$n') ||
              _failed.contains('${r.id}-$n'))
            (r, n),
    ];
  }

  int total(Surah s) => _ayahs(s).length;

  int completed(Reciter r, Surah s) =>
      _ayahs(s).where((a) => _files.contains(r.ayahFile(a.$1, a.$2))).length;

  DownloadStatus status(Reciter r, Surah s) {
    final key = _key(r, s);
    if (_jobs.containsKey(key)) return DownloadStatus.downloading;
    if (completed(r, s) == total(s)) return DownloadStatus.done;
    return _failed.contains(key) ? DownloadStatus.failed : DownloadStatus.none;
  }

  Future<void> download(Reciter r, Surah s) async {
    final key = _key(r, s);
    if (!supported || _jobs.containsKey(key)) return;
    final job = _jobs[key] = _Job();
    _failed.remove(key);
    _notify();
    try {
      await ready;
      final dir = _dir;
      if (dir == null) throw const FileSystemException('No storage');
      await Directory('${dir.path}/${r.folder}').create(recursive: true);
      final queue = [
        for (final (surah, ayah) in _ayahs(s))
          if (localPath(r, surah, ayah) == null) (surah, ayah),
      ];
      Future<void> worker() async {
        while (queue.isNotEmpty && !job.stopped) {
          final (surah, ayah) = queue.removeAt(0);
          final file = r.ayahFile(surah, ayah);
          final saved = await _fetch(
            Uri.parse(r.ayahUrl(surah, ayah)),
            '${dir.path}/$file',
            '${dir.path}/$file.$key.part',
            job,
          );
          if (!saved) return;
          _files.add(file);
          _notify();
        }
      }

      await Future.wait([
        for (var i = 0; i < _parallel; i++)
          worker().onError<Object>((e, st) {
            job.stopped = true; // the other workers finish their ayah and stop
            Error.throwWithStackTrace(e, st);
          }),
      ]);
    } catch (e) {
      debugPrint('Recitation download failed: $e');
      if (!job.cancelled) _failed.add(key);
    }
    _jobs.remove(key);
    if (job.cancelled) await _delete(r, s);
    _notify();
  }

  /// Saves one ayah. Returns false when the download was stopped.
  Future<bool> _fetch(Uri url, String path, String temp, _Job job) async {
    for (var attempt = 1; ; attempt++) {
      final part = File(temp);
      try {
        final res = await _client
            .send(http.Request('GET', url))
            .timeout(_idleTimeout);
        if (res.statusCode != 200) {
          throw HttpException('Status ${res.statusCode}', uri: url);
        }
        final sink = part.openWrite();
        final head = <int>[];
        var length = 0;
        try {
          await for (final chunk in res.stream.timeout(_idleTimeout)) {
            if (job.stopped) break;
            if (head.length < 3) head.addAll(chunk.take(3 - head.length));
            length += chunk.length;
            sink.add(chunk);
          }
        } finally {
          await sink.close();
        }
        if (job.stopped) {
          await part.delete();
          return false;
        }
        // A Wi-Fi login page also answers 200, so check that this is an MP3.
        final expected = res.contentLength;
        if (!_isMp3(head) || (expected != null && length != expected)) {
          throw HttpException('Incomplete or not audio', uri: url);
        }
        await part.rename(path);
        return true;
      } catch (_) {
        if (await part.exists()) await part.delete();
        if (job.stopped) return false;
        if (attempt >= _attempts) rethrow;
      }
    }
  }

  static bool _isMp3(List<int> b) =>
      b.length == 3 &&
      ((b[0] == 0x49 && b[1] == 0x44 && b[2] == 0x33) || // "ID3"
          (b[0] == 0xFF && b[1] & 0xE0 == 0xE0)); // MPEG frame

  /// Stops a running download and frees the space it used.
  void cancel(Reciter r, Surah s) {
    final job = _jobs[_key(r, s)];
    if (job == null) return;
    job
      ..cancelled = true
      ..stopped = true;
  }

  Future<void> remove(Reciter r, Surah s) async {
    if (_jobs.containsKey(_key(r, s))) return;
    await _delete(r, s);
    _notify();
  }

  Future<void> _delete(Reciter r, Surah s) async {
    final dir = _dir;
    if (dir == null) return;
    for (final (surah, ayah) in _ayahs(s)) {
      final file = r.ayahFile(surah, ayah);
      if (surah == 1 && ayah == 1 && _bismillahNeeded(r, s)) continue;
      if (!_files.remove(file)) continue;
      try {
        await File('${dir.path}/$file').delete();
      } on FileSystemException catch (e) {
        debugPrint('Could not delete $file: $e');
      }
    }
  }

  /// Al-Fatihah 1:1 is also the Bismillah before other surahs, so it stays
  /// while any other recitation of this reciter is saved or being saved.
  bool _bismillahNeeded(Reciter r, Surah s) {
    final own = {for (final (a, b) in _ayahs(s)) r.ayahFile(a, b)};
    return _files.any(
          (f) => f.startsWith('${r.folder}/') && !own.contains(f),
        ) ||
        _jobs.keys.any((k) => k.startsWith('${r.id}-') && k != _key(r, s));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final j in _jobs.values) {
      j.stopped = true;
    }
    _client.close();
    super.dispose();
  }
}

class _Job {
  bool stopped = false;
  bool cancelled = false;
}
