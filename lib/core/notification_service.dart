import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'l10n.dart';
import 'prayer_service.dart';
import 'settings.dart';

/// Schedules prayer-time and Quran-reading reminders with the OS alarm
/// scheduler, so they fire even when the app is in the background or killed
/// (and, on Android, after a reboot).
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static const _prayerChannel = AndroidNotificationDetails(
    'prayer_times',
    'Prayer times',
    channelDescription: 'Alerts at the start of each prayer',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
  );
  static const _quranChannel = AndroidNotificationDetails(
    'quran_reminder',
    'Quran reading reminder',
    channelDescription: 'Your daily Quran reading reminder',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
  );
  static const _ios = DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentSound: true,
  );

  /// Prayer alerts are scheduled this many days ahead and refreshed whenever
  /// the app opens. 7 days x 5 prayers = 35, under iOS's 64-pending limit.
  static const _daysAhead = 7;
  static const _quranId = 1;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> init() async {
    if (!_supported || _ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// Asks the user for notification (and exact-alarm) permission.
  /// Returns true when notifications are allowed.
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    await init();
    if (Platform.isAndroid) {
      final a = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await a?.requestNotificationsPermission() ?? false;
      if (ok && !(await a?.canScheduleExactNotifications() ?? true)) {
        await a?.requestExactAlarmsPermission();
      }
      return ok;
    }
    final i = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    return await i?.requestPermissions(alert: true, badge: false, sound: true) ??
        false;
  }

  Future<AndroidScheduleMode> _mode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.exactAllowWhileIdle;
    final a = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final exact = await a?.canScheduleExactNotifications() ?? false;
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Rebuilds every pending notification from the saved settings. Call on app
  /// start, on resume, and whenever a notification setting changes.
  ///
  /// Runs one at a time: with two at once, the older one could re-add alerts
  /// that the newer one had just cancelled.
  Future<void> sync(AppSettings s) =>
      _queue = _queue.then((_) => _sync(s)).catchError((Object e) {
        debugPrint('Notification sync failed: $e');
      });

  Future<void> _queue = Future.value();

  Future<void> _sync(AppSettings s) async {
    if (!_supported) return;
    await init();
    await _plugin.cancelAll();
    if (!s.prayerAlerts && !s.quranReminder) return;
    final mode = await _mode();
    final now = DateTime.now();

    if (s.prayerAlerts) {
      for (var d = 0; d < _daysAhead; d++) {
        final day = computePrayerDay(s, now.add(Duration(days: d)));
        for (var i = 0; i < day.fard.length; i++) {
          final e = day.fard[i];
          if (!s.alertPrayers.contains(e.key)) continue;
          if (!e.instant.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id: 100 + d * 10 + i,
            title: tr("It's time for ${e.name}"),
            body: '${L10n.isUr ? e.name : e.urdu} · ${s.location.name}',
            scheduledDate: tz.TZDateTime.from(e.instant, tz.UTC),
            notificationDetails: const NotificationDetails(
              android: _prayerChannel,
              iOS: _ios,
            ),
            androidScheduleMode: mode,
          );
        }
      }
    }

    if (s.quranReminder) {
      final local = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(
        tz.local,
        local.year,
        local.month,
        local.day,
        s.quranHour,
        s.quranMinute,
      );
      if (!at.isAfter(local)) at = at.add(const Duration(days: 1));
      final resume = s.lastSurah == null
          ? tr('Read a few ayahs of the Quran today.')
          : tr('Continue from Surah ${s.lastSurah}, ayah ${s.lastAyah ?? 1}.');
      await _plugin.zonedSchedule(
        id: _quranId,
        title: tr('Time for your Quran reading'),
        body: resume,
        scheduledDate: at,
        notificationDetails: const NotificationDetails(
          android: _quranChannel,
          iOS: _ios,
        ),
        androidScheduleMode: mode,
        // Repeats daily by itself, even if the app is not opened again.
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}
