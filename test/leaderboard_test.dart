import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/auth/auth_service.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/leaderboard/leaderboard.dart';
import 'package:noorvia/core/prayer_streak.dart';
import 'package:noorvia/core/settings.dart';
import 'package:noorvia/features/account/login_screen.dart';
import 'package:noorvia/features/home/home_screen.dart';
import 'package:noorvia/features/tools/leaderboard_screen.dart';
import 'package:noorvia/features/tools/profile_screen.dart';
import 'package:noorvia/features/tools/streak_screen.dart';

import 'support/harness.dart';

const all = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
DateTime day(int d) => DateTime(2026, 12, d);
DateTime at(int hour, [int d = 27]) => DateTime(2026, 12, d, hour);

class FakeLeaderboard extends Leaderboard {
  FakeLeaderboard([this.others = const []]);

  /// Name and days, longest first.
  List<(String, int)> others;
  String? myName;
  int myDays = 0;
  bool sharesTotals = false;

  /// What others show of themselves; null keeps it private.
  ProfileTotals? totals = (prayers: 1234, fullDays: 210, longest: 88);
  AuthFailure? fail;
  final published = <({DateTime lastDay, DateTime until})?>[];

  void _check() {
    if (fail case final f?) throw f;
  }

  @override
  Future<List<LeaderboardEntry>> load() async {
    _check();
    final rows = [
      for (final (name, days) in others) (name, days, false),
      if (myName case final name? when myDays > 0) (name, myDays, true),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    int place(int days) => rows.indexWhere((r) => r.$2 == days) + 1;
    return [
      for (final (i, (name, days, isMe)) in rows.indexed)
        if (i < 100 || isMe)
          LeaderboardEntry(
            profileId: isMe ? 'me' : name,
            place: place(days),
            name: name,
            days: days,
            // About four prayers a day; Aisha keeps hers private.
            prayers: name == 'Aisha' ? null : days * 4 + 3,
            isMe: isMe,
          ),
      if (myName case final name? when myDays == 0)
        LeaderboardEntry(
          profileId: 'me',
          place: null,
          name: name,
          days: 0,
          isMe: true,
        ),
    ];
  }

  @override
  Future<UserProfile?> loadProfile([String? id]) async {
    final entry = (await load())
        .where((e) => id == null ? e.isMe : e.profileId == id)
        .firstOrNull;
    if (entry == null) return null;
    return UserProfile(
      name: entry.name,
      place: entry.place,
      days: entry.days,
      totals: entry.isMe ? (prayers: 1046, fullDays: 162, longest: 41) : totals,
      sharesTotals: entry.isMe ? sharesTotals : totals != null,
      isMe: entry.isMe,
    );
  }

  @override
  Future<void> saveProfile(String name, {required bool sharesTotals}) async {
    _check();
    myName = name;
    this.sharesTotals = sharesTotals;
  }

  @override
  Future<void> leave() async {
    _check();
    myName = null;
  }

  @override
  Future<void> publish(({DateTime lastDay, DateTime until})? streak) async {
    _check();
    published.add(streak);
  }
}

const names = [
  'Bilal', 'Fatima Z.', 'Usman Khan', 'راجا علی', 'Aisha', 'Yusuf', 'Maryam',
  'Hamza', 'Zainab Noor', 'Ibrahim', 'محمد', 'Khadija', 'Tariq', 'Sumaya',
];

void main() {
  late AppSettings s;
  final repo = loadRepo();
  setUpAll(loadFonts);
  setUp(() async {
    s = await makeSettings();
    final offset = at(12).timeZoneOffset.inMinutes / 60;
    s.setLocation(
      AppLocation(
        name: 'Here',
        lat: 24.86,
        lon: offset * 15,
        utcOffsetHours: offset,
      ),
    );
  });
  tearDown(() => L10n.lang = AppLang.en);

  List<(String, int)> people(int n) => [
    for (var i = 0; i < n; i++) (names[i % names.length], 2 * n - i),
  ];

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(
    WidgetTester t,
    FakeLeaderboard board, {
    AuthUser? user = FakeAuth.ali,
    double scale = 1,
    Size size = const Size(360, 780),
    int hour = 21,
  }) async {
    mockPlugins();
    setScreen(t, size);
    // The login lives above the screen, so each time starts from nothing.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      app(
        LeaderboardScreen(clock: () => at(hour)),
        settings: s,
        repo: repo,
        auth: FakeAuth(user: user),
        leaderboard: board,
        textScale: scale,
      ),
    );
    await settle(t);
  }

  group('the streak on the list', () {
    test('counts from the last day with a prayer until the next is over', () {
      expect(listedStreak(s, at(12)), null);
      s.markPrayed(day(26), ['asr']);
      final streak = listedStreak(s, at(12))!;
      expect(streak.lastDay, day(26));
      expect(streak.until.isAfter(at(1, 28)), true);
      expect(streak.until.isBefore(at(9, 28)), true);
      // Isha of the 27th can be prayed until Fajr.
      expect(listedStreak(s, at(1, 28))?.lastDay, day(26));
      expect(listedStreak(s, at(12, 28)), null);
      s.markPrayed(day(27), ['fajr']);
      expect(listedStreak(s, at(21))?.lastDay, day(27));
    });

    test('stands exactly as long as the streak on Home', () {
      s.markPrayed(day(26), ['asr']);
      for (var h = 0; h < 72; h++) {
        final now = DateTime(2026, 12, 26, 18 + h);
        expect(
          listedStreak(s, now) != null,
          prayerStreakAt(s, now).days > 0,
          reason: '$now',
        );
      }
    });
  });

  test('names that could be a contact or hide text are refused', () {
    for (final ok in ['Ali', 'راجا علی', 'राम अली', 'M. Ali', '  Zoë-99 ']) {
      expect(Leaderboard.cleanName(ok), ok.trim(), reason: ok);
    }
    for (final bad in [
      'a', '  ', '.. --', 'ali@x', 'www.abc.com', '03001234567', 'a/b',
      'ab\u202Ecd', 'a' * 21,
    ]) {
      expect(Leaderboard.cleanName(bad), null, reason: bad);
    }
  });

  testWidgets('without a login it shows nobody and asks for one', (t) async {
    final board = FakeLeaderboard(people(5));
    await show(t, board, user: null);
    expect(find.text('Log in to see the leaderboard'), findsOneWidget);
    expect(find.text('Bilal'), findsNothing);
    expect(board.published, isEmpty);
    await t.tap(find.text('Log in'));
    await settle(t);
    expect(find.byType(LoginScreen), findsOneWidget);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.text('Bilal'), findsOneWidget);
  });

  testWidgets('joining asks for a name, then shows the own place', (t) async {
    s.markPrayed(day(27), all);
    final board = FakeLeaderboard(people(5))..myDays = 1;
    await show(t, board);
    expect(find.text('Your place'), findsNothing);
    await t.tap(find.text('Join the leaderboard'));
    await settle(t);
    await t.enterText(find.byType(TextField), 'me@mail.com');
    await t.tap(find.widgetWithText(FilledButton, 'Join the leaderboard').last);
    await settle(t);
    expect(board.myName, null);
    expect(
      find.text('Use 2 to 20 letters. No links, emails or phone numbers.'),
      findsOneWidget,
    );
    await t.enterText(find.byType(TextField), ' Shahab ');
    await t.tap(find.widgetWithText(FilledButton, 'Join the leaderboard').last);
    await settle(t);
    expect(board.myName, 'Shahab');
    expect(find.text('Your place'), findsOneWidget);
    expect(find.text('1 streak'), findsNWidgets(2)); // the row and the bar
    expect(board.published.last?.lastDay, day(27));
  });

  testWidgets('leaving removes the name after a yes', (t) async {
    final board = FakeLeaderboard(people(5))..myName = 'Shahab';
    await show(t, board);
    expect(
      find.text('Pray today to get on the list'),
      findsOneWidget,
    );
    await t.tap(find.byTooltip('Your name on the list'));
    await settle(t);
    await t.tap(find.text('Leave the leaderboard'));
    await settle(t);
    await t.tap(find.text('Leave'));
    await settle(t);
    expect(board.myName, null);
    expect(find.text('Join the leaderboard'), findsOneWidget);
  });

  testWidgets('a tap on the own place scrolls to it', (t) async {
    s.markPrayed(day(27), ['fajr']);
    final board = FakeLeaderboard(people(120))
      ..myName = 'Shahab'
      ..myDays = 170;
    await show(t, board);
    final row = find.text('Shahab').first;
    expect(t.getTopLeft(row).dy, greaterThan(780));
    await t.tap(find.text('Your place'));
    await settle(t);
    expect(t.getTopLeft(row).dy, inInclusiveRange(100, 700));
  });

  testWidgets('the prayer total stands below the streak', (t) async {
    await show(t, FakeLeaderboard(people(5)));
    // The first arch, then a row.
    expect(find.text('43 prayers'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('43 prayers')).dy,
      greaterThan(t.getTopLeft(find.text('10 streak')).dy),
    );
    expect(find.text('31 prayers'), findsOneWidget);
    // Aisha shows no total: four of five users have one.
    expect(find.text('6 streak'), findsOneWidget);
    expect(find.textContaining('prayers'), findsNWidgets(4));
  });

  testWidgets('a tap on a user opens their profile', (t) async {
    final board = FakeLeaderboard(people(5));
    await show(t, board);
    await t.tap(find.text('Bilal')); // in the first arch
    await settle(t);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('1,234'), findsOneWidget);
    expect(find.text('Place 1 on the leaderboard'), findsOneWidget);
    expect(find.text('88 days'), findsOneWidget);
    expect(find.text('210'), findsOneWidget);
    expect(find.text('Edit profile'), findsNothing);
    await t.pageBack();
    await settle(t);
    // Private totals show nothing but the streak.
    board.totals = null;
    await t.tap(find.text('Aisha')); // in a row
    await settle(t);
    expect(
      find.text('This user keeps the prayer totals private.'),
      findsOneWidget,
    );
    expect(find.text('Total prayers'), findsNothing);
    await t.pageBack();
    await settle(t);
    // Somebody who left while the list was open.
    board.others = people(1);
    await t.tap(find.text('Aisha'));
    await settle(t);
    expect(find.text('This profile is gone'), findsOneWidget);
  });

  testWidgets('the own profile can be changed', (t) async {
    final board = FakeLeaderboard(people(5))
      ..myName = 'Shahab'
      ..myDays = 3;
    await show(t, board);
    await t.tap(find.byTooltip('Your name on the list'));
    await settle(t);
    await t.tap(find.text('Your profile'));
    await settle(t);
    expect(
      find.text('Others see only your name, place and streak.'),
      findsOneWidget,
    );
    await t.ensureVisible(find.text('Edit profile'));
    await t.tap(find.text('Edit profile'));
    await settle(t);
    await t.enterText(find.byType(TextField), 'Shahab K');
    await t.tap(find.byType(Switch));
    await settle(t);
    await t.tap(find.text('Save'));
    await settle(t);
    expect((board.myName, board.sharesTotals), ('Shahab K', true));
    expect(find.text('Shahab K'), findsOneWidget);
    await t.pageBack();
    await settle(t);
    // In the row and in the bar.
    expect(find.text('Shahab K'), findsNWidgets(2));
  });

  testWidgets('without a profile it offers one, and shares by choice', (
    t,
  ) async {
    mockPlugins();
    setScreen(t, const Size(360, 780));
    final board = FakeLeaderboard()..fail = AuthFailure.offline;
    await t.pumpWidget(
      app(
        ProfileScreen(clock: () => at(21)),
        settings: s,
        repo: repo,
        auth: FakeAuth(user: FakeAuth.ali),
        leaderboard: board,
      ),
    );
    await settle(t);
    expect(find.text('Could not load the profile'), findsOneWidget);
    board.fail = null;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.text('You have no profile yet'), findsOneWidget);
    await t.tap(find.text('Join the leaderboard'));
    await settle(t);
    await t.enterText(find.byType(TextField), 'Shahab');
    await t.tap(find.byType(Switch));
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'Join the leaderboard').last);
    await settle(t);
    expect((board.myName, board.sharesTotals), ('Shahab', false));
    expect(find.text('Shahab'), findsOneWidget);
  });

  testWidgets('profiles fit in every language on a small screen', (t) async {
    mockPlugins();
    for (final lang in AppLang.values) {
      s.setLang(lang);
      for (final (id, private) in [('me', false), ('W', false), ('W', true)]) {
        setScreen(t, const Size(320, 640));
        final board = FakeLeaderboard([('W', 9999)])
          ..myName = 'Mmmmmmmmmmmmmmmmmmmm'
          ..myDays = 35
          ..totals = private
              ? null
              : (prayers: 98765, fullDays: 12345, longest: 12345);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          app(
            ProfileScreen(id: id, clock: () => at(21)),
            settings: s,
            repo: repo,
            auth: FakeAuth(user: FakeAuth.ali),
            leaderboard: board,
            textScale: 2,
          ),
        );
        await settle(t);
        expect(t.takeException(), isNull, reason: '${lang.code} $id');
        if (id == 'me') {
          final edit = find.text(tr('Edit profile'));
          await t.ensureVisible(edit);
          await t.tap(edit);
          await settle(t);
          expect(t.takeException(), isNull, reason: '${lang.code} sheet');
        }
      }
    }
  });

  testWidgets('no internet can be tried again', (t) async {
    final board = FakeLeaderboard(people(5))..fail = AuthFailure.offline;
    await show(t, board);
    expect(find.text('Could not load the leaderboard'), findsOneWidget);
    board.fail = null;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.text('Bilal'), findsOneWidget);
    // A failed refresh keeps the list.
    board.fail = AuthFailure.offline;
    await t.fling(find.text('Bilal'), const Offset(0, 400), 1000);
    await settle(t);
    expect(find.text('Bilal'), findsOneWidget);
    expect(find.text(AuthFailure.offline.message), findsOneWidget);
  });

  testWidgets('an empty list invites to join', (t) async {
    await show(t, FakeLeaderboard());
    expect(find.text('Nobody is on the list yet'), findsOneWidget);
    expect(find.text('Join the leaderboard'), findsOneWidget);
  });

  testWidgets('the streak screen opens it only when login is set up', (
    t,
  ) async {
    for (final auth in [null, FakeAuth(user: FakeAuth.ali)]) {
      setScreen(t, const Size(360, 1400));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        app(
          StreakScreen(clock: () => at(17)),
          settings: s,
          repo: repo,
          auth: auth,
          leaderboard: FakeLeaderboard(people(5)),
        ),
      );
      await settle(t);
      expect(
        find.text('Leaderboard'),
        auth == null ? findsNothing : findsOneWidget,
      );
    }
    await t.tap(find.text('Leaderboard'));
    await settle(t);
    expect(find.text('Bilal'), findsOneWidget);
  });

  testWidgets('it fits in every language on a small screen with large text', (
    t,
  ) async {
    for (final lang in AppLang.values) {
      for (final (n, joined, user) in [
        (30, true, FakeAuth.ali),
        (2, false, FakeAuth.ali),
        (0, false, FakeAuth.ali),
        (0, false, null),
      ]) {
        s.setLang(lang);
        final board = FakeLeaderboard([
          if (n > 0) ('Wwwwwwwwwwwwwwwwwwww', 9999),
          ...people(n),
        ]);
        if (joined) {
          board
            ..myName = 'Mmmmmmmmmmmmmmmmmmmm'
            ..myDays = 35;
        }
        await show(
          t,
          board,
          user: user,
          scale: 2,
          size: const Size(320, 640),
        );
        expect(t.takeException(), isNull, reason: '${lang.code} $n');
      }
    }
  });

  // Pictures for a person to look at: SHOTS=folder flutter test ...
  final shots = Platform.environment['SHOTS'];
  for (final (name, lang, dark, days, scale) in [
    ('light', AppLang.en, false, 24, 1.0),
    ('dark', AppLang.en, true, 57, 1.0),
    ('urdu', AppLang.ur, false, 24, 1.0),
    ('small-large', AppLang.en, false, 24, 1.6),
  ]) {
    testWidgets('picture: $name', skip: shots == null, (t) async {
      s.setLang(lang);
      s.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
      s.markPrayed(day(27), all);
      final board =
          FakeLeaderboard([
              for (final (i, n) in names.indexed) (n, [61, 57, 48, 45, 45, 39, 33, 30, 26, 21, 18, 12, 9, 4][i]),
            ])
            ..myName = 'Shahab'
            ..myDays = days;
      await show(
        t,
        board,
        scale: scale,
        size: name.startsWith('small')
            ? const Size(320, 700)
            : const Size(360, 780),
      );
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = t.view.physicalSize * 2;
      await settle(t);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$shots/$name.png'),
      );
    });
  }

  for (final (name, id, lang, dark, scale) in [
    ('profile', 'Usman Khan', AppLang.en, false, 1.0),
    ('profile-own-dark', 'me', AppLang.en, true, 1.0),
    ('profile-urdu', 'راجا علی', AppLang.ur, false, 1.0),
    ('profile-small-large', 'me', AppLang.en, false, 1.6),
    ('sheet', 'me', AppLang.en, false, 1.0),
  ]) {
    testWidgets('picture: $name', skip: shots == null, (t) async {
      mockPlugins();
      s.setLang(lang);
      s.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
      final board = FakeLeaderboard(people(12))
        ..myName = 'Shahab'
        ..myDays = 17
        ..sharesTotals = true;
      setScreen(
        t,
        name.contains('small') ? const Size(320, 700) : const Size(360, 780),
      );
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = t.view.physicalSize * 2;
      await t.pumpWidget(
        app(
          ProfileScreen(id: id, clock: () => at(21)),
          settings: s,
          repo: repo,
          auth: FakeAuth(user: FakeAuth.ali),
          leaderboard: board,
          textScale: scale,
        ),
      );
      await settle(t);
      if (name == 'sheet') {
        await t.tap(find.text('Edit profile'));
        await settle(t);
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$shots/$name.png'),
      );
    });
  }

  for (final (name, lang) in [
    ('home', AppLang.en),
    ('home-urdu', AppLang.ur),
    ('streak', AppLang.en),
    ('streak-day', AppLang.en),
  ]) {
    testWidgets('picture: $name', skip: shots == null, (t) async {
      mockPlugins();
      s.setLang(lang);
      for (var d = 1; d < 27; d++) {
        if (d != 9) s.markPrayed(day(d), all.skip(d % 4));
      }
      s.markPrayed(day(27), ['fajr', 'dhuhr']);
      setScreen(t, const Size(360, 780));
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = t.view.physicalSize * 2;
      await t.pumpWidget(
        app(
          name.startsWith('home')
              ? Scaffold(
                  body: SafeArea(
                    child: HomeScreen(
                      onNavigate: (_) {},
                      clock: () => at(17),
                    ),
                  ),
                )
              : StreakScreen(clock: () => at(17)),
          settings: s,
          repo: repo,
          auth: FakeAuth(user: FakeAuth.ali),
          leaderboard: FakeLeaderboard(people(12)),
        ),
      );
      await settle(t);
      if (name == 'streak-day') {
        await t.scrollUntilVisible(
          find.text('Isha'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }
      if (name.startsWith('home')) {
        await t.scrollUntilVisible(
          find.byType(LeaderboardRow),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, 420));
        await settle(t);
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$shots/$name.png'),
      );
    });
  }
}
