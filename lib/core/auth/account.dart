import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_service.dart';

/// Features that ask for a login. Quran, prayer times, Qibla and duas never do.
enum LoginFeature {
  beads('Log in to change the beads'),
  masjid('Log in to find masajid near you'),
  azanVoice('Log in to change the voice'),
  reciter('Log in to change the reciter'),
  tasbihTarget('Log in to change the target'),
  myEvents('Log in to add your own event'),
  leaderboard('Log in to see the leaderboard');

  const LoginFeature(this.reason);

  /// Title of the login screen when this feature opened it.
  final String reason;
}

/// The login state for the whole app.
class Account extends ChangeNotifier {
  /// A null [service] means that login is not set up; nothing asks for it then.
  Account(this.service) : _user = service?.user {
    _changes = service?.changes.listen((u) {
      if (u == _user) return;
      _user = u;
      notifyListeners();
    });
  }

  final AuthService? service;
  late final StreamSubscription<AuthUser?>? _changes;
  AuthUser? _user;
  bool _skipped = false;

  bool get enabled => service != null;
  bool get loggedIn => _user != null;
  AuthUser? get user => _user;

  /// Apple rejects apps that demand a login for features that work without an
  /// account (guideline 5.1.1(v)), so iPhone users can say "Not now".
  bool get canSkip => defaultTargetPlatform == TargetPlatform.iOS;

  /// True when a [LoginFeature] can be used right now.
  bool get unlocked => !enabled || loggedIn || (canSkip && _skipped);

  /// "Not now". Lasts until the app is started again.
  void skip() {
    _skipped = true;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }
}
