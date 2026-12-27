import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'l10n.dart';
import 'prayer_alarms.dart';
import 'prayer_service.dart';
import 'settings.dart';

/// A notification for one Islamic day, before it is handed to the OS.
class EventAlert {
  const EventAlert({required this.at, required this.title, required this.body});

  /// Absolute moment at which it fires.
  final tz.TZDateTime at;
  final String title;
  final String body;
}

/// Alerts for the Islamic days of the coming year, using the same dates as the
/// Hijri calendar (including the user's Hijri adjustment).
///
/// A day is announced at 7 in the morning. A night, such as Laylat al-Qadr,
/// is announced at the Maghrib it begins with, on the evening before its date.
List<EventAlert> eventAlertsFor(AppSettings s, tz.TZDateTime now) {
  final out = <EventAlert>[];
  for (final u in upcomingEvents(
    DateTime(now.year, now.month, now.day),
    s.hijriOffset,
    count: islamicEvents.length + 1,
  )) {
    final d = u.date;
    final at = u.event.isNight
        ? tz.TZDateTime.from(
            computePrayerDay(
              s,
              DateTime(d.year, d.month, d.day - 1),
            ).byKey('maghrib').instant,
            now.location,
          )
        : tz.TZDateTime(now.location, d.year, d.month, d.day, 7);
    if (!at.isAfter(now)) continue;
    final h = hijriFor(d, s.hijriOffset);
    out.add(
      EventAlert(
        at: at,
        title: tr('${u.event.name} is ${u.event.isNight ? 'tonight' : 'today'}'),
        body: tr(
          '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH. '
          'Confirm with your local moon sighting.',
        ),
      ),
    );
  }
  return out;
}

/// The logo Android shows in the status bar and on notifications: white on
/// transparent, in `res/drawable`. Android paints a full-colour icon as a block.
const notificationIcon = 'ic_stat_noor';

/// Reminders for the user's own Hijri events, at 7 in the morning of the day.
/// Only the nearest [limit], to stay under the pending limit of iOS.
List<EventAlert> myEventAlertsFor(
  AppSettings s,
  tz.TZDateTime now, {
  int limit = 10,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final out = <EventAlert>[];
  for (final e in s.myEvents.where((e) => e.remind)) {
    // After 7 AM on the day itself, a yearly event moves on to its next year.
    for (final from in [today, tomorrow]) {
      final d = e.nextDate(from, s.hijriOffset);
      final at = tz.TZDateTime(now.location, d.year, d.month, d.day, 7);
      if (!at.isAfter(now)) continue;
      final h = hijriFor(d, s.hijriOffset);
      out.add(
        EventAlert(
          at: at,
          title: e.title, // the user's own words, never translated
          body: tr('${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH'),
        ),
      );
      break;
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(limit).toList();
}

/// Schedules prayer-time, Islamic-day and Quran-reading reminders with the OS alarm
/// scheduler, so they fire even when the app is in the background or killed
/// (and, on Android, after a reboot).
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  /// The voice saying "Allahu Akbar" that plays when a prayer begins:
  /// `res/raw/allahu_akbar.ogg` on Android, `Runner/allahu_akbar.caf` on iOS.
  static const prayerSound = 'allahu_akbar';

  /// Android fixes a channel's sound when the channel is first created, so
  /// changing [prayerSound] needs a new channel id.
  static const _prayerChannelId = 'prayer_times_takbir';

  /// The channel older versions used, with the phone's default sound.
  static const _oldPrayerChannelId = 'prayer_times';

  /// How a prayer alert looks and sounds.
  @visibleForTesting
  static const prayerDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _prayerChannelId,
      'Prayer times',
      channelDescription: 'Says "Allahu Akbar" at the start of each prayer',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      sound: RawResourceAndroidNotificationSound(prayerSound),
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentSound: true,
      sound: '$prayerSound.caf',
    ),
  );
  static const _quranChannel = AndroidNotificationDetails(
    'quran_reminder',
    'Quran reading reminder',
    channelDescription: 'Your daily Quran reading reminder',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
  );
  static const _eventChannel = AndroidNotificationDetails(
    'islamic_events',
    'Islamic days',
    channelDescription: 'Alerts on days such as Ramadan, Eid and Ashura',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
  );
  static const _myEventChannel = AndroidNotificationDetails(
    'my_events',
    'My events',
    channelDescription: 'Reminders for events you added to the Hijri calendar',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
  );
  static const _ios = DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentSound: true,
  );

  /// iOS keeps at most 64 pending notifications and lets no code run to add
  /// more, so it gets the next 44 prayers (8 days with all five on). The other
  /// 20: 8 Islamic days, 10 for the user's own Hijri events, the Quran
  /// reminder and a test. Android has no such limit here: see [PrayerAlarms].
  static const _iosPrayerCount = 44;
  static const _iosDaysAhead = 60;
  static const _quranId = 1;
  static const _testId = 2;
  static const _eventId = 200; // 200, 201, ...; iOS prayers use 100 to 143
  static const _myEventId = 300; // 300, 301, ...

  /// How long after the button a test alert comes: time to lock the phone.
  static const testDelay = Duration(seconds: 10);

  /// What can stop the prayer alerts on this phone. Refreshed by every [sync],
  /// so also whenever the user comes back from the system settings.
  final status = ValueNotifier<AlertStatus?>(null);

  /// When a test alert is due, so that [sync] does not drop it.
  DateTime? _testAt;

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
        android: AndroidInitializationSettings(notificationIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.deleteNotificationChannel(channelId: _oldPrayerChannelId);
    }
    _ready = true;
  }

  /// Asks the user for notification permission and, when [exact] times matter,
  /// for exact alarms.
  /// Returns true when notifications are allowed.
  Future<bool> requestPermission({bool exact = true}) async {
    if (!_supported) return false;
    await init();
    if (Platform.isAndroid) {
      final a = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await a?.requestNotificationsPermission() ?? false;
      if (ok && exact && !(await a?.canScheduleExactNotifications() ?? true)) {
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
    // Only what is pending: an alert on screen may still be sounding.
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    if (PrayerAlarms.supported) {
      await PrayerAlarms.save(
        s.prayerAlerts
            ? prayerAlertsFor(s, now, PrayerAlarms.daysSaved)
            : const [],
      );
    }
    final mode = await _mode();

    if (Platform.isIOS) {
      if (s.prayerAlerts) {
        final alerts = prayerAlertsFor(
          s,
          now,
          _iosDaysAhead,
        ).take(_iosPrayerCount).toList();
        for (var i = 0; i < alerts.length; i++) {
          final last = i == _iosPrayerCount - 1;
          await _plugin.zonedSchedule(
            id: 100 + i,
            title: alerts[i].title,
            // iOS stops here unless the app is opened, so the last one says so.
            body: last
                ? tr('Open Noorvia to keep your prayer alerts on.')
                : alerts[i].body,
            scheduledDate: tz.TZDateTime.from(alerts[i].at, tz.UTC),
            notificationDetails: prayerDetails,
            androidScheduleMode: mode,
          );
        }
      }
      if (_testAt case final at? when at.isAfter(DateTime.now())) {
        await _scheduleIosTest(at);
      }
    }

    if (s.eventAlerts) {
      final alerts = eventAlertsFor(s, tz.TZDateTime.now(tz.local));
      for (var i = 0; i < alerts.length; i++) {
        await _plugin.zonedSchedule(
          id: _eventId + i,
          title: alerts[i].title,
          body: alerts[i].body,
          scheduledDate: alerts[i].at,
          notificationDetails: const NotificationDetails(
            android: _eventChannel,
            iOS: _ios,
          ),
          androidScheduleMode: mode,
        );
      }
    }

    final own = myEventAlertsFor(s, tz.TZDateTime.now(tz.local));
    for (var i = 0; i < own.length; i++) {
      await _plugin.zonedSchedule(
        id: _myEventId + i,
        title: own[i].title,
        body: own[i].body,
        scheduledDate: own[i].at,
        notificationDetails: const NotificationDetails(
          android: _myEventChannel,
          iOS: _ios,
        ),
        androidScheduleMode: mode,
      );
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
    try {
      await refreshStatus();
    } on MissingPluginException {
      // Started without its screen: nobody is there to see the status.
    }
  }

  /// Looks again at the permissions and settings behind [status].
  Future<void> refreshStatus() async {
    if (!_supported) return;
    if (PrayerAlarms.supported) {
      status.value = await PrayerAlarms.status();
      return;
    }
    await init();
    final p = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    status.value = AlertStatus(
      notifications: p?.isEnabled ?? false,
      channel: p?.isSoundEnabled ?? false,
    );
  }

  /// Sends one prayer alert after [testDelay], the same way as a real one.
  Future<void> testPrayerAlert() async {
    if (!_supported) return;
    if (PrayerAlarms.supported) {
      await PrayerAlarms.test(
        testDelay,
        tr('Test prayer alert'),
        tr('Your prayer alerts will come like this.'),
      );
      return;
    }
    await init();
    final at = _testAt = DateTime.now().add(testDelay);
    await _scheduleIosTest(at);
  }

  Future<void> _scheduleIosTest(DateTime at) => _plugin.zonedSchedule(
    id: _testId,
    title: tr('Test prayer alert'),
    body: tr('Your prayer alerts will come like this.'),
    scheduledDate: tz.TZDateTime.from(at, tz.UTC),
    notificationDetails: prayerDetails,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  );
}
