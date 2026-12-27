import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/audio_controller.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/quran_repo.dart';
import 'package:testing_project/core/recitation_downloads.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/core/ui/app_theme.dart';
import 'package:testing_project/data/reciters.dart';

/// Real fonts, so that measured widths match a phone.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        File(f).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  final sdk =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  await load('Roboto', [
    '$sdk/Roboto-Regular.ttf',
    '$sdk/Roboto-Medium.ttf',
    '$sdk/Roboto-Bold.ttf',
  ]);
  await load('MaterialIcons', ['$sdk/MaterialIcons-Regular.otf']);
  await load('Amiri', [
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ]);
  await load('NotoNastaliq', ['assets/fonts/NotoNastaliqUrdu.ttf']);
}

QuranRepo loadRepo() =>
    QuranRepo(parseQuran(File('assets/data/quran.json').readAsStringSync()));

/// A recitation that is "playing" without touching the audio plugin.
class FakeAudio extends QuranAudio {
  FakeAudio([Surah? s]) {
    surah = s;
    reciter = s == null ? null : reciters[4];
    ayahIndex = s == null ? null : 1;
    playing = s != null;
  }
}

/// Downloads in a fixed state, without files or network.
class FakeDownloads extends RecitationDownloads {
  FakeDownloads([this.fixed = DownloadStatus.none])
    : super(
        client: MockClient((_) async => http.Response('', 404)),
        root: () async => throw const FileSystemException('No files in tests'),
      );
  final DownloadStatus fixed;

  @override
  DownloadStatus status(Reciter r, Surah s) => fixed;
}

/// Answers every request with [body] and records the request bodies.
class FakeOverpass {
  FakeOverpass(this.body);
  String body;
  final List<String> requests = [];

  late final http.Client client = MockClient((r) async {
    requests.add(r.bodyFields['data']!);
    return http.Response(body, 200, headers: {'content-type': 'text/plain; charset=utf-8'});
  });
}

Future<AppSettings> makeSettings([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return AppSettings(await SharedPreferences.getInstance());
}

Widget app(
  Widget home, {
  required AppSettings settings,
  required QuranRepo repo,
  QuranAudio? audio,
  RecitationDownloads? downloads,
  double textScale = 1,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: settings),
    ChangeNotifierProvider<QuranAudio>(create: (_) => audio ?? FakeAudio()),
    ChangeNotifierProvider<RecitationDownloads>(
      create: (_) => downloads ?? FakeDownloads(),
    ),
    Provider.value(value: repo),
  ],
  child: Consumer<AppSettings>(
    builder: (_, s, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: s.themeMode,
      locale: s.lang.locale,
      supportedLocales: [for (final l in AppLang.values) l.locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  ),
);

/// Answers the plugins that screens call while a widget test runs.
void mockPlugins({double? heading = 100}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => Directory.systemTemp.path,
  );
  messenger.setMockStreamHandler(
    const EventChannel('hemanthraj/flutter_compass'),
    MockStreamHandler.inline(
      onListen: (_, sink) => sink.success([heading, 0.0, 15.0]),
    ),
  );
}

void setScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}
