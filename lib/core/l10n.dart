import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;

import 'l10n/words.dart';

/// Languages of the app: the main language of every country in
/// data/countries.dart. The words of each are in l10n/<code>.dart.
enum AppLang {
  en('en', 'English', 'English'),
  ur('ur', 'اردو', 'Urdu'),
  ar('ar', 'العربية', 'Arabic'),
  hi('hi', 'हिन्दी', 'Hindi'),
  bn('bn', 'বাংলা', 'Bengali'),
  ps('ps', 'پښتو', 'Pashto'),
  fa('fa', 'فارسی', 'Persian'),
  tr('tr', 'Türkçe', 'Turkish'),
  id('id', 'Bahasa Indonesia', 'Indonesian'),
  ms('ms', 'Bahasa Melayu', 'Malay'),
  ta('ta', 'தமிழ்', 'Tamil'),
  si('si', 'සිංහල', 'Sinhala'),
  ha('ha', 'Hausa', 'Hausa'),
  fr('fr', 'Français', 'French'),
  de('de', 'Deutsch', 'German');

  const AppLang(this.code, this.native, this.english);
  final String code;
  final String native;
  final String english;

  Locale get locale => Locale(code);

  bool get isRtl => isRtlCode(code);

  /// The name in the language of the app, under [native]. Null where it would
  /// repeat the title, as for the language in use. Never translate [native] itself:
  /// it is how someone finds their own language.
  String? get subtitle {
    final name = _translate(english);
    return this == L10n.lang || name == native ? null : name;
  }

  static AppLang fromCode(String? c) =>
      AppLang.values.firstWhere((l) => l.code == c, orElse: () => AppLang.en);
}

/// Whether the language with this code is written from right to left.
bool isRtlCode(String code) => const {'ar', 'ur', 'ps', 'fa'}.contains(code);

class L10n {
  L10n._();
  static AppLang lang = AppLang.en;
  static bool get isUr => lang == AppLang.ur;
}

/// Upper-case for English headings. Other languages keep the case they are
/// written in: many have none, and upper-casing breaks some (Turkish i).
String trUpper(String s) =>
    L10n.lang == AppLang.en ? s.toUpperCase() : tr(s);

/// Translate a UI string. English is the source text, so anything unknown is returned unchanged.
String tr(String s) {
  if (L10n.lang == AppLang.en) return s;
  final exact = _words[s];
  if (exact != null) return exact;
  for (final (pattern, build) in _patterns) {
    final m = pattern.firstMatch(s);
    if (m != null) return build(m);
  }
  return _tokens(s);
}

/// [tr], for places where the name `tr` means something else.
String _translate(String s) => tr(s);

extension TrX on BuildContext {
  /// Translate and subscribe this widget to language changes.
  String tr(String s) {
    Localizations.localeOf(this);
    return _translate(s);
  }
}

Map<String, String> get _words => wordsByLanguage[L10n.lang.code] ?? const {};

/// Date-like strings (short, with digits): swap month / weekday / era words.
String _tokens(String s) {
  if (s.length > 48 || !RegExp(r'\d').hasMatch(s)) return s;
  final words = _words;
  return s.replaceAllMapped(_tokenRe, (m) => words[m[0]!] ?? m[0]!);
}

final _slot = RegExp(r'\{(\d)(?::([^}]*))?\}');

/// The translation of a text with values. [key] is its English form, with `{0}`
/// for the first value. A translation can also pick a word by a number, as in
/// `{0:day|days}`.
String _fill(String key, List<String> values) =>
    (_words[key] ?? key).replaceAllMapped(_slot, (m) {
      final value = values[int.parse(m[1]!)];
      final forms = m[2]?.split('|');
      return forms == null ? value : _plural(value, forms);
    });

/// Two forms: one, other. Three forms (Arabic): one or two, 3 to 10, other.
String _plural(String value, List<String> forms) {
  final n = int.tryParse(value.replaceAll(',', '')) ?? 0;
  if (forms.length == 3) {
    if (n == 1 || n == 2) return forms[0];
    return n % 100 >= 3 && n % 100 <= 10 ? forms[1] : forms[2];
  }
  final one = n == 1 || (n == 0 && L10n.lang == AppLang.fr);
  return one ? forms.first : forms.last;
}

/// Drop-in replacement for [w.Text] that translates its string into the current language.
class Text extends StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    this.textScaler,
    this.strutStyle,
    this.textWidthBasis,
  });

  /// Rich text is passed through untouched (used for Arabic ayah text).
  static Widget rich(
    InlineSpan textSpan, {
    Key? key,
    TextStyle? style,
    TextAlign? textAlign,
    TextDirection? textDirection,
    int? maxLines,
    TextOverflow? overflow,
    bool? softWrap,
    TextScaler? textScaler,
    TextWidthBasis? textWidthBasis,
  }) =>
      w.Text.rich(textSpan, key: key, style: style, textAlign: textAlign, textDirection: textDirection, maxLines: maxLines, overflow: overflow, softWrap: softWrap, textScaler: textScaler, textWidthBasis: textWidthBasis);

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
  final TextScaler? textScaler;
  final StrutStyle? strutStyle;
  final TextWidthBasis? textWidthBasis;

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context); // rebuild when the language changes
    return w.Text(
      tr(data),
      style: style,
      textAlign: textAlign,
      textDirection: textDirection,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
      textScaler: textScaler,
      strutStyle: strutStyle,
      textWidthBasis: textWidthBasis,
    );
  }
}

// ───────────────────────── texts with values ─────────────────────────

/// Each English form and how it is translated. The first match is used, so a
/// narrow form stands before a wide one.
final _patterns = <(RegExp, String Function(Match))>[
  (RegExp(r'^Next alert: (\w+), (.+)$'), (m) => _fill('Next alert: {0}, {1}', [tr(m[1]!), _tokens(m[2]!)])),
  (RegExp(r'^Ayah (\d+) of (\d+)$'), (m) => _fill('Ayah {0} of {1}', [m[1]!, m[2]!])),
  (RegExp(r'^in (\d\d:\d\d:\d\d)$'), (m) => tr('in %s').replaceFirst('%s', m[1]!)),
  (RegExp(r'^Ends (.+)$'), (m) => _fill('Ends {0}', [_tokens(m[1]!)])),
  (RegExp(r'^Jamaat (.+)$'), (m) => _fill('Jamaat {0}', [_tokens(m[1]!)])),
  (RegExp(r'^Jumu’ah (.+)$'), (m) => _fill('Jumu’ah {0}', [_tokens(m[1]!)])),
  (RegExp(r'^Calculated (.+)$'), (m) => _fill('Calculated {0}', [_tokens(m[1]!)])),
  (RegExp(r'^Use (.+) for now$'), (m) => _fill('Use {0} for now', [_tokens(m[1]!)])),
  (RegExp(r'^(\d+) min after the azan$'), (m) => _fill('{0} min after the azan', [m[1]!])),
  (RegExp(r'^Middle of this night: (.+)$'), (m) => _fill('Middle of this night: {0}', [_tokens(m[1]!)])),
  (RegExp(r'^Sehri ends (.+), iftar (.+)$'), (m) => _fill('Sehri ends {0}, iftar {1}', [_tokens(m[1]!), _tokens(m[2]!)])),
  (RegExp(r'^until (.+)$'), (m) => _fill('until {0}', [tr(m[1]!)])),
  (RegExp(r'^Turn right (\d+)°$'), (m) => _fill('Turn right {0}°', [m[1]!])),
  (RegExp(r'^Turn left (\d+)°$'), (m) => _fill('Turn left {0}°', [m[1]!])),
  (RegExp(r'^Qibla is (\d+)° clockwise from North$'), (m) => _fill('Qibla is {0}° clockwise from North', [m[1]!])),
  (RegExp(r'^(\d+(?:\.\d+)?) m$'), (m) => _fill('{0} m', [m[1]!])),
  (RegExp(r'^(\d+) d$'), (m) => _fill('{0} d', [m[1]!])),
  (RegExp(r'^In (\d+) days$'), (m) => _fill('In {0} days', [m[1]!])),
  (RegExp(r'^Rounds completed: (\d+)$'), (m) => _fill('Rounds completed: {0}', [m[1]!])),
  (RegExp(r'^Downloading, (\d+) of (\d+)$'), (m) => _fill('Downloading, {0} of {1}', [m[1]!, m[2]!])),
  (RegExp(r'^Not finished, (\d+) of (\d+)$'), (m) => _fill('Not finished, {0} of {1}', [m[1]!, m[2]!])),
  (RegExp(r'^Total (\d+)$'), (m) => _fill('Total {0}', [m[1]!])),
  (RegExp(r'^Enter a number from 1 to (\d+)$'), (m) => _fill('Enter a number from 1 to {0}', [m[1]!])),
  (RegExp(r'^of (\d+)$'), (m) => _fill('of {0}', [m[1]!])),
  (RegExp(r'^(.+)  •  Ayah (\d+)$'), (m) => '${tr(m[1]!)}  •  ${_fill('Ayah {0}', [m[2]!])}'),
  (RegExp(r'^(.+) • Ayah (\d+)$'), (m) => '${tr(m[1]!)} • ${_fill('Ayah {0}', [m[2]!])}'),
  (RegExp(r'^(.+) (\d+:\d+)$'), (m) => '${tr(m[1]!)} ${m[2]}'),
  (RegExp(r'^From (.+), ayah (\d+)$'), (m) => _fill('From {0}, ayah {1}', [tr(m[1]!), m[2]!])),
  (RegExp(r'^Next on (.+)$'), (m) => _fill('Next on {0}', [tr(m[1]!)])),
  (RegExp(r'^On (\d.+)$'), (m) => _fill('On {0}', [tr(m[1]!)])),
  (RegExp(r'^(\d+ .+) every year, next (.+)$'), (m) => _fill('{0} every year, next {1}', [tr(m[1]!), tr(m[2]!)])),
  (RegExp(r'^Last saved (.+)$'), (m) => _fill('Last saved {0}', [tr(m[1]!)])),
  (RegExp(r'^Last updated (.+)$'), (m) => _fill('Last updated {0}', [tr(m[1]!)])),
  (RegExp(r'^(.+) is today$'), (m) => _fill('{0} is today', [tr(m[1]!)])),
  (RegExp(r'^(.+) is tonight$'), (m) => _fill('{0} is tonight', [tr(m[1]!)])),
  (RegExp(r'^(\d+) (.+) (\d+) AH\. Confirm with your local moon sighting\.$'), (m) => _fill('{0} {1} {2} AH. Confirm with your local moon sighting.', [m[1]!, tr(m[2]!), m[3]!])),
  (RegExp(r"^It's time for (.+)$"), (m) => _fill("It's time for {0}", [tr(m[1]!)])),
  (RegExp(r'^Continue from Surah (\d+), ayah (\d+)\.$'), (m) => _fill('Continue from Surah {0}, ayah {1}.', [m[1]!, m[2]!])),
  (RegExp(r'^Juz (\d+)$'), (m) => _fill('Juz {0}', [m[1]!])),
  (RegExp(r'^in (\d+) hours?$'), (m) => _fill('in {0} hours', [m[1]!])),
  (RegExp(r'^in (\d+) minutes?$'), (m) => _fill('in {0} minutes', [m[1]!])),
  (RegExp(r'^in (\d+) hours? (\d+) minutes?$'), (m) => _fill('in {0} hours {1} minutes', [m[1]!, m[2]!])),
  (RegExp(r'^Next prayer in (.+)$'), (m) => _fill('Next prayer in {0}', [tr(m[1]!)])),
  (RegExp(r'^([\d,]+) left to make up$'), (m) => _fill('{0} left to make up', [m[1]!])),
  (RegExp(r'^(\w+) left to make up$'), (m) => _fill('Qaza left: {0}', [tr(m[1]!)])),
  (RegExp(r'^([\d,]+) made up so far$'), (m) => _fill('{0} made up so far', [m[1]!])),
  (RegExp(r'^One (\w+) made up$'), (m) => _fill('One {0} made up', [tr(m[1]!)])),
  (RegExp(r'^([\d,]+) added to each prayer$'), (m) => _fill('{0} added to each prayer', [m[1]!])),
  (RegExp(r'^Adds ([\d,]+) to each prayer$'), (m) => _fill('Adds {0} to each prayer', [m[1]!])),
  (RegExp(r'^Adds ([\d,]+) to each prayer, with Witr$'), (m) => _fill('Adds {0} to each prayer, with Witr', [m[1]!])),
  (RegExp(r'^(\d+) of 5 prayed$'), (m) => _fill('{0} of 5 prayed', [m[1]!])),
  (RegExp(r'^(\d+) days?$'), (m) => _fill('{0} days', [m[1]!])),
  (RegExp(r'^(.+), in (\d+) days$'), (m) => _fill('{0}, in {1} days', [tr(m[1]!), m[2]!])),
  (RegExp(r'^Night of (.+) to (.+)$'), (m) => _fill('Night of {0} to {1}', [_tokens(m[1]!), _tokens(m[2]!)])),
  (RegExp(r'^(\d+) masajid within (\d+) km$'), (m) => _fill('{0} masajid within {1} km', [m[1]!, m[2]!])),
  (RegExp(r'^No masjid found within (\d+) km$'), (m) => _fill('No masjid found within {0} km', [m[1]!])),
  (RegExp(r'^Show within (\d+) km$'), (m) => _fill('Show within {0} km', [m[1]!])),
  (RegExp(r'^Nothing found for "(.+)"$'), (m) => _fill('Nothing found for "{0}"', [m[1]!])),
  (RegExp(r'^([\d,]+) hadiths?$'), (m) => _fill('{0} hadiths', [m[1]!])),
  (RegExp(r'^HadeethEnc\.com, hadith (\d+), version ([\d.]+)$'), (m) => _fill('HadeethEnc.com, hadith {0}, version {1}', [m[1]!, m[2]!])),
  (RegExp(r'^1 ayah$'), (m) => _fill('{0} ayahs', ['1'])),
  (RegExp(r'^Page (\d+)$'), (m) => _fill('Page {0}', [m[1]!])),
  (RegExp(r'^Enter a page from 1 to (\d+)$'), (m) => _fill('Enter a page from 1 to {0}', [m[1]!])),
  (RegExp(r'^(\w+): needs internet to load$'), (m) => _fill('{0}: needs internet to load', [tr(m[1]!)])),
  (RegExp(r'^(\w+): loading$'), (m) => _fill('{0}: loading', [tr(m[1]!)])),
  (RegExp(r'^No surah found for "(.+)"$'), (m) => _fill('No surah found for "{0}"', [m[1]!])),
  (RegExp(r'^(\d+) ayahs, (.+)$'), (m) => _fill('{0} ayahs', [m[1]!])),
  (RegExp(r'^(.+)\. (Meccan|Medinan), (\d+) ayahs$'), (m) => '${tr(m[2]!)}${tr(', ')}${_fill('{0} ayahs', [m[3]!])}'),
  (RegExp(r'^(.+), ayah (\d+)$'), (m) => '${tr(m[1]!)}${tr(', ')}${_fill('Ayah {0}', [m[2]!])}'),
  (RegExp(r'^Listen, (.+)$'), (m) => '${tr('Listen')}${tr(', ')}${m[1]}'),
  (RegExp(r'^Qibla is (\d+)° from true north$'), (m) => _fill('Qibla is {0}° from true north', [m[1]!])),
  (RegExp(r'^([\d,.]+) km$'), (m) => _fill('{0} km', [m[1]!])),
  (RegExp(r'^(\d+) ayahs$'), (m) => _fill('{0} ayahs', [m[1]!])),
  (RegExp(r'^(.+)  ·  (\d+) ayahs$'), (m) => _fill('{0} ayahs', [m[2]!])),
  (RegExp(r'^(.+)  ·  (Meccan|Medinan)  ·  (\d+) ayahs$'), (m) => '${tr(m[2]!)}  ·  ${_fill('{0} ayahs', [m[3]!])}'),
  (RegExp(r'^Listen • (.+)$'), (m) => '${tr('Listen')} • ${m[1]}'),
  (RegExp(r'^(\d+) MASAJID WITHIN (\d+) KM$'), (m) => _fill('{0} masajid within {1} km', [m[1]!, m[2]!])),
  (RegExp(r'^(\d+)/5 prayed$'), (m) => _fill('{0}/5 prayed', [m[1]!])),
  (RegExp(r'^(\d+) prayed, (\d+) qaza$'), (m) => _fill('{0} prayed, {1} qaza', [m[1]!, m[2]!])),
  (RegExp(r'^(\d+)-day streak$'), (m) => _fill('{0}-day streak', [m[1]!])),
  (RegExp(r'^Mark one prayer today to make it (\d+) days\.$'), (m) => _fill('Mark one prayer today to make it {0} days.', [m[1]!])),
  (RegExp(r'^([\d,]+) streak$'), (m) => _fill('{0} streak', [m[1]!])),
  (RegExp(r'^([\d,]+) prayers?$'), (m) => _fill('{0} prayers', [m[1]!])),
  (RegExp(r'^([\d,]+) prayers? in total$'), (m) => _fill('{0} prayers in total', [m[1]!])),
  (RegExp(r'^(\d+) rakats$'), (m) => _fill('{0} rakats', [m[1]!])),
  (RegExp(r'^Darul Uloom Deoband, fatwa ([\d/]+)$'), (m) => _fill('Darul Uloom Deoband, fatwa {0}', [m[1]!])),
  (RegExp(r'^Place (\d+) on the leaderboard$'), (m) => _fill('Place {0} on the leaderboard', [m[1]!])),
  (RegExp(r'^(.+) · (Hanafi|Standard) Asr\. Change in Settings\. Times can differ from your local masjid by a few minutes\.$'), (m) => _fill('{0} · {1} Asr. Change in Settings. Times can differ from your local masjid by a few minutes.', [_tokens(m[1]!), tr(m[2]!)])),
];

/// Words that may stand inside a date or a time.
const _dateWords = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December',
  'Jan', 'Feb', 'Mar', 'Apr', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Awwal', 'Jumada al-Thani',
  'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhul Qadah', 'Dhul Hijjah',
  'AH', 'Today', 'Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha',
];

final _tokenRe = RegExp('\\b(${(_dateWords.toList()..sort((a, b) => b.length.compareTo(a.length))).map(RegExp.escape).join('|')})\\b');
