import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

/// The rows of one table: key columns (a JSON list, so that it can be a map
/// key) to the other columns.
typedef Rows = Map<String, Map<String, Object?>>;

/// The tables of supabase/migrations that hold a copy of the phone's data.
enum SyncTable {
  settings('user_settings', ['name'], ['value']),
  bookmarks('quran_bookmarks', ['surah', 'ayah'], []),
  prayers('prayer_log', ['day', 'prayer'], []),
  qaza('qaza_counts', ['name'], ['amount'], counts: true),
  tasbih('tasbih_counters', ['dhikr'], ['amount'], counts: true),
  tasbihDays('tasbih_history', ['day', 'dhikr'], ['amount'], counts: true),
  events('calendar_events', ['title', 'month', 'day', 'hijri_year'], ['remind']);

  const SyncTable(
    this.table,
    this.keys,
    this.columns, {
    this.counts = false,
  });

  final String table;
  final List<String> keys;
  final List<String> columns;

  /// Holds an amount that two phones can both add to. A missing row is 0.
  final bool counts;

  static String key(List<Object> parts) => jsonEncode(parts);
  static List<Object?> parts(String key) => jsonDecode(key) as List;

  Map<String, Object?> keyColumns(String key) => {
    for (final (i, part) in parts(key).indexed) keys[i]: part,
  };
}

/// Everything of one user that is kept in the account.
@immutable
class SyncData {
  const SyncData(this._tables);
  static const empty = SyncData({});

  final Map<SyncTable, Rows> _tables;

  Rows operator [](SyncTable t) => _tables[t] ?? const {};

  /// Theme, language and the like stay as they are on [phone] when the account
  /// has no choice for them.
  SyncData withMissingSettings(SyncData phone) => SyncData({
    ..._tables,
    SyncTable.settings: {
      ...phone[SyncTable.settings],
      ...this[SyncTable.settings],
    },
  });

  Object toJson() => {
    for (final e in _tables.entries) e.key.table: e.value,
  };

  factory SyncData.fromJson(Object? json) {
    final all = json as Map<String, Object?>;
    return SyncData({
      for (final t in SyncTable.values)
        t: {
          for (final e
              in ((all[t.table] ?? const <String, Object?>{})
                      as Map<String, Object?>)
                  .entries)
            e.key: Map<String, Object?>.from(e.value! as Map),
        },
    });
  }

  // 30 and 30.0 are the same number here, and so are maps in another order.
  // Both happen to values that have been through the database.
  static const _deep = DeepCollectionEquality();
  static bool same(Object? a, Object? b) => _deep.equals(a, b);

  @override
  bool operator ==(Object other) =>
      other is SyncData &&
      SyncTable.values.every((t) => same(this[t], other[t]));

  @override
  int get hashCode =>
      Object.hashAll([for (final t in SyncTable.values) _deep.hash(this[t])]);
}

/// Combines the changes made on this phone with those made on other phones.
///
/// [base] is what both sides had after the last sync. A side that still equals
/// it has not changed, so the other side wins. When both changed a row, this
/// phone wins, except for amounts, where both changes are added up.
///
/// With a null [base] this phone meets the account for the first time: what the
/// account has wins, amounts take the higher number, and the rest is added.
SyncData mergeData({
  required SyncData? base,
  required SyncData local,
  required SyncData remote,
}) => SyncData({
  for (final t in SyncTable.values)
    t: {
      for (final key in {...local[t].keys, ...remote[t].keys})
        if (_mergeRow(
              t,
              base?[t][key],
              local[t][key],
              remote[t][key],
              first: base == null,
            )
            case final row?)
          key: row,
    },
});

Map<String, Object?>? _mergeRow(
  SyncTable t,
  Map<String, Object?>? base,
  Map<String, Object?>? local,
  Map<String, Object?>? remote, {
  required bool first,
}) {
  if (t.counts) {
    int amount(Map<String, Object?>? row) => (row?['amount'] ?? 0) as int;
    final l = amount(local), r = amount(remote);
    final n = first ? (l > r ? l : r) : l + r - amount(base);
    return n <= 0 ? null : {'amount': n};
  }
  if (first) return remote ?? local;
  return SyncData.same(local, base) ? remote : local;
}
