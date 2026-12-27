import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/notification_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Saves a notification switch with [set]. Turning it on asks for permission
/// first; when that is refused the switch stays off and a message says why.
Future<void> toggleNotification(
  BuildContext context,
  bool on,
  void Function(bool) set, {
  bool exact = true,
}) async {
  if (on) {
    final ok = await NotificationService.instance.requestPermission(
      exact: exact,
    );
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are blocked. Allow them in system settings.',
            ),
          ),
        );
      }
      return;
    }
  }
  set(on);
}

/// The switch for Islamic day alerts, shown in Settings and under the events
/// of the Hijri calendar.
class EventAlertsRow extends StatelessWidget {
  const EventAlertsRow({
    super.key,
    this.icon,
    this.horizontalPadding = Gap.lg,
  });

  final String? icon;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    // A few minutes either way do not matter here, so no exact-alarm request.
    void toggle(bool on) =>
        toggleNotification(context, on, s.setEventAlerts, exact: false);
    return MergeSemantics(
      child: AppRow(
        icon: icon,
        horizontalPadding: horizontalPadding,
        title: 'Islamic day alerts',
        subtitle: 'Notify on the day itself, such as Eid or the first of Ramadan',
        trailing: Switch(value: s.eventAlerts, onChanged: toggle),
        onTap: () => toggle(!s.eventAlerts),
      ),
    );
  }
}
