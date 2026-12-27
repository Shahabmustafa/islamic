import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/audio_controller.dart';
import 'core/l10n.dart';
import 'core/notification_service.dart';
import 'core/qaza_log.dart';
import 'core/quran_repo.dart';
import 'core/quran_texts.dart';
import 'core/recitation_downloads.dart';
import 'core/settings.dart';
import 'core/widget_service.dart';
import 'core/location_service.dart';
import 'core/ui/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.testing_project.recitation',
    androidNotificationChannelName: 'Quran recitation',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/$notificationIcon',
  );
  final prefs = await SharedPreferences.getInstance();
  final repo = await QuranRepo.load();
  await NotificationService.instance.init();
  runApp(NoorApp(prefs: prefs, repo: repo));
}

class NoorApp extends StatefulWidget {
  const NoorApp({super.key, required this.prefs, required this.repo});

  final SharedPreferences prefs;
  final QuranRepo repo;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

class _NoorAppState extends State<NoorApp> with WidgetsBindingObserver {
  late final AppSettings _settings = AppSettings(widget.prefs);

  void _sync() {
    NotificationService.instance.sync(_settings);
    WidgetService.sync(_settings);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.onScheduleChanged = _sync;
    nameCurrentPlace(_settings);
    _sync(); // renews the saved prayer alerts on every launch
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when coming back (new day, new last-read position, new timezone).
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repo;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider(create: (_) => QazaLog(widget.prefs)),
        ChangeNotifierProvider(create: (_) => RecitationDownloads()),
        ChangeNotifierProvider(
          create: (c) => QuranAudio(c.read<RecitationDownloads>()),
        ),
        ChangeNotifierProvider(create: (_) => QuranTexts(repo)),
        Provider.value(value: repo),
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
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: s.onboarded ? const AppShell() : const OnboardingScreen(),
        ),
      ),
    );
  }
}
