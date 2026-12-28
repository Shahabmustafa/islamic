import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/account.dart';
import 'local_data.dart';
import 'sync_data.dart';

/// The copy of the user's data in their account.
abstract interface class RemoteData {
  Future<SyncData> pull(String userId);

  /// Saves the [upserts] and removes the rows with the keys in [deletes].
  Future<void> push(
    String userId,
    SyncTable table, {
    required Rows upserts,
    required List<String> deletes,
  });
}

/// Keeps the data on the phone and in the account the same.
///
/// The phone stays the main copy: every screen reads and writes there, also
/// without internet or login. This class compares and merges in the background.
class AccountSync extends ChangeNotifier {
  AccountSync({
    required SharedPreferences prefs,
    required Account account,
    required RemoteData? remote,
    required VoidCallback onApplied,
    VoidCallback? onSynced,
    DateTime Function() now = DateTime.now,
  }) : _p = prefs,
       _account = account,
       _remote = remote,
       _onApplied = onApplied,
       _onSynced = onSynced,
       _now = now,
       _local = LocalData(prefs) {
    _userId = account.user?.id;
    account.addListener(_accountChanged);
  }

  static const _stateKey = 'sync_state';

  /// How often to look for changes from other phones.
  static const _interval = Duration(hours: 6);

  final SharedPreferences _p;
  final Account _account;
  final RemoteData? _remote;
  final LocalData _local;
  final DateTime Function() _now;

  /// Called after data from the account was written to the phone, so that
  /// everything that keeps it in memory can read it again.
  final VoidCallback _onApplied;

  /// Called after every sync that worked.
  final VoidCallback? _onSynced;

  String? _userId;
  Future<bool>? _running;
  bool _failed = false;

  bool get busy => _running != null;
  bool get failed => _failed;

  /// When this phone and the account were last the same, or null.
  DateTime? get lastSync {
    final s = _readState();
    return s != null && s.userId == _account.user?.id ? s.at : null;
  }

  void _accountChanged() {
    final id = _account.user?.id;
    if (id == _userId) return;
    _userId = id;
    _failed = false;
    if (id != null) unawaited(sync());
  }

  /// Syncs when something changed here, or when the last sync is long ago.
  /// Called when the app starts, comes back and goes to the background.
  Future<void> syncIfNeeded() async {
    if (_remote == null || !_account.loggedIn) return;
    final s = _readState();
    if (s != null &&
        s.userId == _account.user!.id &&
        s.sending == null &&
        _now().difference(s.at) < _interval &&
        s.base == _local.read()) {
      return;
    }
    await sync();
  }

  /// Returns false when it failed; the next call then picks up the changes.
  Future<bool> sync() {
    if (_running case final running?) return running;
    // The local data is read before the first wait, so a choice made right
    // after logging in counts as a change on this phone.
    final run = _sync();
    _running = run;
    notifyListeners();
    return run.whenComplete(() {
      _running = null;
      notifyListeners();
    });
  }

  Future<bool> _sync() async {
    final remote = _remote;
    final userId = _account.user?.id;
    if (remote == null || userId == null) return false;
    bool sameUser() => _account.user?.id == userId;
    final state = _readState();
    final mine = state != null && state.userId == userId;
    final before = _local.read();
    try {
      final account = _understood(await remote.pull(userId));
      if (!sameUser()) return false;

      // The data on the phone may belong to someone who logged in here before.
      // It is in their account and must not end up in this one.
      // Nothing is sent then: the merge below equals the account.
      final otherUser = state != null && !mine;
      final merged = mergeData(
        base: mine ? _baseFor(state, account) : null,
        local: otherUser ? SyncData.empty : before,
        remote: account,
      );

      if (merged != account) {
        // Remembered in case the answer gets lost on the way back.
        _saveState(
          _State(
            userId: userId,
            base: mine ? state.base : null,
            at: mine ? state.at : DateTime.fromMillisecondsSinceEpoch(0),
            sending: (local: before, merged: merged),
          ),
        );
        for (final t in SyncTable.values) {
          if (!sameUser()) return false;
          final upserts = {
            for (final e in merged[t].entries)
              if (!SyncData.same(e.value, account[t][e.key])) e.key: e.value,
          };
          final deletes = [
            for (final k in account[t].keys)
              if (!merged[t].containsKey(k)) k,
          ];
          if (upserts.isEmpty && deletes.isEmpty) continue;
          await remote.push(userId, t, upserts: upserts, deletes: deletes);
        }
        if (!sameUser()) return false;
      }

      // The user may have changed something while this was running.
      final current = _local.read();
      var result = mergeData(base: before, local: current, remote: merged);
      if (otherUser) result = result.withMissingSettings(current);
      if (result != current) {
        _local.write(result);
        _onApplied();
      }
      _saveState(_State(userId: userId, base: merged, at: _now()));
      _failed = false;
      _onSynced?.call();
      return true;
    } catch (e) {
      debugPrint('Sync failed: $e');
      _failed = true;
      return false;
    }
  }

  static SyncData _understood(SyncData data) => SyncData({
    for (final t in SyncTable.values)
      t: {
        for (final e in data[t].entries)
          if (LocalData.understands(t, e.key, e.value)) e.key: e.value,
      },
  });

  /// What the phone and the account had in common, row by row. Rows of an
  /// interrupted sync that did arrive already contain this phone's changes, so
  /// adding those again would count them twice.
  SyncData? _baseFor(_State s, SyncData account) {
    final sending = s.sending;
    if (sending == null) return s.base;
    final base = s.base;
    if (base == null && sending.merged != account) {
      // The first sync stopped halfway. Taking the higher amount is safe to
      // repeat, so start it again.
      return null;
    }
    return SyncData({
      for (final t in SyncTable.values)
        t: {
          for (final key in {
            ...?base?[t].keys,
            ...sending.local[t].keys,
            ...sending.merged[t].keys,
          })
            if ((SyncData.same(account[t][key], sending.merged[t][key])
                    ? sending.local[t][key]
                    : base?[t][key])
                case final row?)
              key: row,
        },
    });
  }

  /// After the account was deleted. The data on the phone stays, and belongs
  /// to nobody until the next login.
  void forget() {
    _p.remove(_stateKey);
    _failed = false;
    notifyListeners();
  }

  _State? _cached;
  String? _cachedFrom;

  _State? _readState() {
    final saved = _p.getString(_stateKey);
    if (saved == null) return null;
    if (saved == _cachedFrom) return _cached;
    try {
      _cached = _State.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } catch (e) {
      debugPrint('Damaged sync state: $e');
      _cached = null;
    }
    _cachedFrom = saved;
    return _cached;
  }

  void _saveState(_State s) {
    _p.setString(_stateKey, jsonEncode(s.toJson()));
  }

  @override
  void dispose() {
    _account.removeListener(_accountChanged);
    super.dispose();
  }
}

/// Saved on the phone between two syncs.
class _State {
  const _State({
    required this.userId,
    required this.base,
    required this.at,
    this.sending,
  });

  final String userId;

  /// What the phone and the account both had after the last sync; null until
  /// the first one is complete.
  final SyncData? base;
  final DateTime at;

  /// Set while changes are on their way to the account.
  final ({SyncData local, SyncData merged})? sending;

  Object toJson() => {
    'user': userId,
    'at': at.millisecondsSinceEpoch,
    if (base case final b?) 'base': b.toJson(),
    if (sending case final s?) ...{
      'local': s.local.toJson(),
      'merged': s.merged.toJson(),
    },
  };

  factory _State.fromJson(Map<String, Object?> json) => _State(
    userId: json['user']! as String,
    at: DateTime.fromMillisecondsSinceEpoch(json['at']! as int),
    base: json['base'] == null ? null : SyncData.fromJson(json['base']),
    sending: json['merged'] == null
        ? null
        : (
            local: SyncData.fromJson(json['local']),
            merged: SyncData.fromJson(json['merged']),
          ),
  );
}
