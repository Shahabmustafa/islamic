import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/auth/auth_config.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/data/privacy_policy.dart';
import 'package:noorvia/features/more/settings_screen.dart';

import '../tool/privacy_html.dart';
import 'support/harness.dart';

void main() {
  tearDown(() => L10n.lang = AppLang.en);

  test('the web page has the same text as the app', () {
    expect(
      File('docs/privacy-policy.html').readAsStringSync(),
      privacyHtml(),
      reason: 'Run: dart run tool/privacy_html.dart',
    );
  });

  test('names Google and Apple login only while the app offers them', () {
    final text = privacyPolicy(
      urdu: false,
    ).firstWhere((s) => s.title == 'Your account').body.join(' ');
    expect(text.contains('Google'), AuthConfig.googleWebClientId.isNotEmpty);
    expect(text.contains('Apple'), AuthConfig.appleSignIn);
  });

  test('both languages have the same sections', () {
    final en = privacyPolicy(urdu: false), ur = privacyPolicy(urdu: true);
    expect(
      [for (final s in ur) s.body.length],
      [for (final s in en) s.body.length],
    );
  });

  test('every host the app contacts is named in the policy', () {
    final hosts = <String>{
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final m in RegExp(
            r'https?://([a-z0-9.-]+)',
          ).allMatches(f.readAsStringSync()))
            m[1]!,
    };
    const names = {
      'basemaps.cartocdn.com': 'CARTO',
      'carto.com': 'CARTO',
      'www.openstreetmap.org': 'OpenStreetMap',
      'www.google.com': 'Google Maps',
      'overpass-api.de': 'overpass-api.de',
      'overpass.kumi.systems': 'overpass.kumi.systems',
      'everyayah.com': 'everyayah.com',
      'quranenc.com': 'quranenc.com',
      'hadeethenc.com': 'hadeethenc.com',
      'islamqa.org': 'islamqa.org',
    };
    final text = privacyPolicy(urdu: false).expand((s) => s.body).join(' ');
    for (final host in hosts) {
      if (host.endsWith('.supabase.co')) {
        expect(text, contains('Supabase'));
        continue;
      }
      expect(names.keys, contains(host), reason: 'New host: $host');
      expect(text, contains(names[host]!));
    }
  });

  test('a contact adds a way to delete the account without the app', () {
    const contact = 'help@example.com';
    final page = privacyHtml(contact: contact);
    for (final id in ['delete-account', 'delete-account-ur']) {
      expect(page, contains('<h2 id="$id">'));
      expect(page, contains('<a href="#$id">'));
    }
    expect('href="mailto:$contact"'.allMatches(page).length, 2);
    for (final urdu in [false, true]) {
      final last = privacyPolicy(urdu: urdu, contact: contact).last;
      expect(last.body.first, contains(contact));
    }
    // Without a contact there is no link that leads nowhere.
    expect(privacyHtml(contact: ''), isNot(contains('delete-account')));
  });

  testWidgets('opens from Settings', (tester) async {
    setScreen(tester, const Size(400, 900));
    await tester.pumpWidget(
      app(
        const SettingsScreen(),
        settings: await makeSettings(),
        repo: loadRepo(),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Privacy policy'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('Your account'), findsOneWidget);
  });
}
