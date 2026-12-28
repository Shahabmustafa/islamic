import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/auth/account.dart';
import 'package:testing_project/core/auth/auth_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/core/sync/account_sync.dart';
import 'package:testing_project/core/sync/local_data.dart';
import 'package:testing_project/core/sync/sync_data.dart';

import 'support/harness.dart';

const _full = <String, Object>{
  'theme': 2,
  'lang': 'ur',
  'country': 'PK',
  'reciter': 'alafasy',
  'arabicSize': 32.0,
  'showUrdu': true,
  'extraTranslations': ['pashto_zakaria'],
  'lastSurah': 18,
  'lastAyah': 10,
  'shift_fajr': -3,
  'jamaat_isha': 1200,
  'alertPrayers': ['fajr', 'isha'],
  'takbirVoice': 'allahu_akbar_egypt',
  'azanVoice_fajr': 'allahu_akbar_lebanon',
  'azanMute_dhuhr': true,
  'tasbih_beads': 'metal_gold',
  'tasbih_target_durood': 50,
  'bookmarks': ['2:255', '1:1'],
  'prayed': ['2026-12-26:fajr', '2026-12-27:asr'],
  'qaza_fajr': 12,
  'qaza_made_up': 3,
  'tasbih_durood': 7,
  'tasbih_day_2026-12-27': '{"durood":7}',
  'myEvents':
      '[{"id":4,"title":"Umrah | 1","month":1,"day":2,"year":1448,"remind":true},{"id":9,"title":"Dawat","month":6,"day":30,"remind":false}]',
};

/// One phone. SharedPreferences is a single global in tests, so the phones
/// take turns: [use] puts this one's data in place.
class Phone {
  Phone(this.remote, [this.values = const {}]);

  final FakeRemote remote;
  Map<String, Object> values;
  late SharedPreferences prefs;
  late AccountSync sync;
  FakeAuth auth = FakeAuth();
  int applied = 0;
  DateTime now = DateTime(2026, 12, 27, 12);

  Future<void> use({AuthUser? user = FakeAuth.ali}) async {
    SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
    auth = FakeAuth(user: user);
    sync = AccountSync(
      prefs: prefs,
      account: Account(auth),
      remote: remote,
      onApplied: () => applied++,
      now: () => now,
    );
  }

  void leave() => values = {for (final k in prefs.getKeys()) k: prefs.get(k)!};

  Future<bool> visit([void Function(SharedPreferences)? change]) async {
    await use();
    change?.call(prefs);
    final ok = await sync.sync();
    leave();
    return ok;
  }
}

void main() {
  late FakeRemote remote;
  setUp(() => remote = FakeRemote());

  test('a new phone gets everything back', () async {
    final a = Phone(remote, _full), b = Phone(remote);
    expect(await a.visit(), true);
    expect(await b.visit(), true);
    expect(b.applied, 1);
    await a.use();
    final before = LocalData(a.prefs).read();
    await b.use();
    expect(LocalData(b.prefs).read(), before);
    final s = AppSettings(b.prefs);
    expect(s.arabicSize, 32);
    expect(s.prayerShift, {'fajr': -3});
    expect(s.jamaat, {'isha': 1200});
    expect(s.lastSurah, 18);
    expect(s.bookmarks.toSet(), {'2:255', '1:1'});
    expect(s.myEvents.map((e) => (e.title, e.year)), [
      ('Umrah | 1', 1448),
      ('Dawat', null),
    ]);
  });

  test('writing back what was read changes nothing', () async {
    SharedPreferences.setMockInitialValues(_full);
    final p = await SharedPreferences.getInstance();
    final local = LocalData(p);
    final before = local.read();
    local.write(before);
    expect(local.read(), before);
    expect(p.getStringList('bookmarks'), ['2:255', '1:1']);
    expect(AppSettings(p).myEvents.map((e) => e.id), [4, 9]);
  });

  test('location and notification switches stay on the phone', () async {
    final a = Phone(remote, {
      'locName': 'Peshawar',
      'locLat': 34.0,
      'locLon': 71.5,
      'prayerAlerts': true,
    });
    await a.visit();
    final sent = SyncData(remote.users['ali']!).toJson().toString();
    expect(sent, isNot(contains('34')));
    expect(sent, isNot(contains('Peshawar')));
    expect(sent, isNot(contains('prayerAlerts')));
    expect(a.values['locLat'], 34.0);
  });

  test('changes on two phones come together', () async {
    final a = Phone(remote, _full), b = Phone(remote);
    await a.visit();
    await b.visit();
    // Both read ten, and each changes something else.
    await a.visit((p) {
      p.setInt('tasbih_durood', 17);
      p.setString('tasbih_day_2026-12-27', '{"durood":17}');
      p.setStringList('bookmarks', ['1:1']);
      p.setInt('theme', 1);
    });
    await b.visit((p) {
      p.setInt('tasbih_durood', 17);
      p.setString('tasbih_day_2026-12-27', '{"durood":17}');
      p.setStringList('prayed', ['2026-12-27:asr', '2026-12-27:isha']);
    });
    await a.visit();
    for (final phone in [a, b]) {
      expect(phone.values['tasbih_durood'], 27);
      expect(phone.values['tasbih_day_2026-12-27'], '{"durood":27}');
      expect(phone.values['bookmarks'], ['1:1']);
      expect(phone.values['theme'], 1);
      expect((phone.values['prayed']! as List).toSet(), {
        '2026-12-27:asr',
        '2026-12-27:isha',
      });
    }
  });

  test('on the first login amounts are not added up', () async {
    await Phone(remote, {'qaza_fajr': 500, 'theme': 1}).visit();
    final b = Phone(remote, {'qaza_fajr': 400, 'theme': 2, 'reciter': 'x'});
    await b.visit();
    expect(b.values['qaza_fajr'], 500);
    expect(b.values['theme'], 1);
    expect(b.values['reciter'], 'x');
  });

  test('resetting a counter reaches the other phone', () async {
    final a = Phone(remote, _full), b = Phone(remote);
    await a.visit();
    await b.visit();
    await a.visit((p) => p.setInt('tasbih_durood', 0));
    await b.visit();
    expect(b.values['tasbih_durood'], 0);
  });

  test('what the user does while a sync runs is kept', () async {
    final a = Phone(remote, _full);
    await a.visit();
    remote.users['ali']![SyncTable.tasbih]![SyncTable.key(['durood'])] = {
      'amount': 20,
    };
    await a.use();
    remote.duringPull = () {
      a.prefs.setInt('tasbih_durood', 8);
      a.prefs.setString('tasbih_beads', 'wood_1');
    };
    await a.sync.sync();
    expect(a.prefs.getInt('tasbih_durood'), 21);
    expect(a.prefs.getString('tasbih_beads'), 'wood_1');
    remote.duringPull = null;
    await a.sync.syncIfNeeded();
    expect(
      remote.users['ali']![SyncTable.tasbih]![SyncTable.key(['durood'])],
      {'amount': 21},
    );
  });

  for (var n = 1; n <= 3; n++) {
    test('a sync that broke after $n tables does not count twice', () async {
      final a = Phone(remote, _full);
      await a.visit();
      remote.breakAfter = n;
      final failed = await a.visit((p) {
        p.setInt('theme', 0);
        p.setInt('qaza_fajr', 13);
        p.setInt('tasbih_durood', 10);
        p.setString('tasbih_day_2026-12-27', '{"durood":10}');
      });
      expect(failed, false);
      expect(await a.visit((p) => p.setInt('tasbih_durood', 11)), true);
      final rows = remote.users['ali']!;
      expect(a.values['tasbih_durood'], 11);
      expect(a.values['qaza_fajr'], 13);
      expect(rows[SyncTable.tasbih]!.values, [
        {'amount': 11},
      ]);
      expect(rows[SyncTable.tasbihDays]!.values, [
        {'amount': 10},
      ]);
      expect(rows[SyncTable.qaza]![SyncTable.key(['fajr'])], {'amount': 13});
    });
  }

  test('another person does not get the data of the first', () async {
    final a = Phone(remote, _full);
    await a.visit();
    await a.use(user: FakeAuth.sara);
    await a.sync.sync();
    expect(remote.users['sara'], isNull);
    expect(a.prefs.getStringList('bookmarks'), isEmpty);
    expect(a.prefs.getInt('qaza_fajr'), 0);
    expect(a.prefs.getString('tasbih_day_2026-12-27'), isNull);
    expect(a.prefs.getString('lang'), 'ur', reason: 'the phone keeps its look');
    await a.sync.syncIfNeeded();
    expect(remote.users['sara']!.keys, [SyncTable.settings]);
    expect(remote.users['ali']![SyncTable.bookmarks], hasLength(2));
  });

  test('without internet nothing is lost, and the next try works', () async {
    final a = Phone(remote, _full);
    remote.offline = true;
    expect(await a.visit(), false);
    expect(a.values['qaza_fajr'], 12);
    remote.offline = false;
    expect(await a.visit(), true);
    expect(remote.users['ali']![SyncTable.bookmarks], hasLength(2));
  });

  test('rows from a newer app version are left alone', () async {
    remote.users['ali'] = {
      SyncTable.settings: {
        SyncTable.key(['future']): {'value': 1},
        SyncTable.key(['theme']): {'value': 'purple'},
      },
    };
    final a = Phone(remote, {'theme': 1});
    await a.visit();
    await a.visit();
    expect(
      remote.users['ali']![SyncTable.settings]![SyncTable.key(['future'])],
      {'value': 1},
    );
    expect(a.values['theme'], 1);
  });

  test('syncs on its own only when there is a reason', () async {
    final a = Phone(remote, _full);
    await a.use();
    await a.sync.syncIfNeeded();
    expect(remote.pulls, 1);
    await a.sync.syncIfNeeded();
    expect(remote.pulls, 1);
    a.now = a.now.add(const Duration(hours: 7));
    await a.sync.syncIfNeeded();
    expect(remote.pulls, 2);
    a.prefs.setInt('theme', 0);
    await a.sync.syncIfNeeded();
    expect(remote.pulls, 3);
    a.auth.become(null);
    a.prefs.setInt('theme', 1);
    await a.sync.syncIfNeeded();
    expect(remote.pulls, 3);
  });

  test('a choice made right after logging in is kept', () async {
    remote.users['ali'] = {
      SyncTable.settings: {
        SyncTable.key(['tasbih_beads']): {'value': 'metal_gold'},
      },
    };
    final a = Phone(remote);
    await a.use(user: null);
    a.auth.become(FakeAuth.ali);
    a.prefs.setString('tasbih_beads', 'wood_1');
    await a.sync.sync();
    expect(a.prefs.getString('tasbih_beads'), 'wood_1');
  });
}
