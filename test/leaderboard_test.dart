import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/auth/auth_service.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/leaderboard/leaderboard.dart';
import 'package:testing_project/core/prayer_streak.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/features/account/login_screen.dart';
import 'package:testing_project/features/tools/leaderboard_screen.dart';
import 'package:testing_project/features/tools/streak_screen.dart';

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
            place: place(days),
            name: name,
            days: days,
            isMe: isMe,
          ),
      if (myName case final name? when myDays == 0)
        LeaderboardEntry(place: null, name: name, days: 0, isMe: true),
    ];
  }

  @override
  Future<void> join(String name) async {
    _check();
    myName = name;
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
    test('counts from the last complete day until the next is over', () {
      expect(listedStreak(s, at(12)), null);
      s.markPrayed(day(26), all);
      // Fajr of today is over without a mark: broken on Home, still listed.
      expect(prayerStreakAt(s, at(12)).isBroken, true);
      final streak = listedStreak(s, at(12))!;
      expect(streak.lastDay, day(26));
      expect(streak.until.isAfter(at(1, 28)), true);
      expect(streak.until.isBefore(at(9, 28)), true);
      // Isha of the 27th can be prayed until Fajr.
      expect(listedStreak(s, at(1, 28))?.lastDay, day(26));
      expect(listedStreak(s, at(12, 28)), null);
      s.markPrayed(day(27), all);
      expect(listedStreak(s, at(21))?.lastDay, day(27));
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
    expect(find.text('1 day'), findsNWidgets(2)); // the row and the bar
    expect(board.published.last?.lastDay, day(27));
  });

  testWidgets('leaving removes the name after a yes', (t) async {
    final board = FakeLeaderboard(people(5))..myName = 'Shahab';
    await show(t, board);
    expect(
      find.text('Pray all five prayers today to get on the list'),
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
}
