import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_sync.dart';
import 'sync_data.dart';

/// The tables of supabase/migrations. Row rules on the server let a user reach
/// only their own rows; the user id is sent as well, so that nothing can land
/// in another account if the login changes in between.
class SupabaseRemoteData implements RemoteData {
  SupabaseRemoteData(this._client);

  final SupabaseClient _client;

  /// The server never sends more rows than this in one answer.
  static const _page = 1000;
  static const _batch = 500;

  @override
  Future<SyncData> pull(String userId) async => SyncData(
    Map.fromEntries(
      await Future.wait([
        for (final t in SyncTable.values)
          _pullTable(userId, t).then((rows) => MapEntry(t, rows)),
      ]),
    ),
  );

  Future<Rows> _pullTable(String userId, SyncTable t) async {
    final rows = <String, Map<String, Object?>>{};
    for (var from = 0; ; from += _page) {
      PostgrestTransformBuilder<PostgrestList> query = _client
          .from(t.table)
          .select([...t.keys, ...t.columns].join(','))
          .eq('user_id', userId);
      for (final k in t.keys) {
        query = query.order(k, ascending: true);
      }
      final page = await query.range(from, from + _page - 1);
      for (final row in page) {
        rows[SyncTable.key([for (final k in t.keys) row[k] as Object])] = {
          for (final v in t.columns) v: row[v],
        };
      }
      if (page.length < _page) return rows;
    }
  }

  @override
  Future<void> push(
    String userId,
    SyncTable table, {
    required Rows upserts,
    required List<String> deletes,
  }) async {
    final rows = [
      for (final e in upserts.entries)
        {'user_id': userId, ...table.keyColumns(e.key), ...e.value},
    ];
    for (var i = 0; i < rows.length; i += _batch) {
      await _client
          .from(table.table)
          .upsert(
            rows.skip(i).take(_batch).toList(),
            onConflict: ['user_id', ...table.keys].join(','),
          );
    }
    for (final key in deletes) {
      await _client.from(table.table).delete().match({
        'user_id': userId,
        for (final e in table.keyColumns(key).entries) e.key: e.value!,
      });
    }
  }
}
