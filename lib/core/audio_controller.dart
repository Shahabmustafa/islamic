import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/reciters.dart';
import 'quran_repo.dart';

/// Streams ayah-by-ayah recitation from everyayah.com and reports which ayah is playing.
class QuranAudio extends ChangeNotifier {
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];

  Surah? surah;
  Reciter? reciter;

  /// Zero-based index of the ayah being recited, or null (e.g. during the Bismillah).
  int? ayahIndex;
  bool playing = false;
  bool loading = false;
  String? error;

  /// Maps player queue position -> ayah index (-1 = the opening Bismillah).
  List<int> _map = [];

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
        playing = st.playing && st.processingState != ProcessingState.completed;
        loading =
            st.processingState == ProcessingState.loading ||
            st.processingState == ProcessingState.buffering;
        if (st.processingState == ProcessingState.completed) {
          ayahIndex = null;
          playing = false;
        }
        notifyListeners();
      }, onError: _fail),
    );
    _subs.add(np.playbackEventStream.listen((_) {}, onError: _fail));
    return np;
  }

  void _fail(Object e, [StackTrace? st]) {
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
    notifyListeners();

    // The MediaItem tag drives the lock-screen / notification controls while the app is closed.
    MediaItem tag(String id, String title) => MediaItem(
      id: id,
      title: title,
      album: '${s.englishName} • ${s.arabicName}',
      artist: r.name,
    );
    final sources = <AudioSource>[];
    _map = [];
    if (startIndex == 0 && s.hasBismillah) {
      sources.add(
        AudioSource.uri(
          Uri.parse(r.ayahUrl(1, 1)),
          tag: tag('bismillah-${r.id}', 'Bismillah'),
        ),
      );
      _map.add(-1);
    }
    for (var i = startIndex; i < s.ayahs.length; i++) {
      sources.add(
        AudioSource.uri(
          Uri.parse(r.ayahUrl(s.number, i + 1)),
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
      _fail(e);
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
