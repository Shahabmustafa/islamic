import 'package:flutter/services.dart';

import '../data/takbir_voices.dart';

/// Plays the recordings of the prayer alerts inside the app, from the same
/// files the alerts use. Run by TakbirPreview.kt and AppDelegate.swift, because
/// just_audio_background allows only the one player that recites the Quran.
class TakbirPreview {
  TakbirPreview._();

  static const _channel = MethodChannel('noor/takbir_preview');

  /// Completes when [voice] has ended, was stopped or gave way to another one.
  /// Throws when it cannot be played.
  static Future<void> play(TakbirVoice voice) =>
      _channel.invokeMethod<void>('play', voice.file);

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Nothing can be playing on a platform without the player.
    }
  }
}
