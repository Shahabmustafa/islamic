import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/quran_editions.dart';
import 'quran_repo.dart';

/// One surah of an edition, exactly as QuranEnc.com publishes it.
class SurahText {
  const SurahText(this.version, this.ayahs, this.footnotes);
  final String version;
  final List<String> ayahs;
  final List<String> footnotes;

  String of(QuranEdition e, int ayah) => switch (e.field) {
    EditionField.translation => ayahs[ayah - 1],
    EditionField.footnotes => footnotes[ayah - 1],
  };
}

/// Translations and tafseer from QuranEnc.com. A surah is fetched the first time
/// it is opened and kept on the device, so it can be read again offline.
class QuranTexts extends ChangeNotifier {
  QuranTexts(
    this._quran, {
    http.Client? client,
    Future<Directory> Function()? root,
  }) : _client = client ?? http.Client(),
       _root = root ?? _defaultRoot {
    ready = _open();
  }

  static const _host = 'https://quranenc.com/api/v1';
  static const _timeout = Duration(seconds: 25);
  static const _versionAge = Duration(days: 7);

  static Future<Directory> _defaultRoot() async {
    // Not the cache folder: the system may empty that at any time.
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/quranenc');
  }

  final QuranRepo _quran;
  final http.Client _client;
  final Future<Directory> Function() _root;
  late final Future<void> ready;
  Directory? _dir;
  bool _disposed = false;

  // Keys are "edition/surah".
  final Map<String, SurahText> _loaded = {};
  final Set<String> _failed = {};
  final Map<String, Future<SurahText?>> _running = {};

  /// Surahs on the device, for each edition.
  final Map<String, Set<int>> _saved = {};
  final Map<String, Future<String>> _versions = {};
  final Set<String> _downloads = {};
  final Set<String> _downloadFailed = {};

  Future<void> _open() async {
    if (kIsWeb) return;
    try {
      final dir = await _root();
      await dir.create(recursive: true);
      await for (final f in dir.list(recursive: true)) {
        if (f is! File) continue;
        final parts = f.uri.pathSegments;
        final n = int.tryParse(parts.last.replaceFirst('.json', ''));
        if (n != null) (_saved[parts[parts.length - 2]] ??= {}).add(n);
      }
      _dir = dir;
    } catch (e) {
      debugPrint('Saved translations are unavailable: $e');
    }
    _notify();
  }

  static String _id(QuranEdition e, int surah) => '${e.key}/$surah';

  SurahText? text(QuranEdition e, int surah) => _loaded[_id(e, surah)];
  bool failed(QuranEdition e, int surah) => _failed.contains(_id(e, surah));

  /// Starts loading unless it is loaded, loading or failed. Safe in build().
  void ensure(QuranEdition e, int surah) {
    final id = _id(e, surah);
    if (_loaded.containsKey(id) || _failed.contains(id)) return;
    unawaited(_load(e, surah));
  }

  void retry(QuranEdition e, int surah) {
    _failed.remove(_id(e, surah));
    ensure(e, surah);
    _notify();
  }

  Future<SurahText?> _load(QuranEdition e, int surah) {
    final id = _id(e, surah);
    return _running[id] ??= _read(e, surah).then((t) {
      _running.remove(id);
      if (t == null) {
        _failed.add(id);
      } else {
        _failed.remove(id);
        _loaded[id] = t;
      }
      _notify();
      return t;
    });
  }

  Future<SurahText?> _read(QuranEdition e, int surah) async {
    await ready;
    final saved = await _fromDevice(e, surah);
    if (saved != null) {
      // Shown at once; a newer version replaces it when there is internet.
      unawaited(_refresh(e, surah, saved));
      return saved;
    }
    try {
      return await _fetch(e, surah);
    } catch (err) {
      debugPrint('${_id(e, surah)} could not be loaded: $err');
      return null;
    }
  }

  Future<void> _refresh(QuranEdition e, int surah, SurahText saved) async {
    try {
      if (await _version(e) == saved.version) return;
      _loaded[_id(e, surah)] = await _fetch(e, surah);
      _notify();
    } catch (_) {
      // Keeps the saved version until the next time.
    }
  }

  /// The published version; asked at most once a week.
  Future<String> _version(QuranEdition e) => _versions[e.key] ??= () async {
    final dir = _dir;
    final file = dir == null ? null : File('${dir.path}/${e.key}/version');
    String? known;
    try {
      if (file != null && await file.exists()) {
        known = await file.readAsString();
        final age = DateTime.now().difference(await file.lastModified());
        if (age < _versionAge) return known;
      }
      final res = await _client
          .get(Uri.parse('$_host/translations/updates?key=${e.key}'))
          .timeout(_timeout);
      final version = res.statusCode == 200
          ? (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['version']
          : null;
      if (version is String && version.isNotEmpty) {
        if (file != null) {
          await file.parent.create(recursive: true);
          await file.writeAsString(version);
        }
        return version;
      }
    } catch (err) {
      debugPrint('Version of ${e.key} is not known: $err');
      if (known == null) unawaited(Future(() => _versions.remove(e.key)));
    }
    return known ?? e.version;
  }();

  Future<SurahText> _fetch(QuranEdition e, int surah) async {
    final res = await _client
        .get(Uri.parse('$_host/translation/sura/${e.key}/$surah'))
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw HttpException('Status ${res.statusCode}');
    }
    final version = await _version(e);
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final t = _parse(version, surah, body['result'] as List);
    await _save(e, surah, t);
    return t;
  }

  /// Refuses an answer with a missing, repeated or misplaced ayah.
  SurahText _parse(String version, int surah, List<dynamic> rows) {
    final count = _quran.surah(surah).ayahs.length;
    if (rows.length != count) {
      throw FormatException('${rows.length} ayahs instead of $count');
    }
    final ayahs = <String>[], notes = <String>[];
    for (final (i, r) in rows.indexed) {
      final row = r as Map<String, dynamic>;
      if ('${row['sura']}' != '$surah' || '${row['aya']}' != '${i + 1}') {
        throw FormatException('Ayah ${row['aya']} in place ${i + 1}');
      }
      ayahs.add((row['translation'] as String? ?? '').trim());
      notes.add((row['footnotes'] as String? ?? '').trim());
    }
    return SurahText(version, ayahs, notes);
  }

  Future<SurahText?> _fromDevice(QuranEdition e, int surah) async {
    final dir = _dir;
    if (dir == null || !(_saved[e.key]?.contains(surah) ?? false)) return null;
    try {
      final raw = await File(
        '${dir.path}/${_id(e, surah)}.json',
      ).readAsString();
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return _parse(map['version'] as String, surah, map['result'] as List);
    } catch (err) {
      debugPrint('Saved ${_id(e, surah)} is damaged: $err');
      _saved[e.key]?.remove(surah);
      return null;
    }
  }

  Future<void> _save(QuranEdition e, int surah, SurahText t) async {
    final dir = _dir;
    if (dir == null) return;
    try {
      final path = '${dir.path}/${_id(e, surah)}.json';
      final part = File('$path.part');
      await part.parent.create(recursive: true);
      await part.writeAsString(
        jsonEncode({
          'version': t.version,
          'result': [
            for (var i = 0; i < t.ayahs.length; i++)
              {
                'sura': surah,
                'aya': i + 1,
                'translation': t.ayahs[i],
                'footnotes': t.footnotes[i],
              },
          ],
        }),
      );
      await part.rename(path);
      (_saved[e.key] ??= {}).add(surah);
    } on FileSystemException catch (err) {
      debugPrint('Could not save ${_id(e, surah)}: $err'); // still readable now
    }
  }

  // Whole editions, for reading without internet.

  static const bool canDownload = !kIsWeb;

  int savedSurahs(QuranEdition e) => _saved[e.key]?.length ?? 0;
  int get totalSurahs => _quran.surahs.length;
  bool downloaded(QuranEdition e) => savedSurahs(e) == totalSurahs;
  bool downloading(QuranEdition e) => _downloads.contains(e.key);
  bool downloadFailed(QuranEdition e) => _downloadFailed.contains(e.key);

  Future<void> download(QuranEdition e) async {
    if (!canDownload || !_downloads.add(e.key)) return;
    _downloadFailed.remove(e.key);
    _notify();
    try {
      await ready;
      if (_dir == null) throw const FileSystemException('No storage');
      for (final s in _quran.surahs) {
        if (!_downloads.contains(e.key) || _disposed) break;
        if (_saved[e.key]?.contains(s.number) ?? false) continue;
        await _fetch(e, s.number);
        if (!(_saved[e.key]?.contains(s.number) ?? false)) {
          throw const FileSystemException('No space');
        }
        _notify();
      }
    } catch (err) {
      debugPrint('Download of ${e.key} stopped: $err');
      _downloadFailed.add(e.key);
    }
    _downloads.remove(e.key);
    _notify();
  }

  /// Keeps the surahs saved so far; the next download carries on from there.
  void cancelDownload(QuranEdition e) {
    if (_downloads.remove(e.key)) _notify();
  }

  Future<void> remove(QuranEdition e) async {
    _downloads.remove(e.key);
    _saved.remove(e.key);
    _loaded.removeWhere((id, _) => id.startsWith('${e.key}/'));
    _versions.remove(e.key);
    _notify();
    try {
      await Directory('${_dir!.path}/${e.key}').delete(recursive: true);
    } on FileSystemException catch (err) {
      debugPrint('Could not delete ${e.key}: $err');
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
