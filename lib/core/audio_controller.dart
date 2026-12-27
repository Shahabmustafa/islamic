import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/reciters.dart';
import 'quran_repo.dart';
import 'recitation_downloads.dart';

/// Plays ayah-by-ayah recitation, from the device where it was downloaded and
/// otherwise from everyayah.com, and reports which ayah is playing.
class QuranAudio extends ChangeNotifier {
  QuranAudio([this._downloads]);
  final RecitationDownloads? _downloads;

  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];

  Surah? surah;
  Reciter? reciter;

  /// Zero-based index of the ayah being recited, or null (e.g. during the Bismillah).
  int? ayahIndex;
  bool playing = false;
  bool loading = false;

  /// True once the last ayah has finished.
  bool completed = false;
  String? error;

  /// Maps player queue position -> ayah index (-1 = the opening Bismillah).
  List<int> _map = [];

  /// For each queue position, whether it plays from the device.
  List<bool> _local = [];
  bool _reloading = false;

  bool get active => surah != null;

  AudioPlayer get _p {
    final p = _player;
    if (p != null) return p;
    final np = AudioPlayer();
    _player = np;
    _subs.add(
      np.currentIndexStream.listen((i) {
        if (i == null || i >= _map.length) return;
        ayahIndex = _map[i] < 0 ? null : _map[i];
        notifyListeners();
      }),
    );
    _subs.add(
      np.playerStateStream.listen((st) {
        playing =
            st.playing &&
            st.processingState != ProcessingState.completed &&
            st.processingState != ProcessingState.idle;
        loading =
            st.processingState == ProcessingState.loading ||
            st.processingState == ProcessingState.buffering;
        completed = st.processingState == ProcessingState.completed;
        if (completed) {
          ayahIndex = null;
          playing = false;
        }
        notifyListeners();
      }, onError: _fail),
    );
    // Losing the connection in the middle of a surah is only reported here.
    _subs.add(np.errorStream.listen(_fail));
    return np;
  }

  void _fail(Object e, [StackTrace? st]) {
    if (_reloading) return;
    if (_sourceChanged()) {
      unawaited(_reload());
      return;
    }
    _showError();
  }

  /// Whether the current ayah was downloaded or removed since it was queued.
  bool _sourceChanged() {
    final s = surah, r = reciter, d = _downloads;
    if (s == null || r == null || d == null) return false;
    final i = ayahIndex;
    final at = _map.indexOf(i ?? -1);
    if (at < 0) return false;
    final path = i == null
        ? d.localPath(r, 1, 1)
        : d.localPath(r, s.number, i + 1);
    return _local[at] != (path != null);
  }

  /// Carries on from the same ayah with the files that exist now.
  Future<void> _reload() async {
    _reloading = true;
    try {
      await play(surah!, ayahIndex ?? 0, reciter!);
    } finally {
      _reloading = false;
    }
  }

  void _showError() {
    error =
        'Could not load the recitation. Please check your internet connection.';
    loading = false;
    playing = false;
    notifyListeners();
  }

  /// Plays [s] starting at ayah [startIndex] and continues to the end of the surah.
  Future<void> play(Surah s, int startIndex, Reciter r) async {
    error = null;
    surah = s;
    reciter = r;
    ayahIndex = startIndex;
    loading = true;
    completed = false;
    notifyListeners();
    await _downloads?.ready;

    // The MediaItem tag drives the lock-screen / notification controls while the app is closed.
    MediaItem tag(String id, String title) => MediaItem(
      id: id,
      title: title,
      album: '${s.englishName} • ${s.arabicName}',
      artist: r.name,
    );
    final sources = <AudioSource>[];
    _map = [];
    _local = [];
    Uri source(int surah, int ayah) {
      final path = _downloads?.localPath(r, surah, ayah);
      _local.add(path != null);
      return path != null ? Uri.file(path) : Uri.parse(r.ayahUrl(surah, ayah));
    }

    if (startIndex == 0 && s.hasBismillah) {
      sources.add(
        AudioSource.uri(
          source(1, 1),
          tag: tag('bismillah-${r.id}', 'Bismillah'),
        ),
      );
      _map.add(-1);
    }
    for (var i = startIndex; i < s.ayahs.length; i++) {
      sources.add(
        AudioSource.uri(
          source(s.number, i + 1),
          tag: tag('${r.id}-${s.number}-${i + 1}', '${s.englishName} • Ayah ${i + 1}'),
        ),
      );
      _map.add(i);
    }
    try {
      final p = _p;
      await p.setAudioSources(sources);
      unawaited(p.play());
    } catch (e) {
      _reloading ? _showError() : _fail(e);
    }
  }

  Future<void> toggle() async {
    final p = _player;
    if (p == null) return;
    final s = surah, r = reciter;
    if (error != null && s != null && r != null) {
      // The queue never loaded (usually no internet), so load it again.
      return play(s, ayahIndex ?? 0, r);
    }
    if (p.playing) {
      await p.pause();
    } else {
      if (p.processingState == ProcessingState.completed) {
        await p.seek(Duration.zero, index: 0);
      }
      unawaited(p.play());
    }
  }

  Stream<Duration> get positionStream =>
      _player?.positionStream ?? const Stream.empty();
  Stream<Duration?> get durationStream =>
      _player?.durationStream ?? const Stream.empty();
  Stream<Duration> get bufferedStream =>
      _player?.bufferedPositionStream ?? const Stream.empty();
  Future<void> seek(Duration d) async => _player?.seek(d);

  Future<void> next() async => _player?.seekToNext();
  Future<void> previous() async => _player?.seekToPrevious();

  Future<void> stop() async {
    await _player?.stop();
    surah = null;
    ayahIndex = null;
    playing = false;
    loading = false;
    completed = false;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
    super.dispose();
  }
}
