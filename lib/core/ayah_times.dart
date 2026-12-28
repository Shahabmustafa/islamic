import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../data/reciters.dart';
import 'quran_repo.dart';

/// Where each ayah lies within a whole surah, as queued by the player: the
/// opening Bismillah, where there is one, then every ayah.
///
/// The recitation is one file per ayah, and the player learns the length of a
/// file only when it opens it. The lengths therefore come with the app, made
/// by `tool/build_ayah_times.py`.
class SurahTimeline {
  SurahTimeline(List<Duration> lengths) : _ends = [] {
    for (final l in lengths) {
      _ends.add((_ends.isEmpty ? Duration.zero : _ends.last) + l);
    }
  }

  /// The time at which each queue item ends.
  final List<Duration> _ends;

  /// Length unit of the files: 20 ms.
  static const _unit = 20;

  static String asset(Reciter r) => 'assets/ayah_times/${r.id}.bin';

  /// Null when there are no lengths for [r].
  static Future<SurahTimeline?> load(Surah s, Reciter r) async {
    final ByteData data;
    try {
      data = await rootBundle.load(asset(r));
    } catch (_) {
      return null;
    }
    Duration length(int globalAyah) => Duration(
      milliseconds: data.getUint16((globalAyah - 1) * 2, Endian.little) * _unit,
    );
    return SurahTimeline([
      if (s.hasBismillah) length(1),
      for (final a in s.ayahs) length(a.global),
    ]);
  }

  Duration get total => _ends.last;

  Duration _start(int index) => index == 0 ? Duration.zero : _ends[index - 1];

  /// The time in the surah, [inItem] into the queue item [index].
  Duration position(int index, Duration inItem) {
    if (index >= _ends.length) return total;
    final d = _start(index) + inItem;
    return d > _ends[index] ? _ends[index] : d;
  }

  /// The queue item at [time], and how far into it that is.
  (int, Duration) at(Duration time) {
    if (time <= Duration.zero) return (0, Duration.zero);
    var i = _ends.indexWhere((end) => time < end);
    if (i < 0) i = _ends.length - 1;
    return (i, time - _start(i));
  }
}
