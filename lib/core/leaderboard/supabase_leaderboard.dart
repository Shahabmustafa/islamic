import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/supabase_auth_service.dart';
import 'leaderboard.dart';

/// The functions of the `leaderboard` migration in supabase/migrations.
class SupabaseLeaderboard extends Leaderboard {
  SupabaseLeaderboard(this._client);

  final SupabaseClient _client;

  @override
  Future<List<LeaderboardEntry>> load() => _run(() async {
    final rows = await _client.rpc<List<dynamic>>('get_leaderboard');
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        LeaderboardEntry(
          place: row['place'] as int?,
          name: row['name'] as String,
          days: row['days'] as int,
          isMe: row['is_me'] as bool,
        ),
    ];
  });

  @override
  Future<void> join(String name) => _run(
    () => _client.rpc<void>('join_leaderboard', params: {'p_name': name}),
  );

  @override
  Future<void> leave() =>
      _run(() => _client.rpc<void>('leave_leaderboard'));

  @override
  Future<void> publish(({DateTime lastDay, DateTime until})? streak) => _run(
    () => _client.rpc<void>(
      'publish_streak',
      params: {
        'p_last_day': streak?.lastDay.toIso8601String().substring(0, 10),
        'p_alive_until': streak?.until.toUtc().toIso8601String(),
      },
    ),
  );

  static Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      debugPrint('Leaderboard failed: $e');
      throw SupabaseAuthService.failureFor(e);
    }
  }
}
