import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/audio_controller.dart';
import 'core/auth/account.dart';
import 'core/auth/supabase_auth_service.dart';
import 'core/hadith_repo.dart';
import 'core/l10n.dart';
import 'core/l10n_delegates.dart';
import 'core/notification_service.dart';
import 'core/qaza_log.dart';
import 'core/quran_repo.dart';
import 'core/quran_texts.dart';
import 'core/recitation_downloads.dart';
import 'core/settings.dart';
import 'core/sync/account_sync.dart';
import 'core/sync/supabase_remote_data.dart';
import 'core/widget_service.dart';
import 'core/leaderboard/leaderboard.dart';
import 'core/leaderboard/supabase_leaderboard.dart';
import 'core/location_service.dart';
import 'core/ui/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell.dart';

Future<void> main() async {
  // The messages for developers stay out of the log of a released app.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.noorvia.app.recitation',
    androidNotificationChannelName: 'Quran recitation',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/$notificationIcon',
  );
  final prefs = await SharedPreferences.getInstance();
  final repo = await QuranRepo.load();
  await NotificationService.instance.init();
  final auth = await SupabaseAuthService.start();
  runApp(NoorApp(prefs: prefs, repo: repo, auth: auth));
}

class NoorApp extends StatefulWidget {
  const NoorApp({super.key, required this.prefs, required this.repo, this.auth});

  final SharedPreferences prefs;
  final QuranRepo repo;

  /// null while login is not set up.
  final SupabaseAuthService? auth;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

class _NoorAppState extends State<NoorApp> with WidgetsBindingObserver {
  late final AppSettings _settings = AppSettings(widget.prefs);
  late final QazaLog _qaza = QazaLog(widget.prefs);
  late final Account _account = Account(widget.auth);
  late final AccountSync _accountSync = AccountSync(
    prefs: widget.prefs,
    account: _account,
    remote: switch (widget.auth) {
      final auth? => SupabaseRemoteData(auth.client),
      null => null,
    },
    onApplied: () {
      _settings.reload();
      _qaza.reload();
    },
    onSynced: () => _leaderboard?.publishQuietly(_settings, DateTime.now()),
  );
  late final Leaderboard? _leaderboard = switch (widget.auth) {
    final auth? => SupabaseLeaderboard(auth.client),
    null => null,
  };

  void _sync() {
    NotificationService.instance.sync(_settings);
    WidgetService.sync(_settings);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.onScheduleChanged = _sync;
    _settings.onPrayedChanged = () => WidgetService.sync(_settings);
    nameCurrentPlace(_settings);
    _sync(); // renews the saved prayer alerts on every launch
    _accountSync.syncIfNeeded();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when coming back (new day, new last-read position, new timezone).
    if (state == AppLifecycleState.resumed) _sync();
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      _accountSync.syncIfNeeded();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _accountSync.dispose();
    _account.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repo;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider.value(value: _qaza),
        ChangeNotifierProvider.value(value: _account),
        ChangeNotifierProvider.value(value: _accountSync),
        ChangeNotifierProvider(create: (_) => RecitationDownloads()),
        ChangeNotifierProvider(
          create: (c) => QuranAudio(c.read<RecitationDownloads>()),
        ),
        ChangeNotifierProvider(create: (_) => QuranTexts(repo)),
        Provider.value(value: repo),
        Provider(create: (_) => HadithRepo()),
        Provider.value(value: _leaderboard),
      ],
      child: Consumer<AppSettings>(
        builder: (context, s, _) => MaterialApp(
          title: 'Noorvia – Islamic Companion',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: s.themeMode,
          locale: s.lang.locale,
          supportedLocales: [for (final l in AppLang.values) l.locale],
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.systemBars(Theme.of(context).brightness),
            child: child!,
          ),
          home: s.onboarded ? const AppShell() : const OnboardingScreen(),
        ),
      ),
    );
  }
}
