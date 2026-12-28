import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/tools/tasbih_store.dart';
import '../qaza_log.dart';
import '../my_events.dart';
import '../settings.dart';
import 'sync_data.dart';

/// A setting as it is kept in the account.
class _Setting {
  const _Setting(this.name, this.accepts, this.read, this.write);

  /// A setting that is one saved value of type [T] under the same name.
  static _Setting value<T extends Object>(
    String name, [
    bool Function(T)? valid,
  ]) => _Setting(
    name,
    (v) => v is T && (valid == null || valid(v)),
    (p) => p.get(name),
    (p, v) => _put(p, name, v),
  );

  // The database returns 30.0 as 30.
  static _Setting decimal(String name) => _Setting(
    name,
    (v) => v is num,
    (p) => p.getDouble(name),
    (p, v) => _put(p, name, (v as num?)?.toDouble()),
  );

  static _Setting list(String name) => _Setting(
    name,
    (v) => v is List && v.every((e) => e is String),
    (p) => p.getStringList(name),
    (p, v) => _put(p, name, (v as List?)?.cast<String>()),
  );

  /// Numbers under [prefix] + key. Always present, so removing one is a change.
  static _Setting numbers(String name, String prefix, List<String> keys) =>
      _Setting(
        name,
        (v) => v is Map && v.values.every((e) => e is int),
        (p) => {
          for (final k in keys)
            if (p.getInt('$prefix$k') case final n?) k: n,
        },
        (p, v) {
          for (final k in keys) {
            _put(p, '$prefix$k', (v as Map?)?[k]);
          }
        },
      );

  /// Two numbers that only mean something together.
  static _Setting pair(String name, String a, String b) => _Setting(
    name,
    (v) => v is List && v.length == 2 && v.every((e) => e is int),
    (p) {
      final x = p.getInt(a), y = p.getInt(b);
      return x == null || y == null ? null : [x, y];
    },
    (p, v) {
      _put(p, a, (v as List?)?[0]);
      _put(p, b, v?[1]);
    },
  );

  final String name;
  final bool Function(Object? value) accepts;
  final Object? Function(SharedPreferences) read;
  final void Function(SharedPreferences, Object? value) write;
}

void _put(SharedPreferences p, String key, Object? value) {
  switch (value) {
    case null:
      p.remove(key);
    case final bool v:
      p.setBool(key, v);
    case final int v:
      p.setInt(key, v);
    case final double v:
      p.setDouble(key, v);
    case final String v:
      p.setString(key, v);
    case final List<String> v:
      p.setStringList(key, v);
  }
}

/// Not kept in the account, because they belong to one phone: the location,
/// the notification switches (each phone asks for its own permission) and
/// downloaded files.
final _settings = [
  _Setting.value<int>('theme', (v) => v >= 0 && v <= 2),
  _Setting.value<String>('lang'),
  _Setting.value<String>('country'),
  _Setting.value<String>('reciter'),
  _Setting.decimal('arabicSize'),
  _Setting.decimal('transSize'),
  _Setting.value<bool>('showUrdu'),
  _Setting.value<bool>('showEnglish'),
  _Setting.value<bool>('translationView'),
  _Setting.list('extraTranslations'),
  _Setting.value<String>('tafseer'),
  _Setting.value<String>('hadithLang'),
  _Setting.pair('lastRead', 'lastSurah', 'lastAyah'),
  _Setting.value<int>('mushafPage'),
  _Setting.value<String>('method'),
  _Setting.value<bool>('hanafi'),
  _Setting.value<int>('hijriOffset'),
  _Setting.numbers('prayerShift', 'shift_', fardKeys),
  _Setting.numbers('jamaat', 'jamaat_', const [...fardKeys, jumuahKey]),
  _Setting.list('alertPrayers'),
  _Setting.value<String>('takbirVoice'),
  for (final k in fardKeys) ...[
    _Setting.value<String>('azanVoice_$k'),
    _Setting.value<bool>('azanMute_$k'),
  ],
  _Setting.pair('quranTime', 'quranHour', 'quranMinute'),
  _Setting.value<String>('tasbih_beads'),
  _Setting.value<bool>('tasbih_vibrate'),
  _Setting.value<bool>('tasbih_sound'),
  for (final d in dhikrs) _Setting.value<int>('tasbih_target_${d.id}'),
];

/// Reads and writes the data on the phone in the shape of the account.
class LocalData {
  LocalData(this._p);

  final SharedPreferences _p;

  static final _settingByName = {for (final s in _settings) s.name: s};
  static final _dhikrIds = {for (final d in dhikrs) d.id};
  static const _dayPrefix = 'tasbih_day_';
  static const _madeUp = 'made_up';
  static final _qazaNames = {
    for (final q in QazaPrayer.values) q.name,
    _madeUp,
  };

  /// False for a row that this version of the app cannot store. Such rows stay
  /// in the account as they are; a newer version may have written them.
  static bool understands(SyncTable t, String key, Map<String, Object?> row) {
    final parts = SyncTable.parts(key);
    return switch (t) {
      SyncTable.settings =>
        _settingByName[parts[0]]?.accepts(row['value']) ?? false,
      SyncTable.qaza => _qazaNames.contains(parts[0]),
      SyncTable.tasbih => _dhikrIds.contains(parts[0]),
      SyncTable.tasbihDays => _dhikrIds.contains(parts[1]),
      _ => true,
    };
  }

  SyncData read() => SyncData({
    SyncTable.settings: {
      for (final s in _settings)
        if (s.read(_p) case final v?)
          SyncTable.key([s.name]): {'value': v},
    },
    SyncTable.bookmarks: {
      for (final b in _p.getStringList('bookmarks') ?? const <String>[])
        if (b.split(':').map(int.tryParse).toList() case [
          final int surah,
          final int ayah,
        ])
          SyncTable.key([surah, ayah]): {},
    },
    SyncTable.prayers: {
      for (final e in _p.getStringList('prayed') ?? const <String>[])
        if (e.split(':') case [final day, final prayer])
          SyncTable.key([day, prayer]): {},
    },
    SyncTable.qaza: {
      for (final name in _qazaNames)
        if (_p.getInt('qaza_$name') case final int n when n > 0)
          SyncTable.key([name]): {'amount': n},
    },
    SyncTable.tasbih: {
      for (final id in _dhikrIds)
        if (_p.getInt('tasbih_$id') case final int n when n > 0)
          SyncTable.key([id]): {'amount': n},
    },
    SyncTable.tasbihDays: {
      for (final k in _p.getKeys())
        if (k.startsWith(_dayPrefix))
          for (final MapEntry(key: id, value: n) in _day(k).entries)
            if (n is int && n > 0 && _dhikrIds.contains(id))
              SyncTable.key([k.substring(_dayPrefix.length), id]): {
                'amount': n,
              },
    },
    SyncTable.events: {
      for (final e in _events()) _eventKey(e): {'remind': e.remind},
    },
  });

  /// Makes the phone hold exactly [data]. What is not in it is removed.
  void write(SyncData data) {
    final settings = data[SyncTable.settings];
    for (final s in _settings) {
      s.write(_p, settings[SyncTable.key([s.name])]?['value']);
    }

    // Rows that were here keep their order; new ones follow.
    List<String> ordered(String name, Iterable<String> wanted) {
      final all = wanted.toSet();
      final old = (_p.getStringList(name) ?? const []).where(all.contains);
      return {...old, ...all}.toList();
    }

    _p.setStringList(
      'bookmarks',
      ordered('bookmarks', [
        for (final k in data[SyncTable.bookmarks].keys)
          SyncTable.parts(k).join(':'),
      ]),
    );
    _p.setStringList(
      'prayed',
      ordered('prayed', [
        for (final k in data[SyncTable.prayers].keys)
          SyncTable.parts(k).join(':'),
      ]),
    );

    int amount(SyncTable t, String id) =>
        (data[t][SyncTable.key([id])]?['amount'] ?? 0) as int;
    for (final name in _qazaNames) {
      _p.setInt(
        'qaza_$name',
        amount(SyncTable.qaza, name).clamp(0, QazaLog.maxCount),
      );
    }
    for (final id in _dhikrIds) {
      _p.setInt('tasbih_$id', amount(SyncTable.tasbih, id));
    }

    final days = <String, Map<String, int>>{};
    for (final MapEntry(:key, value: row)
        in data[SyncTable.tasbihDays].entries) {
      final parts = SyncTable.parts(key);
      (days['${parts[0]}'] ??= {})['${parts[1]}'] = row['amount']! as int;
    }
    for (final k in _p.getKeys().toList()) {
      if (k.startsWith(_dayPrefix) &&
          !days.containsKey(k.substring(_dayPrefix.length))) {
        _p.remove(k);
      }
    }
    days.forEach((d, counts) {
      _p.setString('$_dayPrefix$d', jsonEncode(counts));
    });

    // Reminders are scheduled by id, so known events keep theirs.
    final known = {for (final e in _events()) _eventKey(e): e.id};
    var lastId = known.values.fold(0, (a, b) => a > b ? a : b);
    _p.setString(
      'myEvents',
      jsonEncode([
        for (final MapEntry(:key, value: row) in data[SyncTable.events].entries)
          if (SyncTable.parts(key) case [
            final String title,
            final int month,
            final int day,
            final int year,
          ])
            MyEvent(
              id: known[key] ?? ++lastId,
              title: title,
              month: month,
              day: day,
              year: year == 0 ? null : year,
              remind: row['remind'] == true,
            ).toJson(),
      ]),
    );
  }

  Map<String, Object?> _day(String key) {
    try {
      return jsonDecode(_p.getString(key)!) as Map<String, Object?>;
    } catch (_) {
      return const {}; // A damaged day must not stop the sync.
    }
  }

  List<MyEvent> _events() {
    try {
      return [
        for (final e in jsonDecode(_p.getString('myEvents') ?? '[]') as List)
          if (MyEvent.fromJson(e) case final event?) event,
      ];
    } on FormatException {
      return const [];
    }
  }

  static String _eventKey(MyEvent e) =>
      SyncTable.key([e.title, e.month, e.day, e.year ?? 0]);
}
