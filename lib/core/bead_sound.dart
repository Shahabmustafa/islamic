import 'dart:async';

import 'package:flutter/services.dart';

/// The click of a tasbih bead. Run by BeadSound.kt and AppDelegate.swift:
/// they keep it in memory, so it follows quick taps, and it mixes with a
/// recitation. just_audio_background allows only the player of the Quran.
abstract final class BeadSound {
  static const _channel = MethodChannel('noor/bead_sound');
  static const asset = 'assets/sounds/bead.wav';

  /// Reads the sound, so that the first tap is not late.
  static void prepare() => _send('prepare');

  /// Stays quiet while the phone is on silent or vibrate.
  static void play() => _send('play');

  static void _send(String method) {
    unawaited(
      _channel.invokeMethod<void>(method, asset).catchError((Object _) {
        // Counting goes on without a sound, also where there is no player.
      }),
    );
  }
}
