import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prayers that are made up when missed. Witr is wajib in the Hanafi school.
enum QazaPrayer {
  fajr('Fajr'),
  dhuhr('Dhuhr'),
  asr('Asr'),
  maghrib('Maghrib'),
  isha('Isha'),
  witr('Witr');

  const QazaPrayer(this.label);
  final String label;
}

/// The counts at one moment, so that a change can be undone.
@immutable
class QazaSnapshot {
  const QazaSnapshot._(this._left, this._madeUp);
  final Map<QazaPrayer, int> _left;
  final int _madeUp;
}

/// How many missed prayers are left to make up. Stored on the phone,
/// and in the account of a user who is logged in.
class QazaLog extends ChangeNotifier {
  QazaLog(this._p) {
    _read();
  }

  void _read() {
    for (final q in QazaPrayer.values) {
      _left[q] = _p.getInt(_key(q)) ?? 0;
    }
    _madeUp = _p.getInt(_madeUpKey) ?? 0;
  }

  /// Highest count for one prayer, more than a lifetime of days.
  static const maxCount = 99999;
  static const _madeUpKey = 'qaza_made_up';
  static String _key(QazaPrayer q) => 'qaza_${q.name}';

  final SharedPreferences _p;

  /// Reads the counts again, after data from the account was saved.
  void reload() {
    _read();
    notifyListeners();
  }

  final Map<QazaPrayer, int> _left = {};
  int _madeUp = 0;

  int left(QazaPrayer q) => _left[q]!;
  int get madeUp => _madeUp;

  /// Witr is listed for Hanafi users, and for anyone who still has some left.
  List<QazaPrayer> visible({required bool hanafi}) => [
    for (final q in QazaPrayer.values)
      if (q != QazaPrayer.witr || hanafi || left(q) > 0) q,
  ];

  int get total => _left.values.fold(0, (a, b) => a + b);

  /// Days counted in calendar terms: a year is 365 days, a month is 30.
  static int daysIn({int years = 0, int months = 0, int days = 0}) =>
      years * 365 + months * 30 + days;

  void setLeft(QazaPrayer q, int count) => _change(() {
    _left[q] = count.clamp(0, maxCount);
  });

  void addMissed(QazaPrayer q) => setLeft(q, left(q) + 1);

  /// Adds [days] missed days to each of [prayers].
  void addDays(int days, Iterable<QazaPrayer> prayers) => _change(() {
    for (final q in prayers) {
      _left[q] = (left(q) + days).clamp(0, maxCount);
    }
  });

  /// One missed prayer has been made up.
  void makeUp(QazaPrayer q) {
    if (left(q) == 0) return;
    _change(() {
      _left[q] = left(q) - 1;
      _madeUp++;
    });
  }

  void clear() => _change(() {
    for (final q in QazaPrayer.values) {
      _left[q] = 0;
    }
    _madeUp = 0;
  });

  QazaSnapshot snapshot() => QazaSnapshot._(Map.of(_left), _madeUp);

  void restore(QazaSnapshot s) => _change(() {
    _left.addAll(s._left);
    _madeUp = s._madeUp;
  });

  void _change(void Function() change) {
    change();
    for (final q in QazaPrayer.values) {
      _p.setInt(_key(q), left(q));
    }
    _p.setInt(_madeUpKey, _madeUp);
    notifyListeners();
  }
}
