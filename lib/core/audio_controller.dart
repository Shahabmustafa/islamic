import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/names.dart';
import '../data/reciters.dart';
import 'quran_repo.dart';
import 'recitation_downloads.dart';

/// Plays ayah-by-ayah recitation, from the device where it was downloaded and
/// otherwise from everyayah.com, and reports which ayah is playing.
///
/// Also plays the 99 names, because just_audio_background allows the app only
/// one player: starting one recitation ends the other.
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

  /// True while the player holds the 99 names instead of a surah.
  bool namesActive = false;

  /// Zero-based index of the name being recited, or the last one recited.
  /// Null before the first name and after the whole list has finished.
  int? nameIndex;

  /// Whether the queue holds the whole list, not just one tapped name.
  bool _wholeList = false;

  /// Counts name queues, so that an outdated load cannot change the state.
  int _nameLoad = 0;
  bool _loadingNames = false;

  AudioPlayer get _p {
    final p = _player;
    if (p != null) return p;
    final np = AudioPlayer();
    _player = np;
    _subs.add(
      np.currentIndexStream.listen((i) {
        if (i == null || i >= _map.length || _loadingNames) return;
        if (namesActive) {
          nameIndex = _map[i];
          notifyListeners();
          return;
        }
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
          if (_wholeList) nameIndex = null;
        }
        notifyListeners();
      }, onError: _fail),
    );
    // Losing the connection in the middle of a surah is only reported here.
    _subs.add(np.errorStream.listen(_fail));
    return np;
  }

  void _fail(Object e, [StackTrace? st]) {
    if (namesActive) {
      _showError('Could not play the audio. Please try again.');
      return;
    }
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

  void _showError([
    String message =
        'Could not load the recitation. Please check your internet connection.',
  ]) {
    error = message;
    loading = false;
    playing = false;
    notifyListeners();
  }

  /// Plays [s] starting at ayah [startIndex] and continues to the end of the surah.
  Future<void> play(Surah s, int startIndex, Reciter r) async {
    _leaveNames();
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

  /// Recites the names from [start] to the end of the list.
  Future<void> playNames([int start = 0]) =>
      _playNames([for (var i = 0; i < divineNames.length; i++) i], start);

  /// Recites one name. While the whole list is being recited, moves to [index]
  /// and carries on from there.
  Future<void> playName(int index) async {
    if (namesActive && _wholeList && playing && error == null) {
      await _player?.seek(Duration.zero, index: index);
      return;
    }
    await _playNames([index], index);
  }

  Future<void> _playNames(List<int> names, int start) async {
    final load = ++_nameLoad;
    surah = null;
    reciter = null;
    ayahIndex = null;
    namesActive = true;
    nameIndex = start;
    _wholeList = names.length > 1;
    _map = names;
    _local = [];
    _loadingNames = true;
    error = null;
    loading = true;
    completed = false;
    notifyListeners();
    try {
      final p = _p;
      await p.setAudioSources([
        for (final i in names)
          AudioSource.asset(
            nameAudioAsset(i),
            tag: MediaItem(
              id: 'name-${i + 1}',
              title: divineNames[i].transliteration,
              album: '99 Names of Allah',
              artist: divineNames[i].arabic,
            ),
          ),
      ], initialIndex: names.indexOf(start));
      if (load != _nameLoad) return;
      _loadingNames = false;
      unawaited(p.play());
    } on PlayerInterruptedException {
      // Another name or a surah was started before this one had loaded.
    } catch (e) {
      if (load != _nameLoad) return;
      _loadingNames = false;
      _fail(e);
    }
  }

  void _leaveNames() {
    _nameLoad++;
    _loadingNames = false;
    _wholeList = false;
    namesActive = false;
    nameIndex = null;
  }

  /// Plays or pauses the names. After a single tapped name it recites the
  /// list from that name on.
  Future<void> toggleNames() async {
    final p = _player;
    if (p == null || !namesActive || completed || error != null) {
      return playNames(namesActive ? nameIndex ?? 0 : 0);
    }
    if (p.playing) {
      await p.pause();
    } else {
      unawaited(p.play());
    }
  }

  /// Moves [step] names forward or back.
  Future<void> stepName(int step) async {
    final to = (nameIndex ?? 0) + step;
    if (!namesActive || to < 0 || to >= divineNames.length) return;
    await playName(to);
  }

  /// Ends the names, and leaves a surah alone.
  Future<void> stopNames() async {
    if (namesActive) await stop();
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
    _leaveNames();
    error = null;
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
