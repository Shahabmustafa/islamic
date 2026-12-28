import 'package:flutter/foundation.dart';

import '../prayer_streak.dart';
import '../settings.dart';

/// One user on the list. Nothing else about them ever reaches the phone.
@immutable
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.place,
    required this.name,
    required this.days,
    this.isMe = false,
  });

  /// Equal streaks share a place. Null for a user without a streak.
  final int? place;
  final String name;
  final int days;
  final bool isMe;
}

/// The longest prayer streaks of all users who joined.
///
/// Every method but [publishQuietly] throws an AuthFailure when it fails.
abstract class Leaderboard {
  static const maxName = 20;

  /// The first 100, longest first. The user's own entry comes last when it is
  /// not among them, and is missing when they have not joined.
  Future<List<LeaderboardEntry>> load();

  /// Puts the user on the list, or changes their name.
  Future<void> join(String name);
  Future<void> leave();

  /// Tells the server which day the streak ends with. It counts the days itself
  /// from the synced prayers, and ignores users who have not joined.
  Future<void> publish(({DateTime lastDay, DateTime until})? streak);

  /// [publish] in the background, where the next sync makes up for a failure.
  Future<void> publishQuietly(AppSettings s, DateTime now) async {
    try {
      await publish(listedStreak(s, now));
    } catch (e) {
      debugPrint('Streak not published: $e');
    }
  }

  static final _refused = RegExp(
    r'[\p{Cc}@/:<>\u200E\u200F\u202A-\u202E\u2066-\u2069]|\.[a-z]{2}|[0-9]{7}',
    unicode: true,
  );
  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// The name as it will be shown, or null when it cannot be used. The server
  /// has the same rules.
  static String? cleanName(String input) {
    final name = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    final length = name.runes.length;
    return length >= 2 &&
            length <= maxName &&
            _letter.hasMatch(name) &&
            !_refused.hasMatch(name)
        ? name
        : null;
  }
}
