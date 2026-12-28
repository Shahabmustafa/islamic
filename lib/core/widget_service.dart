import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'l10n.dart';
import 'prayer_service.dart';
import 'prayer_streak.dart';
import 'settings.dart';
import 'format.dart';

/// Feeds the home-screen prayer-times widget.
///
/// The widget itself is native (see android/.../PrayerWidgetProvider.kt). We hand it the next
/// seven days of prayer times, already translated and formatted, so it can show the next prayer
/// and a live countdown without the app running.
class WidgetService {
  WidgetService._();

  static const androidProvider =
      'com.noorvia.app.PrayerWidgetProvider';
  static const iosWidget = 'PrayerWidget';
  static const appGroup = 'group.com.noorvia.app';
  static const _days = 7;

  static bool get supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// One line per fard prayer: `dayIndex|name|time|epochMillis`.
  @visibleForTesting
  static String encode(AppSettings s, DateTime now) {
    final lines = <String>[];
    for (var d = 0; d < _days; d++) {
      final day = computePrayerDay(s, now.add(Duration(days: d)));
      for (final e in day.fard) {
        final time = fmtTime(e.wall).replaceAll('\u200E', '');
        lines.add('$d|${tr(e.name)}|$time|${e.instant.millisecondsSinceEpoch}');
      }
    }
    return lines.join('\n');
  }

  static Future<void> sync(AppSettings s) async {
    if (!supported) return;
    try {
      if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroup);
      await HomeWidget.saveWidgetData<String>(
        'entries',
        encode(s, DateTime.now()),
      );
      // Android only: the streak line and when it changes.
      await HomeWidget.saveWidgetData<String>(
        'streak',
        encodeStreak(s, DateTime.now()),
      );
      await HomeWidget.saveWidgetData<String>('place', s.location.name);
      await HomeWidget.saveWidgetData<String>(
        'label_next',
        trUpper('NEXT PRAYER'),
      );
      // Android only: the text around the live countdown, and the reading direction.
      await HomeWidget.saveWidgetData<String>(
        'countdown_format',
        tr('in %s'),
      );
      await HomeWidget.saveWidgetData<String>('rtl', L10n.lang.isRtl ? '1' : '0');
      await HomeWidget.saveWidgetData<String>(
        'label_open',
        tr('Open the app to load prayer times'),
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: androidProvider,
        iOSName: iosWidget,
      );
    } catch (e) {
      // No widget host / plugin on this platform: the widget is optional.
      debugPrint('Widget sync skipped: $e');
    }
  }

  /// Asks the launcher to pin the widget (Android 8+). Returns false if the launcher can't do that.
  static Future<bool> requestPin() async {
    if (!supported || !Platform.isAndroid) return false;
    try {
      if (!(await HomeWidget.isRequestPinWidgetSupported() ?? false)) {
        return false;
      }
      await HomeWidget.requestPinWidget(qualifiedAndroidName: androidProvider);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> canPin() async {
    if (!supported || !Platform.isAndroid) return false;
    try {
      return await HomeWidget.isRequestPinWidgetSupported() ?? false;
    } catch (_) {
      return false;
    }
  }
}
