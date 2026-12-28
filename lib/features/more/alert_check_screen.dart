import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/notification_service.dart';
import '../../core/prayer_alarms.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

void _open(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const AlertCheckScreen()));

String _problem(AlertStatus s) =>
    s.blocked ? 'Prayer alerts are blocked' : 'Prayer alerts may come late';

/// The way into [AlertCheckScreen] from Settings. Names a problem if there is one.
class AlertCheckRow extends StatelessWidget {
  const AlertCheckRow({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: NotificationService.instance.status,
    builder: (context, status, _) => AppRow(
      icon: AppIcons.verifiedOutlined,
      title: 'Test and check alerts',
      subtitle: status != null && status.needsAttention
          ? _problem(status)
          : 'Hear a test and see what can stop alerts',
      onTap: () => _open(context),
    ),
  );
}

/// Shown on Home only while the phone blocks or delays the alerts.
class AlertProblemNotice extends StatelessWidget {
  const AlertProblemNotice({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: NotificationService.instance.status,
    builder: (context, status, _) => status == null || !status.needsAttention
        ? const SizedBox.shrink()
        : AppRow(
            horizontalPadding: 0,
            title: _problem(status),
            subtitle: 'Tap to see how to fix it',
            onTap: () => _open(context),
          ),
  );
}

/// The steps that keep alerts alive on phones that close apps to save battery.
@visibleForTesting
List<String> batterySteps(String manufacturer) {
  const unrestricted = 'Settings > Apps > Noorvia > Battery: choose Unrestricted';
  return switch (manufacturer.toLowerCase()) {
    'samsung' => const [
      'Settings > Battery > Background usage limits > Never sleeping apps: add Noorvia',
      unrestricted,
    ],
    'xiaomi' || 'redmi' || 'poco' => const [
      'Settings > Apps > Permissions > Background autostart: turn on Noorvia',
      'Settings > Apps > Manage apps > Noorvia > Battery saver: choose No restrictions',
    ],
    'oppo' || 'realme' => const [
      'Settings > Apps > Noorvia > Battery usage: turn on Allow background activity and Allow auto launch',
    ],
    'oneplus' => const [
      "Settings > Battery > Battery optimization > Noorvia: choose Don't optimize",
    ],
    'vivo' || 'iqoo' => const [
      'Settings > Battery > High background power consumption: turn on Noorvia',
    ],
    'huawei' || 'honor' => const [
      'Settings > Battery > App launch > Noorvia: turn off automatic management',
      'On the same page, turn on Auto-launch, Secondary launch and Run in background',
    ],
    // Infinix, Tecno and itel are one company and share their settings.
    'infinix' ||
    'tecno' ||
    'itel' ||
    'infinix mobility limited' ||
    'tecno mobile limited' => const [
      'Settings > App management > Auto-start management: turn on Noorvia',
      'Settings > App management > App list > Noorvia > Battery: choose Unrestricted',
    ],
    _ => const [unrestricted],
  };
}

/// Lets the user hear a test alert, and shows what on this phone can block,
/// mute or delay prayer alerts, with a way to each setting.
class AlertCheckScreen extends StatefulWidget {
  const AlertCheckScreen({super.key});

  @override
  State<AlertCheckScreen> createState() => _AlertCheckScreenState();
}

class _AlertCheckScreenState extends State<AlertCheckScreen>
    with WidgetsBindingObserver {
  final _service = NotificationService.instance;
  bool _failed = false;

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system settings: show the new state at once.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    var failed = false;
    try {
      await _service.refreshStatus();
    } catch (e) {
      debugPrint('Alert check failed: $e');
      failed = true;
    }
    if (mounted) setState(() => _failed = failed);
  }

  Future<void> _test() async {
    final messenger = ScaffoldMessenger.of(context);
    var message = 'Lock your phone now. The alert comes in 10 seconds.';
    try {
      if (await _service.requestPermission(exact: false)) {
        await _service.testPrayerAlert();
      } else {
        message = 'Notifications are blocked. Allow them in system settings.';
      }
    } catch (e) {
      debugPrint('Test alert failed: $e');
      message = 'The test could not be started. Please try again.';
    }
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const ScreenTitle('Prayer alert check')),
    body: SafeArea(
      top: false,
      child: ValueListenableBuilder(
        valueListenable: _service.status,
        builder: (context, status, _) {
          if (_failed) {
            return StateMessage(
              icon: AppIcons.accessTime,
              title: 'Could not check your phone',
              message: 'Your alerts are not changed. Please try again.',
              primaryLabel: 'Try again',
              onPrimary: _refresh,
            );
          }
          if (status == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _content(context, status);
        },
      ),
    ),
  );

  Widget _content(BuildContext context, AlertStatus status) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final next = prayerAlertsFor(s, DateTime.now(), 2).firstOrNull?.prayer;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
      children: [
        Text(
          next == null || !status.queued
              ? 'No alert is set. Go back and choose at least one prayer.'
              : 'Next alert: ${next.name}, ${fmtTime(next.wall)}',
          style: text.bodyLarge,
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(onPressed: _test, child: const Text('Test azan')),
        const SizedBox(height: Gap.sm),
        Text(
          'Press the button, then lock your phone. The alert comes after 10 seconds.',
          style: text.bodyMedium,
        ),
        if (_android)
          Text(
            'To silence the voice, press the power or volume button.',
            style: text.bodyMedium,
          ),

        const SectionTitle('On this phone'),
        RowGroup(
          children: [
            _check(
              'Notifications',
              ok: status.notifications,
              good: 'Allowed',
              bad: 'Blocked, so no alert can show',
              page: 'notifications',
            ),
            _check(
              'Alert sound',
              ok: status.channel,
              good: 'On',
              bad: 'Turned off for prayer times',
              page: 'notifications',
            ),
            if (_android) ...[
              _check(
                'Notification volume',
                ok: status.volume,
                good: 'On',
                bad: 'Muted, so alerts make no sound',
                page: 'sound',
              ),
              _check(
                'Exact time',
                ok: status.exact,
                good: 'Allowed',
                bad: 'Not allowed, so alerts may come late',
                page: 'exact',
              ),
              _check(
                'Battery use',
                ok: status.battery,
                good: 'Not restricted',
                bad: 'Battery saving may delay or stop alerts',
                page: 'app',
              ),
            ],
          ],
        ),

        const SectionTitle('If alerts still do not come'),
        if (_android) ...[
          for (final step in [
            ...batterySteps(status.manufacturer),
            'Do not press Force stop on Noorvia. It stops every alert until you open the app again.',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Text(step, style: text.bodyLarge),
            ),
          Text(
            'The names can differ a little on your model.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: Gap.md),
          OutlinedButton(
            onPressed: () => PrayerAlarms.openSettings('app'),
            child: const Text('Open app settings'),
          ),
        ] else
          Text(
            'Open Noorvia at least once a week. iPhone does not let an app set more alerts than that.',
            style: text.bodyLarge,
          ),
      ],
    );
  }

  Widget _check(
    String title, {
    required bool ok,
    required String good,
    required String bad,
    required String page,
  }) => AppRow(
    title: title,
    subtitle: ok ? good : bad,
    trailing: ok
        ? Semantics(
            label: context.tr('OK'),
            child: AppIcon(
              AppIcons.checkCircle,
              color: Theme.of(context).colorScheme.primary,
            ),
          )
        // iOS has no page to open from here; the subtitle says what is wrong.
        : _android
        ? OutlinedButton(
            onPressed: () => PrayerAlarms.openSettings(page),
            child: const Text('Fix'),
          )
        : null,
  );
}
