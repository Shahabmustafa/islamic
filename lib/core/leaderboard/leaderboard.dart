import 'package:flutter/foundation.dart';

import '../prayer_streak.dart';
import '../settings.dart';

/// One user on the list.
@immutable
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.profileId,
    required this.place,
    required this.name,
    required this.days,
    this.prayers,
    this.isMe = false,
  });

  /// Opens the [UserProfile]. Not the id of the account.
  final String profileId;

  /// Equal streaks share a place. Null for a user without a streak.
  final int? place;
  final String name;
  final int days;

  /// All prayers ever marked. Null when another user keeps the total private.
  final int? prayers;
  final bool isMe;
}

/// What a user shows of themselves: totals, never which prayer was marked when.
@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.place,
    required this.days,
    required this.totals,
    required this.sharesTotals,
    this.isMe = false,
  });

  final String name;

  /// Null without a streak.
  final int? place;
  final int days;

  /// Null when another user keeps them private. The user's own are always there.
  final ProfileTotals? totals;
  final bool sharesTotals;
  final bool isMe;
}

typedef ProfileTotals = ({int prayers, int fullDays, int longest});

/// The longest prayer streaks of all users who joined, and their profiles.
///
/// Every method but [publishQuietly] throws an AuthFailure when it fails.
abstract class Leaderboard {
  static const maxName = 20;

  /// The first 100, longest first. The user's own entry comes last when it is
  /// not among them, and is missing when they have not joined.
  Future<List<LeaderboardEntry>> load();

  /// The profile of an entry, or the user's own without an id. Null when it is
  /// not there: the user left the list, or has not joined it.
  Future<UserProfile?> loadProfile([String? id]);

  /// Puts the user on the list, or changes their profile.
  Future<void> saveProfile(String name, {required bool sharesTotals});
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
