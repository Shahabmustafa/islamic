import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';

void main() {
  final body = File('test/fixtures/overpass_karachi.json').readAsStringSync();

  test('query asks only for mosques', () {
    final q = MasjidService.buildQuery(24.86, 67.0, 2000);
    expect(q, contains('"religion"="muslim"'));
    expect(q, contains('"building"="mosque"'));
    expect(q, isNot(contains('church')));
    expect(q, contains('around:2000,24.86,67.0'));
  });

  test('parses a real Overpass response: sorted, unique, all inside radius', () {
    final list = MasjidService.parse(body, 24.8607, 67.0011);
    expect(list.length, greaterThan(100));
    expect(list.map((m) => m.id).toSet().length, list.length);
    for (var i = 1; i < list.length; i++) {
      expect(list[i].distanceM >= list[i - 1].distanceM, true);
    }
    expect(list.last.distanceM, lessThan(2100));
    expect(list.every((m) => m.displayName.isNotEmpty), true);
    expect(list.first.distanceLabel, matches(RegExp(r'^\d+ m$|^\d\.\d km$')));
  });
}
