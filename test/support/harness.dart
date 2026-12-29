import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:noorvia/core/audio_controller.dart';
import 'package:noorvia/core/auth/account.dart';
import 'package:noorvia/core/auth/auth_service.dart';
import 'package:noorvia/core/hadith_repo.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/l10n_delegates.dart';
import 'package:noorvia/core/leaderboard/leaderboard.dart';
import 'package:noorvia/core/qaza_log.dart';
import 'package:noorvia/core/quran_repo.dart';
import 'package:noorvia/core/quran_texts.dart';
import 'package:noorvia/core/recitation_downloads.dart';
import 'package:noorvia/core/settings.dart';
import 'package:noorvia/core/sync/account_sync.dart';
import 'package:noorvia/core/sync/sync_data.dart';
import 'package:noorvia/core/ui/app_theme.dart';
import 'package:noorvia/data/reciters.dart';

/// Loads exactly the fonts that ship with the app, so that a font missing from
/// pubspec.yaml shows up here the same way it does on a phone.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List) {
      loader.addFont(rootBundle.load((font as Map)['asset'] as String));
    }
    await loader.load();
  }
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

/// QuranEnc.com without network. Every ayah gets [body] as its text, or the
/// request fails when [body] is null. Nothing is saved.
class FakeTexts extends QuranTexts {
  FakeTexts(super.repo, {String? body, String? notes})
    : super(
        root: () async => throw const FileSystemException('No files in tests'),
        client: MockClient((r) async {
          if (body == null) return http.Response('', 503);
          final surah = int.tryParse(r.url.pathSegments.last);
          if (surah == null) return http.Response('', 404);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'result': [
                  for (final a in repo.surah(surah).ayahs)
                    {
                      'sura': '$surah',
                      'aya': '${a.number}',
                      'translation': body,
                      'footnotes': notes,
                    },
                ],
              }),
            ),
            200,
          );
        }),
      );
}

/// Answers every request with [body] and records the request bodies.
class FakeOverpass {
  FakeOverpass(this.body);
  String body;
  final List<String> requests = [];

  late final http.Client client = MockClient((r) async {
    requests.add(r.bodyFields['data']!);
    return http.Response(
      body,
      200,
      headers: {'content-type': 'text/plain; charset=utf-8'},
    );
  });
}

Future<AppSettings> makeSettings([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  emptyQaza = QazaLog(prefs);
  _prefs = prefs;
  return AppSettings(prefs);
}

late SharedPreferences _prefs;

/// A login service that lives in memory. [fail] makes the next call fail.
class FakeAuth implements AuthService {
  FakeAuth({AuthUser? user}) : _user = user;

  static const ali = AuthUser(id: 'ali', email: 'ali@example.com');
  static const sara = AuthUser(id: 'sara', email: 'sara@example.com');

  final _changes = StreamController<AuthUser?>.broadcast(sync: true);
  final List<String> calls = [];
  AuthFailure? fail;
  bool confirmsEmail = true;
  AuthUser? _user;

  void become(AuthUser? u) {
    _user = u;
    _changes.add(u);
  }

  Future<void> _call(String name) async {
    calls.add(name);
    if (fail case final f?) {
      fail = null;
      throw f;
    }
  }

  @override
  AuthUser? get user => _user;
  @override
  Stream<AuthUser?> get changes => _changes.stream;
  @override
  bool hasGoogle = true;
  @override
  bool hasApple = false;

  @override
  Future<void> logInWithGoogle() async {
    await _call('google');
    become(ali);
  }

  @override
  Future<void> logInWithApple() async {
    await _call('apple');
    become(ali);
  }

  @override
  Future<void> logIn(String email, String password) async {
    await _call('logIn $email $password');
    become(AuthUser(id: 'ali', email: email));
  }

  @override
  Future<bool> signUp(String email, String password) async {
    await _call('signUp $email $password');
    if (!confirmsEmail) become(AuthUser(id: 'ali', email: email));
    return confirmsEmail;
  }

  @override
  Future<void> confirmEmail(String email, String code) async {
    await _call('confirm $email $code');
    become(AuthUser(id: 'ali', email: email));
  }

  @override
  Future<void> resendCode(String email) => _call('resend $email');
  @override
  Future<void> sendResetCode(String email) => _call('forgot $email');

  @override
  Future<void> resetPassword(String email, String code, String password) async {
    await _call('reset $email $code $password');
    become(AuthUser(id: 'ali', email: email));
  }

  @override
  Future<void> logOut() async {
    await _call('logOut');
    become(null);
  }

  @override
  Future<void> deleteAccount() async {
    await _call('delete');
    become(null);
  }
}

/// The tables of the accounts, in memory. Values go through JSON like the real
/// ones do.
class FakeRemote implements RemoteData {
  final Map<String, Map<SyncTable, Rows>> users = {};
  int pulls = 0;
  int pushes = 0;

  /// Runs while an answer is on its way.
  void Function()? duringPull;
  bool offline = false;

  /// Fails after saving this many tables.
  int? breakAfter;

  @override
  Future<SyncData> pull(String userId) async {
    pulls++;
    await Future<void>.delayed(Duration.zero);
    duringPull?.call();
    if (offline) throw const SocketException('offline');
    return SyncData.fromJson(
      jsonDecode(jsonEncode(SyncData(users[userId] ?? {}).toJson())),
    );
  }

  @override
  Future<void> push(
    String userId,
    SyncTable table, {
    required Rows upserts,
    required List<String> deletes,
  }) async {
    pushes++;
    final rows = (users[userId] ??= {})[table] ??= {};
    rows.addAll(upserts);
    deletes.forEach(rows.remove);
    if (breakAfter case final n?) {
      breakAfter = n - 1;
      if (n <= 1) {
        breakAfter = null;
        throw const SocketException('lost');
      }
    }
  }
}

/// Nothing counted. Tests that change the counts pass their own log.
late QazaLog emptyQaza;

Widget app(
  Widget home, {
  required AppSettings settings,
  required QuranRepo repo,
  QuranAudio? audio,
  RecitationDownloads? downloads,
  QazaLog? qaza,
  QuranTexts? texts,
  AuthService? auth,
  RemoteData? remote,
  Leaderboard? leaderboard,
  HadithRepo? hadiths,
  double textScale = 1,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: settings),
    ChangeNotifierProvider.value(value: qaza ?? emptyQaza),
    ChangeNotifierProvider<QuranAudio>(create: (_) => audio ?? FakeAudio()),
    ChangeNotifierProvider<RecitationDownloads>(
      create: (_) => downloads ?? FakeDownloads(),
    ),
    ChangeNotifierProvider<QuranTexts>(create: (_) => texts ?? FakeTexts(repo)),
    Provider.value(value: repo),
    Provider.value(value: hadiths ?? HadithRepo()),
    Provider<Leaderboard?>.value(value: leaderboard),
    ChangeNotifierProvider(create: (_) => Account(auth)),
    ChangeNotifierProvider(
      create: (c) => AccountSync(
        prefs: _prefs,
        account: c.read<Account>(),
        remote: remote ?? FakeRemote(),
        onApplied: settings.reload,
      ),
    ),
  ],
  child: Consumer<AppSettings>(
    builder: (_, s, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: s.themeMode,
      locale: s.lang.locale,
      supportedLocales: [for (final l in AppLang.values) l.locale],
      localizationsDelegates: appLocalizationsDelegates,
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
