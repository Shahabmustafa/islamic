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
  QuranAudio([this._downloads, this.retryDelays = _defaultRetries]);
  final RecitationDownloads? _downloads;

  /// Pauses before each new attempt when the connection drops in mid-surah.
  final List<Duration> retryDelays;
  static const _defaultRetries = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 20),
  ];
  Timer? _retry;
  int _attempts = 0;

  /// The ayah that the attempts are for.
  int? _attemptsFor;

  /// True once some of the current recitation has been heard.
  bool _heard = false;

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
            st.processingState == ProcessingState.buffering ||
            _retry != null;
        if (playing && st.processingState == ProcessingState.ready) {
          _heard = true;
        }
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
    if (_retryLater()) return;
    _showError();
  }

  /// A short loss of signal should not end a long recitation: the same ayah is
  /// loaded again. Returns false when it is time to show the error instead.
  bool _retryLater() {
    if (!_heard) return false; // never started, so tell the listener at once
    if (_retry != null) return true;
    if (_attemptsFor != ayahIndex) {
      _attemptsFor = ayahIndex;
      _attempts = 0;
    }
    if (_attempts >= retryDelays.length) return false;
    _retry = Timer(retryDelays[_attempts++], () {
      _retry = null;
      if (surah != null) unawaited(_reload());
    });
    loading = true;
    playing = false;
    notifyListeners();
    return true;
  }

  void _cancelRetry() {
    _retry?.cancel();
    _retry = null;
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
    final heard = _heard;
    var failed = false;
    try {
      await _start(surah!, ayahIndex ?? 0, reciter!);
    } catch (_) {
      failed = true;
    } finally {
      _reloading = false;
    }
    if (failed && !namesActive) {
      _heard = heard;
      if (!_retryLater()) _showError();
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
    _cancelRetry();
    _attempts = 0;
    _heard = false;
    try {
      await _start(s, startIndex, r);
    } catch (e) {
      if (namesActive) return; // the names were started before it had loaded
      _fail(e);
    }
  }

  Future<void> _start(Surah s, int startIndex, Reciter r) async {
    error = null;
    surah = s;
    reciter = r;
    ayahIndex = startIndex;
    loading = true;
    completed = false;
    notifyListeners();
    await _downloads?.ready;
    if (surah != s) return; // something else was started meanwhile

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
          tag: tag(
            '${r.id}-${s.number}-${i + 1}',
            '${s.englishName} • Ayah ${i + 1}',
          ),
        ),
      );
      _map.add(i);
    }
    final p = _p;
    await p.setAudioSources(sources);
    unawaited(p.play());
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
    _cancelRetry();
    _heard = false;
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
    if (_retry != null) {
      // Waiting for the connection: stop trying, and offer Play again.
      _cancelRetry();
      _showError();
      return;
    }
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
    _cancelRetry();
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
    _cancelRetry();
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
    super.dispose();
  }
}
