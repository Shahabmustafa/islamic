import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/supabase_auth_service.dart';
import 'leaderboard.dart';

/// The functions of the leaderboard and profile migrations in supabase/migrations.
class SupabaseLeaderboard extends Leaderboard {
  SupabaseLeaderboard(this._client);

  final SupabaseClient _client;

  @override
  Future<List<LeaderboardEntry>> load() => _run(() async {
    final rows = await _client.rpc<List<dynamic>>('get_ranking');
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        LeaderboardEntry(
          profileId: row['profile_id'] as String,
          place: row['place'] as int?,
          name: row['name'] as String,
          days: row['days'] as int,
          prayers: row['prayers'] as int?,
          isMe: row['is_me'] as bool,
        ),
    ];
  });

  @override
  Future<UserProfile?> loadProfile([String? id]) => _run(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'get_profile',
      params: {'p_id': id},
    );
    final row = rows.cast<Map<String, dynamic>>().firstOrNull;
    if (row == null) return null;
    final prayers = row['prayers'] as int?;
    return UserProfile(
      name: row['name'] as String,
      place: row['place'] as int?,
      days: row['days'] as int,
      totals: prayers == null
          ? null
          : (
              prayers: prayers,
              fullDays: row['full_days'] as int,
              longest: row['longest'] as int,
            ),
      sharesTotals: row['shares_totals'] as bool,
      isMe: row['is_me'] as bool,
    );
  });

  @override
  Future<void> saveProfile(String name, {required bool sharesTotals}) => _run(
    () => _client.rpc<void>(
      'save_profile',
      params: {'p_name': name, 'p_shares_totals': sharesTotals},
    ),
  );

  @override
  Future<void> leave() => _run(() => _client.rpc<void>('leave_leaderboard'));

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
