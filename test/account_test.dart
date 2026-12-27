import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:testing_project/core/auth/account.dart';
import 'package:testing_project/core/auth/auth_service.dart';
import 'package:testing_project/core/auth/supabase_auth_service.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/data/takbir_voices.dart';
import 'package:testing_project/features/account/login_screen.dart';
import 'package:testing_project/features/masjid/masjid_screen.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/data/reciters.dart';
import 'package:testing_project/features/more/settings_screen.dart';
import 'package:testing_project/features/quran/now_playing_screen.dart';
import 'package:testing_project/features/tools/my_event_sheet.dart';
import 'package:testing_project/features/more/takbir_sheet.dart';
import 'package:testing_project/features/tools/tasbih_bead_picker.dart';
import 'package:testing_project/features/tools/tasbih_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Future<void> show(WidgetTester t, Widget home, {FakeAuth? auth}) async {
    mockPlugins();
    setScreen(t, const Size(400, 900));
    await t.pumpWidget(
      app(home, settings: await makeSettings(), repo: repo, auth: auth),
    );
    await t.pump(const Duration(milliseconds: 300));
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Finder field(String label) => find.byKey(ValueKey(label));

  Future<void> pickOtherBeads(WidgetTester t) async {
    await t.tap(find.byType(BeadStyleButton));
    await settle(t);
    final thumbs = find.descendant(
      of: find.byType(DraggableScrollableSheet),
      matching: find.byType(BeadThumb),
    );
    await t.tap(thumbs.at(1));
    await settle(t);
  }

  Future<String?> savedBeads() async =>
      (await SharedPreferences.getInstance()).getString('tasbih_beads');

  testWidgets('without a login service nothing is locked', (t) async {
    await show(t, const TasbihScreen());
    await pickOtherBeads(t);
    expect(find.byType(LoginScreen), findsNothing);
    expect(await savedBeads(), isNotNull);
  });

  testWidgets('new beads are used after the login', (t) async {
    final auth = FakeAuth();
    await show(t, const TasbihScreen(), auth: auth);
    await pickOtherBeads(t);
    expect(find.text('Log in to change the beads'), findsOneWidget);
    expect(find.text('Not now'), findsNothing); // Android
    expect(await savedBeads(), isNull);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.byType(LoginScreen), findsNothing);
    expect(await savedBeads(), isNotNull);
  });

  testWidgets('going back without a login changes nothing', (t) async {
    await show(t, const TasbihScreen(), auth: FakeAuth());
    await pickOtherBeads(t);
    await t.pageBack();
    await settle(t);
    expect(await savedBeads(), isNull);
  });

  testWidgets('iPhone users can say not now', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await show(t, const TasbihScreen(), auth: FakeAuth());
    await pickOtherBeads(t);
    await t.ensureVisible(find.text('Not now'));
    await t.tap(find.text('Not now'));
    await settle(t);
    debugDefaultTargetPlatformOverride = null;
    expect(find.byType(LoginScreen), findsNothing);
    expect(await savedBeads(), isNotNull);
  });

  testWidgets('no location is sent before the login', (t) async {
    final server = FakeOverpass(
      File('test/fixtures/overpass_karachi.json').readAsStringSync(),
    );
    final auth = FakeAuth();
    await show(
      t,
      Scaffold(body: MasjidScreen(service: MasjidService(client: server.client))),
      auth: auth,
    );
    expect(find.text('Log in to find masajid near you'), findsOneWidget);
    expect(server.requests, isEmpty);
    auth.become(FakeAuth.ali);
    await settle(t);
    expect(server.requests, isNotEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the azan voice needs a login, listening does not', (t) async {
    final auth = FakeAuth();
    final settings = await makeSettings();
    mockPlugins();
    setScreen(t, const Size(400, 900));
    await t.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () => showTakbirPicker(c),
              child: const Text('open'),
            ),
          ),
        ),
        settings: settings,
        repo: repo,
        auth: auth,
      ),
    );
    await t.tap(find.text('open'));
    await settle(t);
    final other = TakbirVoice.values.firstWhere(
      (v) => v != settings.takbirVoice,
    );
    await t.tap(find.byTooltip('Listen').last);
    await settle(t);
    expect(find.byType(LoginScreen), findsNothing);
    await t.tap(find.text(other.title).first);
    await settle(t);
    expect(find.text('Log in to change the voice'), findsOneWidget);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(settings.takbirVoice, other);
  });

  Future<AppSettings> openSheet(
    WidgetTester t,
    Future<void> Function(BuildContext) open, {
    Map<String, Object> saved = const {},
  }) async {
    final settings = await makeSettings(saved);
    mockPlugins();
    setScreen(t, const Size(400, 900));
    await t.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (c) =>
                TextButton(onPressed: () => open(c), child: const Text('open')),
          ),
        ),
        settings: settings,
        repo: repo,
        auth: FakeAuth(),
      ),
    );
    await t.tap(find.text('open'));
    await settle(t);
    return settings;
  }

  testWidgets('another reciter needs a login', (t) async {
    final settings = await openSheet(t, showReciterPicker);
    final other = reciters.firstWhere((r) => r.id != settings.reciterId);
    final before = settings.reciterId;
    await t.tap(find.text(other.name));
    await settle(t);
    expect(find.text('Log in to change the reciter'), findsOneWidget);
    expect(settings.reciterId, before);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(settings.reciterId, other.id);
    expect(find.text('Choose reciter'), findsNothing);
  });

  testWidgets('a new event keeps its text during the login', (t) async {
    final settings = await openSheet(
      t,
      (c) => showMyEventSheet(c, year: 1448, month: 7, day: 1),
    );
    await t.enterText(find.byType(TextField).first, 'Umrah');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(t);
    expect(find.text('Log in to add your own event'), findsOneWidget);
    expect(settings.myEvents, isEmpty);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(settings.myEvents.single.title, 'Umrah');
  });

  testWidgets('a saved event can be changed without a login', (t) async {
    final settings = await openSheet(
      t,
      (c) => showMyEventSheet(
        c,
        year: 1448,
        month: 7,
        day: 1,
        event: c.read<AppSettings>().myEvents.single,
      ),
      saved: {'myEvents': '[{"id":1,"title":"Umrah","month":7,"day":1}]'},
    );
    await t.enterText(find.byType(TextField).first, 'Hajj');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(t);
    expect(find.byType(LoginScreen), findsNothing);
    expect(settings.myEvents.single.title, 'Hajj');
  });

  testWidgets('another tasbih target needs a login', (t) async {
    await show(t, const TasbihScreen(), auth: FakeAuth());
    await t.tap(find.text('of 33'));
    await settle(t);
    await t.tap(find.text('100'));
    await settle(t);
    expect(find.text('Log in to change the target'), findsOneWidget);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.text('of 100'), findsOneWidget);
  });

  testWidgets('email login checks the fields and shows failures', (t) async {
    final auth = FakeAuth();
    await show(t, const LoginScreen(), auth: auth);
    await t.tap(find.widgetWithText(FilledButton, 'Log in'));
    await t.pump();
    expect(auth.calls, isEmpty);
    expect(find.text('Enter your password'), findsOneWidget);
    await t.enterText(field('Email'), ' ali@example.com ');
    await t.enterText(field('Password'), 'wrong');
    auth.fail = AuthFailure.wrongPassword;
    await t.tap(find.widgetWithText(FilledButton, 'Log in'));
    await settle(t);
    expect(auth.calls, ['logIn ali@example.com wrong']);
    expect(find.text(AuthFailure.wrongPassword.message), findsOneWidget);
  });

  testWidgets('a new account is confirmed with a code', (t) async {
    final auth = FakeAuth();
    await show(t, const SettingsScreen(), auth: auth);
    await t.tap(find.text('Log in'));
    await settle(t);
    await t.tap(find.text('New here? Create an account'));
    await t.pump();
    await t.enterText(field('Email'), 'ali@example.com');
    await t.enterText(field('New password'), 'short');
    await t.tap(find.widgetWithText(FilledButton, 'Create account'));
    await t.pump();
    expect(auth.calls, isEmpty);
    await t.enterText(field('New password'), 'long enough');
    await t.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(t);
    expect(find.text('Confirm your email'), findsOneWidget);
    await t.enterText(field('Code'), '123456');
    await t.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await settle(t);
    expect(auth.calls.last, 'confirm ali@example.com 123456');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('ali@example.com'), findsOneWidget);
  });

  testWidgets('an unconfirmed login goes on with a new code', (t) async {
    final auth = FakeAuth()..fail = AuthFailure.emailNotConfirmed;
    await show(t, const LoginScreen(), auth: auth);
    await t.enterText(field('Email'), 'ali@example.com');
    await t.enterText(field('Password'), 'long enough');
    await t.tap(find.widgetWithText(FilledButton, 'Log in'));
    await settle(t);
    expect(auth.calls.last, 'resend ali@example.com');
    expect(field('Code'), findsOneWidget);
  });

  testWidgets('a forgotten password is replaced', (t) async {
    final auth = FakeAuth();
    await show(t, const LoginScreen(), auth: auth);
    await t.enterText(field('Email'), 'ali@example.com');
    await t.tap(find.text('Forgot password?'));
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Send code'));
    await settle(t);
    await t.enterText(field('Code'), '654321');
    await t.enterText(field('New password'), 'brand new one');
    await t.tap(find.widgetWithText(FilledButton, 'Save and log in'));
    await settle(t);
    expect(auth.calls, [
      'forgot ali@example.com',
      'reset ali@example.com 654321 brand new one',
    ]);
  });

  testWidgets('the account is deleted only after a yes', (t) async {
    final auth = FakeAuth(user: FakeAuth.ali);
    await show(t, const SettingsScreen(), auth: auth);
    await t.tap(find.text('Account'));
    await settle(t);
    await t.tap(find.text('Delete account'));
    await settle(t);
    await t.tap(find.text('Cancel'));
    await settle(t);
    expect(auth.calls, isEmpty);
    await t.tap(find.text('Delete account'));
    await settle(t);
    await t.tap(find.text('Delete account').last);
    await settle(t);
    expect(auth.calls, ['delete']);
    expect(find.text('Log in'), findsOneWidget);
  });

  test('server errors become clear messages', () {
    expect(
      SupabaseAuthService.failureFor(
        const AuthException('x', code: 'invalid_credentials'),
      ),
      AuthFailure.wrongPassword,
    );
    expect(
      SupabaseAuthService.failureFor(const SocketException('x')),
      AuthFailure.offline,
    );
    expect(SupabaseAuthService.failureFor(StateError('x')), AuthFailure.unknown);
  });

  test('every text of the login has an Urdu translation', () {
    L10n.lang = AppLang.ur;
    final texts = <String>[
      for (final f in AuthFailure.values)
        if (f.message.isNotEmpty) f.message,
      for (final f in LoginFeature.values) f.reason,
    ];
    final quoted = RegExp(r"'([A-Z][^'$\n]{2,})'");
    for (final f in Directory('lib/features/account').listSync()) {
      texts.addAll([
        for (final m in quoted.allMatches((f as File).readAsStringSync())) m[1]!,
      ]);
    }
    expect(texts.length, greaterThan(50));
    for (final s in texts) {
      expect(tr(s), isNot(s), reason: s);
    }
  });
}
