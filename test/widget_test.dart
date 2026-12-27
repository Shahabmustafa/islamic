import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/core/widget_service.dart';

void main() {
  tearDown(() => L10n.lang = AppLang.en);

  test('widget data: 5 prayers x 7 days, in time order, "day|name|time|epoch"', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppSettings(await SharedPreferences.getInstance());
    final lines = WidgetService.encode(s, DateTime(2026, 12, 27, 10)).split('\n');
    expect(lines.length, 35);
    final f = lines.first.split('|');
    expect(f.length, 4);
    expect(f[0], '0');
    expect(f[1], 'Fajr');
    expect(f[2], matches(RegExp(r'^\d{1,2}:\d{2} (AM|PM)$')));
    final epochs = [for (final l in lines) int.parse(l.split('|')[3])];
    for (var i = 1; i < epochs.length; i++) {
      expect(epochs[i] > epochs[i - 1], true, reason: 'line $i');
    }
    expect(lines.every((l) => !l.contains('\u200E') && l.split('|').length == 4), true);
  });

  test('widget names follow the app language', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppSettings(await SharedPreferences.getInstance());
    s.setLang(AppLang.ur);
    final names = WidgetService.encode(s, DateTime(2026, 12, 27, 10)).split('\n').take(5).map((l) => l.split('|')[1]).toList();
    expect(names, ['فجر', 'ظہر', 'عصر', 'مغرب', 'عشاء']);
  });

  test('the countdown text keeps its placeholder in both languages', () {
    L10n.lang = AppLang.en;
    expect(tr('in %s'), 'in %s');
    L10n.lang = AppLang.ur;
    expect(tr('in %s'), '%s میں');
    L10n.lang = AppLang.en;
  });
}
