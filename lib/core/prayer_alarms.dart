import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/takbir_voices.dart';
import 'l10n.dart';
import 'prayer_service.dart';
import 'settings.dart';

/// One prayer alert, before it is handed to the OS.
class PrayerAlert {
  const PrayerAlert({
    required this.prayer,
    required this.title,
    required this.body,
    required this.voice,
  });

  final PrayerEntry prayer;
  final String title;
  final String body;

  /// The recording it plays, or null when the prayer is muted.
  final TakbirVoice? voice;

  DateTime get at => prayer.instant;
}

/// The alerts of the next [days] days, in order. Times come from
/// [computePrayerDay], so they follow the location, method and adjustments.
List<PrayerAlert> prayerAlertsFor(AppSettings s, DateTime now, int days) {
  final out = <PrayerAlert>[];
  // Starts yesterday: a chosen city can be a calendar day behind the phone.
  for (var d = -1; d < days; d++) {
    final day = computePrayerDay(s, DateTime(now.year, now.month, now.day + d));
    for (final e in day.fard) {
      if (!s.alertPrayers.contains(e.key) || !e.instant.isAfter(now)) continue;
      out.add(
        PrayerAlert(
          prayer: e,
          title: tr("It's time for ${e.name}"),
          body: [
            // The name in the other language, for the two that have one.
            if (L10n.isUr) e.name,
            if (L10n.lang == AppLang.en) e.urdu,
            s.location.name,
          ].join(' · '),
          voice: s.mutedPrayers.contains(e.key) ? null : s.voiceFor(e.key),
        ),
      );
    }
  }
  return out;
}

/// What on this phone can stop, mute or delay a prayer alert.
class AlertStatus {
  const AlertStatus({
    this.notifications = true,
    this.channel = true,
    this.volume = true,
    this.exact = true,
    this.battery = true,
    this.manufacturer = '',
    this.queued = true,
  });

  factory AlertStatus.fromMap(Map<Object?, Object?> m) => AlertStatus(
    notifications: m['notifications'] == true,
    channel: m['channel'] == true,
    volume: m['volume'] == true,
    exact: m['exact'] == true,
    battery: m['battery'] == true,
    manufacturer: m['manufacturer'] as String? ?? '',
    queued: m['nextAt'] != null,
  );

  /// Notifications are allowed for the app.
  final bool notifications;

  /// The prayer alerts themselves are on and have their sound.
  final bool channel;

  /// The phone's notification volume is above zero.
  final bool volume;

  /// Alarms may fire at the exact minute.
  final bool exact;

  /// Battery saving leaves the app alone.
  final bool battery;
  final String manufacturer;

  /// The phone holds at least one coming alert.
  final bool queued;

  bool get blocked => !notifications || !channel;

  /// Serious enough to tell the user without being asked.
  bool get needsAttention => blocked || !exact;
}

/// Prayer alerts on Android, run by android/.../PrayerAlarms.kt.
///
/// The native side keeps [daysSaved] days of alerts and queues them by itself,
/// so they go on for a year without the app being opened.
class PrayerAlarms {
  PrayerAlarms._();

  static const _channel = MethodChannel('noor/prayer_alarms');
  static const daysSaved = 365;

  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// One line per alert: `epochMillis,voice|title|body`, where the voice is a
  /// file in res/raw or `mute`.
  @visibleForTesting
  static String encode(List<PrayerAlert> alerts) {
    String clean(String s) => s.replaceAll(RegExp(r'[|\r\n]'), ' ');
    return [
      for (final a in alerts)
        '${a.at.millisecondsSinceEpoch},${a.voice?.file ?? 'mute'}|${clean(a.title)}|${clean(a.body)}',
    ].join('\n');
  }

  /// Replaces every saved alert. An empty list turns them off.
  ///
  /// Android can start the app without its screen, for example when Bluetooth
  /// looks for media players after a reboot. The channel does not exist then,
  /// and nothing is lost: the phone keeps the alerts it has.
  static Future<void> save(List<PrayerAlert> alerts) async {
    try {
      await _channel.invokeMethod<void>('save', encode(alerts));
    } on MissingPluginException {
      debugPrint('No screen: the saved prayer alerts stay as they are.');
    }
  }

  /// Chooses the recording of the test alert, and of alerts that name none.
  static Future<void> setVoice(TakbirVoice voice) async {
    try {
      await _channel.invokeMethod<void>('voice', voice.file);
    } on MissingPluginException {
      // As in [save]: the phone keeps the voice it has.
    }
  }

  static Future<AlertStatus> status() async => AlertStatus.fromMap(
    await _channel.invokeMethod<Map<Object?, Object?>>('status') ?? const {},
  );

  static Future<void> test(Duration delay, String title, String body) =>
      _channel.invokeMethod('test', {
        'delayMs': delay.inMilliseconds,
        'title': title,
        'body': body,
      });

  /// Opens a system page: `notifications`, `exact`, `sound` or `app`.
  static Future<void> openSettings(String page) =>
      _channel.invokeMethod('openSettings', page);
}
