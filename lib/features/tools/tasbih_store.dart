import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

/// One wazifa on the Tasbih screen.
class Dhikr {
  const Dhikr(this.id, this.arabic, this.label, this.defaultTarget);

  /// Saved on the phone. Never change or reuse an id.
  final String id;
  final String arabic;
  final String label;

  /// Beads in one round. 0 counts without a limit.
  final int defaultTarget;
}

const dhikrs = [
  Dhikr('subhanallah', 'سُبْحَانَ اللَّهِ', 'SubhanAllah', 33),
  Dhikr('alhamdulillah', 'الْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33),
  Dhikr('allahuakbar', 'اللَّهُ أَكْبَرُ', 'Allahu Akbar', 34),
  Dhikr('istighfar', 'أَسْتَغْفِرُ اللَّهَ', 'Astaghfirullah', 100),
  Dhikr('durood', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'Durood', 100),
  Dhikr('kalima', 'لَا إِلَهَ إِلَّا اللَّهُ', 'La ilaha illallah', 100),
  Dhikr('free', 'ذِكْر', 'Free counter', 0),
];

/// What was read on one day.
class TasbihDay {
  const TasbihDay(this.date, this.counts);

  final DateTime date;

  /// In the order of [dhikrs], without the ones that were not read.
  final List<(Dhikr, int)> counts;

  int get total => counts.fold(0, (sum, c) => sum + c.$2);
}

/// Saves the Tasbih counters, their targets and the daily history.
class TasbihStore {
  const TasbihStore(this._prefs);

  static const maxTarget = 99999;
  static const _dayPrefix = 'tasbih_day_';

  final SharedPreferences _prefs;

  int count(Dhikr d) => _prefs.getInt('tasbih_${d.id}') ?? 0;

  int target(Dhikr d) =>
      _prefs.getInt('tasbih_target_${d.id}') ?? d.defaultTarget;

  void setTarget(Dhikr d, int target) =>
      _prefs.setInt('tasbih_target_${d.id}', target);

  /// Saves the new [count], which is [by] more than the last one, and changes
  /// the history of today with it. Earlier days stay as they are.
  void change(
    Dhikr d, {
    required int count,
    required int by,
    required DateTime now,
  }) {
    _prefs.setInt('tasbih_${d.id}', count);
    final key = '$_dayPrefix${_dayKey(now)}';
    final day = _readDay(key);
    day[d.id] = math.max(0, (day[d.id] ?? 0) + by);
    _prefs.setString(key, jsonEncode(day));
  }

  /// Starts the counter again. The history keeps what was read.
  void reset(Dhikr d) => _prefs.setInt('tasbih_${d.id}', 0);

  /// Every day with at least one count, newest first.
  List<TasbihDay> history() {
    final days = <TasbihDay>[];
    for (final key in _prefs.getKeys()) {
      if (!key.startsWith(_dayPrefix)) continue;
      final date = DateTime.tryParse(key.substring(_dayPrefix.length));
      if (date == null) continue;
      final saved = _readDay(key);
      final counts = [
        for (final d in dhikrs)
          if ((saved[d.id] ?? 0) > 0) (d, saved[d.id]!),
      ];
      if (counts.isNotEmpty) days.add(TasbihDay(date, counts));
    }
    return days..sort((a, b) => b.date.compareTo(a.date));
  }

  Map<String, int> _readDay(String key) {
    final saved = _prefs.getString(key);
    if (saved == null) return {};
    try {
      return Map<String, int>.from(jsonDecode(saved) as Map);
    } catch (_) {
      return {}; // A damaged day must not stop the counter.
    }
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
