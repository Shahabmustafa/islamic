import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;

/// Languages the whole app (UI + Quran/dua translation) is available in.
enum AppLang {
  en('en', 'English', 'English'),
  ur('ur', 'اردو', 'Urdu');

  const AppLang(this.code, this.native, this.english);
  final String code;
  final String native;
  final String english;

  Locale get locale => Locale(code);

  /// The name in the language of the app, under [native]. Null for the language
  /// in use, where it would repeat the title. Never translate [native] itself:
  /// it is how someone finds their own language.
  String? get subtitle => this == L10n.lang ? null : tr(english);
  static AppLang fromCode(String? c) => AppLang.values.firstWhere((l) => l.code == c, orElse: () => AppLang.en);
}

class L10n {
  L10n._();
  static AppLang lang = AppLang.en;
  static bool get isUr => lang == AppLang.ur;
}

/// Upper-case for English headings; Urdu has no case, so it is just translated.
String trUpper(String s) => L10n.isUr ? tr(s) : s.toUpperCase();

/// Translate a UI string. English is the source text, so anything unknown is returned unchanged.
String tr(String s) {
  if (L10n.lang == AppLang.en) return s;
  final exact = _ur[s] ?? _tok[s];
  if (exact != null) return exact;
  for (final p in _patterns) {
    final m = p.$1.firstMatch(s);
    if (m != null) return _tokens(p.$2(m));
  }
  return _tokens(s);
}

extension TrX on BuildContext {
  /// Translate and subscribe this widget to language changes.
  String tr(String s) {
    Localizations.localeOf(this);
    return _trImpl(s);
  }
}

String _trImpl(String s) => tr(s);

/// Date-like strings (short, with digits): swap month / weekday / era words.
String _tokens(String s) {
  if (s.length > 48 || !RegExp(r'\d').hasMatch(s)) return s;
  return s.replaceAllMapped(_tokenRe, (m) => _tok[m[0]!] ?? m[0]!);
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

// ───────────────────────── dictionary ─────────────────────────

final _patterns = <(RegExp, String Function(Match))>[
  (RegExp(r'^Next alert: (\w+), (.+)$'), (m) => 'اگلی اطلاع: ${tr(m[1]!)}، ${m[2]}'),
  (RegExp(r'^Ayah (\d+) of (\d+)$'), (m) => 'آیت ${m[1]} از ${m[2]}'),
  (RegExp(r'^in (\d\d:\d\d:\d\d)$'), (m) => '${m[1]} میں'),
  (RegExp(r'^Ends (.+)$'), (m) => '${m[1]} پر ختم'),
  (RegExp(r'^Jamaat (.+)$'), (m) => 'جماعت ${m[1]}'),
  (RegExp(r'^Jumu’ah (.+)$'), (m) => 'جمعہ ${m[1]}'),
  (RegExp(r'^Calculated (.+)$'), (m) => 'حساب سے ${m[1]}'),
  (RegExp(r'^Use (.+) for now$'), (m) => 'ابھی ${m[1]} رکھیں'),
  (RegExp(r'^(\d+) min after the azan$'), (m) => 'اذان کے ${m[1]} منٹ بعد'),
  (RegExp(r'^Middle of this night: (.+)$'), (m) => 'آج رات کا نصف: ${m[1]}'),
  (RegExp(r'^Sehri ends (.+), iftar (.+)$'), (m) => 'سحری ختم ${m[1]}، افطار ${m[2]}'),
  (RegExp(r'^until (.+)$'), (m) => '${tr(m[1]!)} تک'),
  (RegExp(r'^Turn right (\d+)°$'), (m) => 'دائیں مڑیں ${m[1]}°'),
  (RegExp(r'^Turn left (\d+)°$'), (m) => 'بائیں مڑیں ${m[1]}°'),
  (RegExp(r'^Qibla is (\d+)° clockwise from North$'), (m) => 'قبلہ شمال سے ${m[1]}° گھڑی کی سمت میں ہے'),
  (RegExp(r'^(\d+(?:\.\d+)?) m$'), (m) => '${m[1]} میٹر'),
  (RegExp(r'^(\d+) d$'), (m) => '${m[1]} دن'),
  (RegExp(r'^In (\d+) days$'), (m) => '${m[1]} دن بعد'),
  (RegExp(r'^Rounds completed: (\d+)$'), (m) => 'مکمل چکر: ${m[1]}'),
  (RegExp(r'^Downloading, (\d+) of (\d+)$'), (m) => 'ڈاؤن لوڈ ہو رہی ہے، ${m[2]} میں سے ${m[1]}'),
  (RegExp(r'^Total (\d+)$'), (m) => 'کل ${m[1]}'),
  (RegExp(r'^Enter a number from 1 to (\d+)$'), (m) => '1 سے ${m[1]} تک کوئی تعداد درج کریں'),
  (RegExp(r'^of (\d+)$'), (m) => '${m[1]} میں سے'),
  (RegExp(r'^(.+)  •  Ayah (\d+)$'), (m) => '${m[1]}  •  آیت ${m[2]}'),
  (RegExp(r'^(.+) • Ayah (\d+)$'), (m) => '${m[1]} • آیت ${m[2]}'),
  (RegExp(r'^From (.+), ayah (\d+)$'), (m) => '${m[1]} سے، آیت ${m[2]}'),
  (RegExp(r'^Next on (.+)$'), (m) => 'اگلی بار ${tr(m[1]!)} کو'),
  (RegExp(r'^On (\d.+)$'), (m) => '${tr(m[1]!)} کو'),
  (RegExp(r'^(\d+ .+) every year, next (.+)$'), (m) => 'ہر سال ${tr(m[1]!)}، اگلی بار ${tr(m[2]!)}'),
  (RegExp(r'^Last saved (.+)$'), (m) => 'آخری بار محفوظ: ${tr(m[1]!)}'),
  (RegExp(r'^Last updated (.+)$'), (m) => 'آخری تبدیلی: ${tr(m[1]!)}'),
  (RegExp(r'^(.+) is today$'), (m) => 'آج ${tr(m[1]!)} ہے'),
  (RegExp(r'^(.+) is tonight$'), (m) => 'آج رات ${tr(m[1]!)} ہے'),
  (
    RegExp(r'^(\d+) (.+) (\d+) AH\. Confirm with your local moon sighting\.$'),
    (m) => '${m[1]} ${tr(m[2]!)} ${m[3]}ھ۔ مقامی رویتِ ہلال سے تصدیق کر لیں۔'
  ),
  (RegExp(r"^It's time for (.+)$"), (m) => '${tr(m[1]!)} کا وقت ہو گیا'),
  (RegExp(r'^Continue from Surah (\d+), ayah (\d+)\.$'), (m) => 'سورۃ ${m[1]}، آیت ${m[2]} سے جاری رکھیں۔'),
  (RegExp(r'^Juz (\d+)$'), (m) => 'پارہ ${m[1]}'),
  (RegExp(r'^in less than a minute$'), (m) => 'ایک منٹ سے کم میں'),
  (RegExp(r'^in (\d+) hours?$'), (m) => '${m[1]} گھنٹے میں'),
  (RegExp(r'^in (\d+) minutes?$'), (m) => '${m[1]} منٹ میں'),
  (RegExp(r'^in (\d+) hours? (\d+) minutes?$'), (m) => '${m[1]} گھنٹے ${m[2]} منٹ میں'),
  (RegExp(r'^Next prayer in (.+)$'), (m) => 'اگلی نماز · ${tr(m[1]!)}'),
  (RegExp(r'^([\d,]+) left to make up$'), (m) => '${m[1]} قضا باقی'),
  (RegExp(r'^(\w+) left to make up$'), (m) => '${tr(m[1]!)} کی باقی قضا'),
  (RegExp(r'^([\d,]+) made up so far$'), (m) => 'اب تک ${m[1]} ادا کیں'),
  (RegExp(r'^One (\w+) made up$'), (m) => '${tr(m[1]!)} کی ایک قضا ادا ہو گئی'),
  (RegExp(r'^([\d,]+) added to each prayer$'), (m) => 'ہر نماز میں ${m[1]} شامل ہو گئیں'),
  (RegExp(r'^Adds ([\d,]+) to each prayer$'), (m) => 'ہر نماز میں ${m[1]} شامل ہوں گی'),
  (RegExp(r'^Adds ([\d,]+) to each prayer, with Witr$'), (m) => 'وتر سمیت ہر نماز میں ${m[1]} شامل ہوں گی'),
  (RegExp(r'^(\d+) of 5 prayed$'), (m) => '5 میں سے ${m[1]} ادا کیں'),
  (RegExp(r'^(\d+) days$'), (m) => '${m[1]} دن'),
  (RegExp(r'^(.+), in (\d+) days$'), (m) => '${tr(m[1]!)}، ${m[2]} دن بعد'),
  (RegExp(r'^Night of (.+) to (.+)$'), (m) => '${m[1]} اور ${m[2]} کی درمیانی رات'),
  (RegExp(r'^(\d+) masajid within (\d+) km$'), (m) => '${m[2]} کلومیٹر کے اندر ${m[1]} مساجد'),
  (RegExp(r'^No masjid found within (\d+) km$'), (m) => '${m[1]} کلومیٹر کے اندر کوئی مسجد نہیں ملی'),
  (RegExp(r'^Show within (\d+) km$'), (m) => '${m[1]} کلومیٹر تک دکھائیں'),
  (
    RegExp(r'^Nothing found for "(.+)"$'),
    (m) => '"${m[1]}" کے لیے کچھ نہیں ملا',
  ),
  (RegExp(r'^1 ayah$'), (m) => '1 آیت'),
  (RegExp(r'^Page (\d+)$'), (m) => 'صفحہ ${m[1]}'),
  (
    RegExp(r'^Enter a page from 1 to (\d+)$'),
    (m) => '1 سے ${m[1]} تک صفحہ لکھیں',
  ),
  (
    RegExp(r'^(\w+): needs internet to load$'),
    (m) => '${tr(m[1]!)}: لوڈ کرنے کے لیے انٹرنیٹ چاہیے',
  ),
  (RegExp(r'^(\w+): loading$'), (m) => '${tr(m[1]!)}: لوڈ ہو رہا ہے'),
  (RegExp(r'^No surah found for "(.+)"$'), (m) => '"${m[1]}" کے لیے کوئی سورۃ نہیں ملی'),
  (RegExp(r'^(\d+) ayahs, (.+)$'), (m) => '${m[1]} آیات'),
  (RegExp(r'^(.+)\. (Meccan|Medinan), (\d+) ayahs$'), (m) => '${m[2] == 'Meccan' ? 'مکی' : 'مدنی'}، ${m[3]} آیات'),
  (RegExp(r'^(.+), ayah (\d+)$'), (m) => '${m[1]}، آیت ${m[2]}'),
  (RegExp(r'^Listen, (.+)$'), (m) => 'سنیں، ${m[1]}'),
  (RegExp(r'^Qibla is (\d+)° from true north$'), (m) => 'قبلہ حقیقی شمال سے ${m[1]}° پر ہے'),
  (RegExp(r'^([\d,.]+) km$'), (m) => '${m[1]} کلومیٹر'),
  (RegExp(r'^(\d+) ayahs$'), (m) => '${m[1]} آیات'),
  (RegExp(r'^(.+)  ·  (\d+) ayahs$'), (m) => '${m[2]} آیات'),
  (RegExp(r'^(.+)  ·  (Meccan|Medinan)  ·  (\d+) ayahs$'), (m) => '${m[2] == 'Meccan' ? 'مکی' : 'مدنی'}  ·  ${m[3]} آیات'),
  (RegExp(r'^Listen • (.+)$'), (m) => 'سنیں • ${m[1]}'),
  (RegExp(r'^(\d+) MASAJID WITHIN (\d+) KM$'), (m) => '${m[2]} کلومیٹر کے اندر ${m[1]} مساجد'),
  (RegExp(r'^(\d+)/5 prayed$'), (m) => '${m[1]}/5 ادا کیں'),
  (RegExp(r'^(\d+)-day streak$'), (m) => '${m[1]} دن کا تسلسل'),
  (RegExp(r'^Mark all five today to make it (\d+) days\.$'), (m) => 'آج کی پانچوں نمازوں پر نشان لگائیں تو ${m[1]} دن ہو جائیں گے۔'),
  (
    RegExp(r'^Not marked in time: (.+)\. If you prayed on time, tick it above\.$'),
    (m) => 'وقت پر نشان نہیں لگا: ${m[1]!.split(', ').map(tr).join('، ')}۔ اگر وقت پر ادا کی تھی تو اوپر نشان لگا دیں۔'
  ),
  (RegExp(r'^Not marked yesterday: (.+)\.$'), (m) => 'کل نشان نہیں لگا: ${m[1]!.split(', ').map(tr).join('، ')}۔'),
  (RegExp(r'^Enter the (silver|gold) price to see the nisab\.$'), (m) => 'نصاب دیکھنے کے لیے ${m[1] == 'silver' ? 'چاندی' : 'سونے'} کی قیمت درج کریں۔'),
  (
    RegExp(r'^(.+) · (Hanafi|Standard) Asr\. Change in Settings\. Times can differ from your local masjid by a few minutes\.$'),
    (m) => '${m[1]} · ${m[2] == 'Hanafi' ? 'حنفی' : 'معیاری'} عصر۔ ترتیبات میں تبدیل کریں۔ اوقات آپ کی مقامی مسجد سے چند منٹ مختلف ہو سکتے ہیں۔'
  ),
];

const _tok = <String, String>{
  'Monday': 'پیر', 'Tuesday': 'منگل', 'Wednesday': 'بدھ', 'Thursday': 'جمعرات', 'Friday': 'جمعہ', 'Saturday': 'ہفتہ', 'Sunday': 'اتوار',
  'Mon': 'پیر', 'Tue': 'منگل', 'Wed': 'بدھ', 'Thu': 'جمعرات', 'Fri': 'جمعہ', 'Sat': 'ہفتہ', 'Sun': 'اتوار',
  'January': 'جنوری', 'February': 'فروری', 'March': 'مارچ', 'April': 'اپریل', 'May': 'مئی', 'June': 'جون', 'July': 'جولائی', 'August': 'اگست',
  'September': 'ستمبر', 'October': 'اکتوبر', 'November': 'نومبر', 'December': 'دسمبر',
  'Jan': 'جنوری', 'Feb': 'فروری', 'Mar': 'مارچ', 'Apr': 'اپریل', 'Jun': 'جون', 'Jul': 'جولائی', 'Aug': 'اگست', 'Sep': 'ستمبر', 'Oct': 'اکتوبر', 'Nov': 'نومبر', 'Dec': 'دسمبر',
  'Muharram': 'محرم', 'Safar': 'صفر', 'Rabi al-Awwal': 'ربیع الاول', 'Rabi al-Thani': 'ربیع الثانی', 'Jumada al-Awwal': 'جمادی الاول',
  'Jumada al-Thani': 'جمادی الثانی', 'Rajab': 'رجب', 'Shaban': 'شعبان', 'Ramadan': 'رمضان', 'Shawwal': 'شوال', 'Dhul Qadah': 'ذوالقعدہ', 'Dhul Hijjah': 'ذوالحجہ',
  'AH': 'ھ', 'Today': 'آج',
  'Fajr': 'فجر', 'Sunrise': 'طلوعِ آفتاب', 'Dhuhr': 'ظہر', 'Asr': 'عصر', 'Maghrib': 'مغرب', 'Isha': 'عشاء',
};

final _tokenRe = RegExp('\\b(${(_tok.keys.toList()..sort((a, b) => b.length.compareTo(a.length))).map(RegExp.escape).join('|')})\\b');

const _ur = <String, String>{
  // shared
  'Current location': 'موجودہ مقام', 'Clear search': 'تلاش صاف کریں', 'Next': 'اگلی', 'Now': 'ابھی', 'Open settings': 'سیٹنگز کھولیں',
  'Previous ayah': 'پچھلی آیت', 'Next ayah': 'اگلی آیت', 'Play': 'چلائیں', 'Pause': 'روکیں', 'Stop recitation': 'تلاوت بند کریں',
  'Previous name': 'پچھلا نام', 'Next name': 'اگلا نام', 'Listen to all 99 names': 'تمام 99 نام سنیں', 'Or tap a name to hear it': 'یا کسی نام کو چھو کر سنیں',
  'Could not play the audio. Please try again.': 'آواز نہیں چل سکی۔ دوبارہ کوشش کریں۔',
  'Previous day': 'پچھلا دن', 'Next day': 'اگلا دن', 'Previous month': 'پچھلا مہینہ', 'Next month': 'اگلا مہینہ', 'Decrease': 'کم کریں', 'Increase': 'بڑھائیں',
  'Assalamu alaikum': 'السلام علیکم', 'Asr: Hanafi': 'عصر: حنفی',
  'Check the spelling, or search by number, such as 36.': 'ہجے دیکھیں، یا نمبر سے تلاش کریں، جیسے 36۔',
  'Open Quran': 'قرآن کھولیں', 'Could not load masajid': 'مساجد لوڈ نہیں ہو سکیں', 'Masjid (name not known)': 'مسجد (نام معلوم نہیں)',
  'Distance in km': 'فاصلہ (کلومیٹر)',
  'Some masajid are not on the map yet.': 'کچھ مساجد ابھی نقشے پر موجود نہیں۔', 'Add a missing masjid': 'مسجد شامل کریں',
  'Distance to Makkah': 'مکہ مکرمہ تک فاصلہ', 'Enter a number, for example 1500.50': 'ایک عدد لکھیں، مثلاً 1500.50',
  'Next prayer with live countdown': 'اگلی نماز اور لائیو کاؤنٹ ڈاؤن', 'Hijri adjustment': 'ہجری تاریخ کی تبدیلی',
  'Try another word, or clear the search.': 'کوئی اور لفظ آزمائیں، یا تلاش صاف کریں۔',
  'Search city': 'شہر تلاش کریں', 'No city found': 'کوئی شہر نہیں ملا',
  // navigation
  'Home': 'ہوم', 'Quran': 'قرآن', 'Prayer': 'نماز', 'Qibla': 'قبلہ', 'Masjid': 'مسجد',
  // prayers
  'Fajr': 'فجر', 'Sunrise': 'طلوعِ آفتاب', 'Dhuhr': 'ظہر', 'Asr': 'عصر', 'Maghrib': 'مغرب', 'Isha': 'عشاء',
  'in %s': '%s میں', 'NEXT PRAYER': 'اگلی نماز', 'NOW': 'ابھی', 'Prayer times': 'اوقاتِ نماز',
  // home
  'Assalamu Alaikum · Good morning': 'السلام علیکم · صبح بخیر',
  'Assalamu Alaikum · Good afternoon': 'السلام علیکم · دوپہر بخیر',
  'Assalamu Alaikum · Good evening': 'السلام علیکم · شام بخیر',
  'Assalamu Alaikum · Good night': 'السلام علیکم · شب بخیر',
  'Tahajjud time · Peace be with you': 'تہجد کا وقت · آپ پر سلامتی ہو',
  'Continue reading': 'پڑھنا جاری رکھیں', 'Verse of the day': 'آج کی آیت', 'Tools': 'سہولیات',
  'Masnoon duas': 'مسنون دعائیں', 'Daily supplications': 'روزمرہ کی دعائیں', 'Tasbih': 'تسبیح', 'Dhikr counter': 'ذکر کی گنتی',
  '99 Names': '99 نام', 'Asma ul-Husna': 'اسماء الحسنیٰ', 'Hijri calendar': 'ہجری کیلنڈر', 'Islamic events': 'اسلامی تقریبات',
  'Zakat calculator': 'زکوٰۃ کیلکولیٹر', 'Nisab and amount due': 'نصاب اور واجب رقم',
  "Today's prayers": 'آج کی نمازیں', 'Tap a prayer when you have prayed it': 'نماز ادا کرنے کے بعد اس پر ٹیپ کریں',
  'All five prayers done. Alhamdulillah!': 'پانچوں نمازیں ادا ہو گئیں۔ الحمدللہ!',
  'No streak': 'ابھی کوئی تسلسل نہیں', 'Streak broken': 'تسلسل ٹوٹ گیا',
  'Mark all five prayers in a day to start one.': 'شروع کرنے کے لیے ایک دن کی پانچوں نمازوں پر نشان لگائیں۔',
  'Yesterday’s Isha is not marked yet. Its time lasts until Fajr.': 'کل کی عشاء پر ابھی نشان نہیں لگا۔ اس کا وقت فجر تک ہے۔',
  'I prayed on time': 'میں نے وقت پر ادا کی تھی', 'Mark Isha': 'عشاء پر نشان لگائیں',
  'Coming up': 'آنے والا', 'Dua of the day': 'آج کی دعا',
  "Jumu'ah Mubarak": 'جمعہ مبارک', 'Send blessings upon the Prophet ﷺ, read Surah Al-Kahf': 'نبی ﷺ پر درود بھیجیں، سورۃ الکہف پڑھیں',
  'Read Surah Al-Kahf': 'سورۃ الکہف پڑھیں', 'Today': 'آج', 'Tomorrow': 'کل',
  // quran
  'Surah': 'سورۃ', 'Juz': 'پارہ', 'Bookmarks': 'نشانات', 'Search by name or number': 'نام یا نمبر سے تلاش کریں', 'No surah found': 'کوئی سورۃ نہیں ملی',
  'Nothing saved yet': 'ابھی کچھ محفوظ نہیں', 'Tap any ayah while reading and choose Bookmark.': 'پڑھتے ہوئے کسی آیت پر ٹیپ کریں اور نشان لگائیں۔',
  'Arabic': 'عربی', 'Translation': 'ترجمہ', 'Play from this ayah': 'اس آیت سے سنیں', 'Remove bookmark': 'نشان ہٹائیں', 'Bookmark': 'نشان لگائیں',
  'Copy ayah with translation': 'ترجمے کے ساتھ آیت کاپی کریں', 'Copied': 'کاپی ہو گیا', 'Display settings': 'ڈسپلے کی ترتیبات',
  'Display & recitation': 'ڈسپلے اور تلاوت', 'Arabic text size': 'عربی متن کا سائز', 'Translation text size': 'ترجمے کا سائز',
  'Urdu translation (Fateh Muhammad Jalandhry)': 'اردو ترجمہ (فتح محمد جالندھری)', 'English translation (Sahih International)': 'انگریزی ترجمہ (صحیح انٹرنیشنل)',
  'Reciter': 'قاری', 'Copy': 'کاپی',
  // prayer / location
  'Choose location': 'مقام منتخب کریں', 'Use my current location': 'میرا موجودہ مقام استعمال کریں', 'Or pick a city': 'یا شہر منتخب کریں',
  'Finding your location': 'آپ کا مقام تلاش ہو رہا ہے',
  'Try the nearest larger city, or use your current location.': 'قریبی بڑا شہر آزمائیں، یا اپنا موجودہ مقام استعمال کریں۔',
  // masjid times
  'Match my masjid': 'میری مسجد کے مطابق', 'Move prayer times, add jamaat and Jumu’ah': 'اوقات آگے پیچھے کریں، جماعت اور جمعہ کا وقت لکھیں',
  'You moved some prayer times': 'آپ نے کچھ اوقات بدلے ہوئے ہیں',
  'Move a time by up to 30 minutes. Alerts and the home screen widget follow it.': 'وقت 30 منٹ تک آگے پیچھے کریں۔ اطلاعات اور ہوم اسکرین ویجٹ بھی اسی کے مطابق چلیں گے۔',
  'A prayer offered before its time does not count. Go earlier only if your masjid’s timetable does.':
      'وقت سے پہلے پڑھی گئی نماز ادا نہیں ہوتی۔ وقت صرف تب پہلے کریں جب آپ کی مسجد کے نقشے میں ایسا ہو۔',
  'Back to calculated times': 'حساب والے اوقات پر واپس', 'Jamaat times': 'جماعت کے اوقات',
  'Masajid change these through the year, so update them when yours does.': 'مساجد سال بھر یہ اوقات بدلتی ہیں، اس لیے آپ کی مسجد بدلے تو یہاں بھی بدل دیں۔',
  'Jumu’ah': 'جمعہ', 'Right after the azan': 'اذان کے فوراً بعد', 'Remove time': 'وقت ہٹائیں',
  'Outside today’s time for this prayer. Please check it.': 'یہ آج اس نماز کے وقت سے باہر ہے۔ براہ کرم دیکھ لیں۔',
  'A jamaat time in red is outside the time of its prayer. Check your masjid’s new time.': 'سرخ رنگ والا جماعت کا وقت اپنی نماز کے وقت سے باہر ہے۔ مسجد کا نیا وقت معلوم کریں۔',
  // sehri, iftar and the end of each prayer
  'Sehri and iftar': 'سحری اور افطار', 'Sehri ends': 'سحری ختم', 'Iftar': 'افطار', 'Whole year': 'پورا سال',
  'Sehri and iftar for every day': 'ہر دن کی سحری اور افطار', 'Today’s fast': 'آج کا روزہ', 'Tomorrow’s fast': 'کل کا روزہ',
  'Go to Ramadan': 'رمضان دیکھیں', 'Date': 'تاریخ',
  'Times are calculated for your city. Stop eating a few minutes early. Hijri dates can differ by a day from local moon sighting.':
      'اوقات آپ کے شہر کے حساب سے ہیں۔ کھانا چند منٹ پہلے بند کر دیں۔ ہجری تاریخ مقامی رویتِ ہلال سے ایک دن مختلف ہو سکتی ہے۔',
  'When each prayer ends': 'ہر نماز کا آخری وقت', 'The rule used here, with sources': 'یہاں استعمال ہونے والا اصول، حوالوں کے ساتھ', 'Sources': 'حوالے',
  'Ends at sunrise.': 'طلوعِ آفتاب پر ختم ہوتی ہے۔',
  'Ends when Asr begins. This follows your Hanafi Asr setting.': 'عصر شروع ہونے پر ختم ہوتی ہے۔ یہ آپ کی حنفی عصر کی ترتیب کے مطابق ہے۔',
  'Ends at sunset. Delaying it until the sun turns pale is disliked.': 'غروبِ آفتاب پر ختم ہوتی ہے۔ سورج زرد پڑنے تک دیر کرنا مکروہ ہے۔',
  'Ends when twilight is over and Isha begins. Many scholars count from the red twilight, which ends a little earlier.':
      'شفق ختم ہونے اور عشاء شروع ہونے پر ختم ہوتی ہے۔ بہت سے علماء سرخ شفق کا اعتبار کرتے ہیں جو کچھ پہلے ختم ہو جاتی ہے۔',
  'Ends when Fajr begins, in the Hanafi school. Delaying it past the middle of the night without a reason is disliked.':
      'حنفی مسلک میں فجر شروع ہونے پر ختم ہوتی ہے۔ بلا عذر آدھی رات کے بعد تک دیر کرنا مکروہ ہے۔',
  'Sehri ends when Fajr begins. Iftar is at sunset. Moving a prayer to match your masjid never makes sehri later or iftar earlier.':
      'سحری فجر شروع ہونے پر ختم ہوتی ہے۔ افطار غروبِ آفتاب پر ہے۔ مسجد کے مطابق وقت بدلنے سے سحری کبھی دیر سے اور افطار کبھی جلدی نہیں ہوتی۔',
  'Prayer times: Sahih Muslim 612. It gives the time of Isha as up to the middle of the night.': 'نماز کے اوقات: صحیح مسلم 612۔ اس میں عشاء کا وقت آدھی رات تک بیان ہوا ہے۔',
  'Isha until Fajr: al-Shurunbulali, Maraqi al-Falah; Durr al-Mukhtar with Radd al-Muhtar 1/361.': 'عشاء فجر تک: شرنبلالی، مراقی الفلاح؛ در مختار مع رد المحتار 1/361۔',
  'Sehri: Quran 2:187. Iftar: Sahih al-Bukhari 1954.': 'سحری: قرآن 2:187۔ افطار: صحیح بخاری 1954۔',
  'Times are calculated and can be off by a minute or two, so stop eating a few minutes early and do not leave a prayer to its last minutes. For your own case, ask a scholar you trust.':
      'اوقات حساب سے ہیں اور ایک دو منٹ کا فرق ہو سکتا ہے، اس لیے کھانا چند منٹ پہلے بند کر دیں اور نماز کو آخری وقت تک نہ چھوڑیں۔ اپنے مسئلے کے لیے کسی معتمد عالم سے پوچھیں۔',
  // qibla
  'Turn right': 'دائیں مڑیں', 'Turn left': 'بائیں مڑیں', 'Compass accuracy is low': 'کمپاس کی درستگی کم ہے',
  'Qibla bearing': 'قبلے کی سمت', 'Distance to Kaaba': 'کعبہ تک فاصلہ', 'from true north': 'حقیقی شمال سے', 'Makkah': 'مکہ مکرمہ',
  'You are facing the Qibla': 'آپ کا رخ قبلے کی طرف ہے', 'Compass sensor not available on this device.': 'اس ڈیوائس میں کمپاس سینسر موجود نہیں۔',
  'A live compass needs a phone with a magnetic sensor.': 'لائیو کمپاس کے لیے مقناطیسی سینسر والا فون درکار ہے۔',
  'Keep the phone flat and away from metal or magnets. If the direction drifts, move the phone in a figure-8 to calibrate the compass.':
      'فون کو سیدھا رکھیں اور دھات یا مقناطیس سے دور رکھیں۔ سمت بدلنے لگے تو فون کو 8 کی شکل میں گھمائیں۔',
  // masjid
  'Near me': 'میرے قریب', 'Finding masajid…': 'مساجد تلاش ہو رہی ہیں…', 'SEARCHING': 'تلاش جاری ہے', 'Try again': 'دوبارہ کوشش کریں',
  'No masjid found here. Try a larger distance.': 'یہاں کوئی مسجد نہیں ملی۔ زیادہ فاصلہ آزمائیں۔', 'Directions': 'راستہ', 'Could not open maps': 'نقشہ نہیں کھل سکا',
  'Could not get location': 'مقام حاصل نہیں ہو سکا', 'OpenStreetMap contributors': 'اوپن اسٹریٹ میپ کے معاونین',
  'Could not load nearby masajid. Check your internet connection and try again.': 'قریبی مساجد لوڈ نہیں ہو سکیں۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔',
  // location / audio errors
  'Location services are turned off. Turn them on or pick a city.': 'لوکیشن سروس بند ہے۔ اسے آن کریں یا شہر منتخب کریں۔',
  'Location permission was denied. You can pick a city instead.': 'لوکیشن کی اجازت نہیں دی گئی۔ آپ شہر منتخب کر سکتے ہیں۔',
  'Location permission is blocked. Enable it in system settings or pick a city.': 'لوکیشن کی اجازت بلاک ہے۔ سسٹم سیٹنگز میں آن کریں یا شہر منتخب کریں۔',
  'Could not get your location. Please pick a city instead.': 'آپ کا مقام حاصل نہیں ہو سکا۔ براہ کرم شہر منتخب کریں۔',
  'Could not load the recitation. Please check your internet connection.': 'تلاوت لوڈ نہیں ہو سکی۔ انٹرنیٹ چیک کریں۔',
  'Reciter photos': 'قراء کی تصاویر', 'From Wikimedia Commons, cropped.': 'وکی میڈیا کامنز سے، تراشی ہوئی۔',
  // mushaf, search, tafseer and more translations
  'Mushaf': 'مصحف',
  'Mushaf page': 'مصحف کا صفحہ',
  'Go to page': 'صفحے پر جائیں',
  'Open': 'کھولیں',
  'The mushaf could not be opened': 'مصحف نہیں کھل سکا',
  'You can still read every surah from the Quran tab.':
      'آپ قرآن ٹیب سے ہر سورۃ پڑھ سکتے ہیں۔',
  'Search a surah or any words': 'سورۃ یا کوئی بھی الفاظ تلاش کریں',
  'Searching': 'تلاش جاری ہے',
  'Search is not working': 'تلاش کام نہیں کر رہی',
  'Close the app, open it again and try once more.':
      'ایپ بند کر کے دوبارہ کھولیں اور پھر آزمائیں۔',
  'Try fewer words, or a number such as 36 or 2:255.':
      'کم الفاظ لکھیں، یا نمبر جیسے 36 یا 2:255۔',
  'Tafseer': 'تفسیر',
  'Loading tafseer': 'تفسیر لوڈ ہو رہی ہے',
  'Loading': 'لوڈ ہو رہا ہے',
  'This tafseer has no note on this ayah.':
      'اس تفسیر میں اس آیت پر کوئی حاشیہ نہیں۔',
  'Could not load the tafseer': 'تفسیر لوڈ نہیں ہو سکی',
  'It needs internet the first time. After that it stays on your phone.':
      'پہلی بار انٹرنیٹ درکار ہے۔ اس کے بعد یہ آپ کے فون میں رہتی ہے۔',
  'Source': 'ماخذ',
  'version': 'ورژن',
  'Pashto': 'پشتو',
  'Urdu': 'اردو',
  'English': 'انگریزی',
  'SubhanAllah': 'سبحان اللہ', 'Alhamdulillah': 'الحمد للہ', 'Allahu Akbar': 'اللہ اکبر', 'Astaghfirullah': 'استغفر اللہ',
  'Durood': 'درود', 'La ilaha illallah': 'لا الٰہ الا اللہ',
  'Persian': 'فارسی',
  'Abu Zakaria Abdussalam': 'ابو زکریا عبدالسلام',
  'Rowwad Translation Center': 'رواد ترجمہ سینٹر',
  'Muhammad Junagarhi': 'محمد جوناگڑھی', 'Hilali and Khan': 'ہلالی اور خان',
  'Notes in the Muhammad Junagarhi edition': 'محمد جوناگڑھی ایڈیشن کے حواشی',
  'Al-Mukhtasar, Tafsir Center for Quranic Studies':
      'المختصر، مرکز تفسیر للدراسات القرآنیہ',
  'Translations': 'ترجمے',
  'Translations and tafseer': 'ترجمے اور تفسیر',
  'More translations and tafseer': 'مزید ترجمے اور تفسیر',
  'Pashto, Persian and others': 'پشتو، فارسی اور دیگر',
  'Tap an ayah while reading and choose Tafseer.':
      'پڑھتے ہوئے کسی آیت پر ٹیپ کریں اور تفسیر چنیں۔',
  'From QuranEnc.com, shown unchanged. Each surah needs internet the first time and then stays on your phone.':
      'QuranEnc.com سے، بغیر کسی تبدیلی کے۔ ہر سورۃ کے لیے پہلی بار انٹرنیٹ چاہیے، پھر وہ آپ کے فون میں رہتی ہے۔',
  'Read without internet': 'انٹرنیٹ کے بغیر پڑھیں', 'Download': 'ڈاؤن لوڈ کریں',
  'Downloaded, works without internet':
      'ڈاؤن لوڈ ہو گئی، انٹرنیٹ کے بغیر چلے گی',
  'Mushaf pages': 'مصحف کے صفحات',
  'Line breaks of the King Fahd Complex mushaf from quran-text by quran.ws (CC BY 4.0).':
      'کنگ فہد کمپلیکس کے مصحف کی سطریں، quran.ws کے quran-text سے (CC BY 4.0)۔',
  'QuranEnc.com. The version is shown with each text.':
      'QuranEnc.com۔ ہر متن کے ساتھ ورژن لکھا ہے۔',
  // downloads
  'Download surah': 'سورۃ ڈاؤن لوڈ کریں', 'Downloading': 'ڈاؤن لوڈ ہو رہی ہے', 'Cancel': 'منسوخ کریں', 'Remove': 'ہٹائیں', 'Keep': 'رہنے دیں',
  'Downloaded, plays without internet': 'ڈاؤن لوڈ ہو گئی، انٹرنیٹ کے بغیر چلے گی',
  'Download stopped. Check your internet and free storage.': 'ڈاؤن لوڈ رک گئی۔ انٹرنیٹ اور خالی جگہ چیک کریں۔',
  'Remove download?': 'ڈاؤن لوڈ ہٹائیں؟', 'You will need internet to listen to it again.': 'دوبارہ سننے کے لیے انٹرنیٹ درکار ہوگا۔',
  // tools
  '99 Names of Allah': 'اللہ کے 99 نام', 'Masnoon Duas': 'مسنون دعائیں', 'Search duas': 'دعائیں تلاش کریں', 'All': 'سب', 'No dua found': 'کوئی دعا نہیں ملی',
  'Hijri Calendar': 'ہجری کیلنڈر', 'Upcoming events': 'آنے والی تقریبات',
  'Hijri dates are calculated and can differ by a day from local moon sighting. Adjust in Settings, Hijri adjustment.':
      'ہجری تاریخیں حساب سے نکالی جاتی ہیں اور مقامی رویتِ ہلال سے ایک دن مختلف ہو سکتی ہیں۔ ترتیبات ← ہجری تاریخ کی تبدیلی میں درست کریں۔',
  'Islamic New Year': 'اسلامی نیا سال', 'Day of Ashura': 'یومِ عاشورہ', 'First of Ramadan': 'آغازِ رمضان', 'Laylat al-Qadr (27th night, traditionally)': 'شبِ قدر (27ویں رات)',
  'Eid ul-Fitr': 'عید الفطر', 'Day of Arafah': 'یومِ عرفہ', 'Eid ul-Adha': 'عید الاضحیٰ',
  // own events in the Hijri calendar
  'My events': 'میرے ایونٹس', 'Add event': 'ایونٹ شامل کریں', 'Edit event': 'ایونٹ میں تبدیلی', 'Event name': 'ایونٹ کا نام',
  'Write a name for the event': 'ایونٹ کا نام لکھیں', 'Month': 'مہینہ', 'Day': 'دن', 'Year': 'سال', 'Every year': 'ہر سال', 'Remind me': 'یاد دہانی',
  'At 7 in the morning of the day': 'اسی دن صبح 7 بجے', 'Save': 'محفوظ کریں', 'Delete event': 'ایونٹ مٹائیں', 'Delete': 'مٹائیں',
  'Delete this event?': 'یہ ایونٹ مٹا دیں؟', 'Its reminder is removed too.': 'اس کی یاد دہانی بھی ختم ہو جائے گی۔', 'Passed': 'گزر گیا',
  'When the month has 29 days, it is shown on day 29.': 'جب مہینہ 29 دن کا ہو تو 29 تاریخ کو دکھایا جائے گا۔',
  'Tap a day in the calendar to write your own event, such as a family date.': 'اپنا ایونٹ لکھنے کے لیے کیلنڈر میں کسی دن پر ٹیپ کریں، جیسے خاندان کی کوئی تاریخ۔',
  // privacy
  'Privacy policy': 'پرائیویسی پالیسی', 'What the app saves and what it sends': 'ایپ کیا محفوظ کرتی ہے اور کیا بھیجتی ہے',
  // tasbih beads
  'History': 'ریکارڈ',
  'Tasbih history': 'تسبیح کا ریکارڈ',
  'Yesterday': 'گزشتہ کل',
  'Nothing counted yet': 'ابھی کچھ نہیں پڑھا گیا',
  'What you read on the Tasbih screen is saved here for each day.': 'تسبیح کی اسکرین پر آپ جو پڑھیں گے وہ ہر دن کے حساب سے یہاں محفوظ ہوگا۔',
  'How many to read': 'کتنی بار پڑھنا ہے',
  'No limit': 'کوئی حد نہیں',
  'Your own number': 'اپنی تعداد',
  'For example 70': 'مثلاً 70',
  'Change target': 'تعداد تبدیل کریں',
  'Beads': 'دانے', 'Choose beads': 'دانے منتخب کریں', 'Change beads': 'دانے تبدیل کریں', 'Count one bead': 'ایک دانہ گنیں', 'Glass': 'شیشہ',
  'Crystal': 'کرسٹل', 'Pearl': 'موتی', 'Amber': 'عنبر', 'Wood': 'لکڑی', 'Agate': 'عقیق', 'Tiger eye': 'ٹائیگر آئی', 'Marble': 'سنگِ مرمر',
  'Stone': 'پتھر', 'Metal': 'دھات', 'Emerald glass': 'زمردی شیشہ', 'Ruby glass': 'یاقوتی شیشہ', 'Sapphire glass': 'نیلمی شیشہ',
  'Violet glass': 'بنفشی شیشہ', 'Smoke glass': 'دھواں رنگ شیشہ', 'Clear glass': 'شفاف شیشہ', 'Clear crystal': 'شفاف کرسٹل',
  'Rose crystal': 'گلابی کرسٹل', 'Aqua crystal': 'آبی کرسٹل', 'Topaz crystal': 'پکھراج کرسٹل', 'Black crystal': 'سیاہ کرسٹل',
  'White pearl': 'سفید موتی', 'Cream pearl': 'کریم موتی', 'Pink pearl': 'گلابی موتی', 'Grey pearl': 'سرمئی موتی', 'Black pearl': 'سیاہ موتی',
  'Honey amber': 'شہد رنگ عنبر', 'Cognac amber': 'گہرا بھورا عنبر', 'Cherry amber': 'سرخ عنبر', 'Butter amber': 'ہلکا زرد عنبر',
  'Olive wood': 'زیتون کی لکڑی', 'Sandalwood': 'صندل', 'Rosewood': 'شیشم', 'Ebony wood': 'آبنوس', 'Walnut wood': 'اخروٹ کی لکڑی',
  'Oud wood': 'عود کی لکڑی', 'Beech wood': 'بیچ کی لکڑی', 'Red aqeeq': 'سرخ عقیق', 'Brown aqeeq': 'بھورا عقیق', 'Green aqeeq': 'سبز عقیق',
  'Blue aqeeq': 'نیلا عقیق', 'White aqeeq': 'سفید عقیق', 'Black aqeeq': 'سیاہ عقیق', 'Golden tiger eye': 'سنہری ٹائیگر آئی',
  'Blue tiger eye': 'نیلی ٹائیگر آئی', 'Red tiger eye': 'سرخ ٹائیگر آئی', 'White marble': 'سفید سنگِ مرمر', 'Green marble': 'سبز سنگِ مرمر',
  'Black marble': 'سیاہ سنگِ مرمر', 'Pink marble': 'گلابی سنگِ مرمر', 'Beige marble': 'بادامی سنگِ مرمر', 'Grey marble': 'سرمئی سنگِ مرمر',
  'Turquoise': 'فیروزہ', 'Lapis lazuli': 'لاجورد', 'Jade': 'یشم', 'Granite': 'گرینائٹ', 'Sandstone': 'ریتیلا پتھر', 'Silver metal': 'چاندی رنگ دھات',
  'Gold metal': 'سنہری دھات', 'Copper metal': 'تانبا',
  'Vibration': 'وائبریشن', 'Total': 'کل', 'Now playing': 'اب چل رہا ہے', 'Choose reciter': 'قاری منتخب کریں', 'Change reciter': 'قاری تبدیل کریں', 'Stop': 'بند کریں', 'Open reader': 'پڑھنے کی اسکرین', 'Rounds': 'چکر', 'Left': 'باقی', 'Reset': 'ری سیٹ', 'Free counter': 'آزاد گنتی', 'tap to count': 'گننے کے لیے ٹیپ کریں',
  // qaza
  'Qaza prayers': 'قضا نمازیں', 'Witr': 'وتر', 'Count the prayers you have to make up': 'اپنی چھوٹی ہوئی نمازوں کی گنتی رکھیں', 'left to make up': 'قضا باقی',
  'Nothing counted yet. Add the days you missed, or tap plus for a single prayer.': 'ابھی کوئی گنتی نہیں۔ جتنے دن کی نمازیں رہ گئیں وہ شامل کریں، یا ایک نماز کے لیے جمع کا نشان دبائیں۔',
  'Nothing left to make up. Alhamdulillah!': 'کوئی قضا باقی نہیں۔ الحمد للہ!', 'One made up': 'ایک ادا کر لی', 'One missed': 'ایک رہ گئی',
  'Tap minus when you have made one up. Tap a number to type it.': 'ایک قضا ادا کرنے پر منفی کا نشان دبائیں۔ خود عدد لکھنے کے لیے عدد پر ٹیپ کریں۔',
  'Add missed days': 'چھوٹے ہوئے دن شامل کریں', 'Years': 'سال', 'Months': 'مہینے', 'Days': 'دن', 'Undo': 'واپس لیں',
  'A year is counted as 365 days and a month as 30. Leave out days on which prayer was not due for you. If you are unsure, ask a scholar.':
      'سال 365 دن اور مہینہ 30 دن کا شمار ہوتا ہے۔ جن دنوں میں آپ پر نماز فرض نہیں تھی وہ شامل نہ کریں۔ شک ہو تو کسی عالم سے پوچھیں۔',
  'Clear all': 'سب صاف کریں', 'Clear all qaza counts?': 'قضا کی تمام گنتی صاف کریں؟', 'Every count goes back to zero.': 'ہر گنتی صفر ہو جائے گی۔', 'Clear': 'صاف کریں', 'Counts cleared': 'گنتی صاف ہو گئی',
  'Zakat Calculator': 'زکوٰۃ کیلکولیٹر', 'Silver nisab (612.36 g)': 'چاندی کا نصاب (612.36 گرام)', 'Gold nisab (87.48 g)': 'سونے کا نصاب (87.48 گرام)',
  "Enter today's market prices yourself so the nisab is always current. All amounts in your own currency.": 'آج کے بازاری نرخ خود درج کریں تاکہ نصاب ہمیشہ تازہ رہے۔ تمام رقوم اپنی کرنسی میں۔',
  'Silver price per gram': 'چاندی کی قیمت فی گرام', 'Gold price per gram': 'سونے کی قیمت فی گرام', 'Cash in hand and bank': 'نقد رقم اور بینک میں',
  'Gold you own': 'آپ کا سونا', 'Silver you own': 'آپ کی چاندی', 'Business stock (market value)': 'کاروباری مال (بازاری قیمت)',
  'Money others owe you (sure to be returned)': 'دوسروں کے ذمے آپ کی رقم (جس کی واپسی یقینی ہو)', 'Debts you owe (due now)': 'آپ کے ذمے قرض (جو ابھی واجب ہو)',
  'per g': 'فی گرام', 'grams': 'گرام', 'Total zakatable wealth': 'کل قابلِ زکوٰۃ مال', 'Less: debts': 'منہا: قرض', 'Net wealth': 'خالص مال', 'Nisab threshold': 'نصاب کی حد',
  'Zakat due (2.5%)': 'واجب زکوٰۃ (2.5%)', 'Below nisab. Zakat is not obligatory.': 'نصاب سے کم — زکوٰۃ فرض نہیں۔',
  'Zakat is due on wealth held for a full lunar year. This is a guide only; please consult a trusted scholar for your situation.':
      'زکوٰۃ اس مال پر واجب ہے جس پر پورا قمری سال گزر جائے۔ یہ صرف رہنمائی ہے؛ اپنی صورتِ حال کے لیے کسی مستند عالم سے رجوع کریں۔',
  // settings
  'Settings': 'ترتیبات', 'Appearance': 'ظاہری شکل', 'System': 'سسٹم', 'Light': 'روشن', 'Dark': 'تاریک', 'Urdu translation': 'اردو ترجمہ', 'English translation': 'انگریزی ترجمہ',
  'Fateh Muhammad Jalandhry': 'فتح محمد جالندھری', 'Sahih International': 'صحیح انٹرنیشنل', 'Arabic size': 'عربی سائز', 'Translation size': 'ترجمے کا سائز',
  'Location': 'مقام', 'Calculation method': 'حساب کا طریقہ', 'Hanafi Asr': 'حنفی عصر', 'Shadow twice the object (Hanafi)': 'سایہ شے سے دوگنا (حنفی)',
  'Shadow once the object (Shafi, Maliki, Hanbali)': 'سایہ شے کے برابر (شافعی، مالکی، حنبلی)', 'Hijri date adjustment': 'ہجری تاریخ کی تبدیلی',
  'Match your local moon sighting': 'اپنی مقامی رویتِ ہلال کے مطابق کریں', 'About & sources': 'تعارف اور ماخذ', 'Quran text': 'قرآنی متن', 'Recitation': 'تلاوت',
  'Prayer & Qibla': 'نماز اور قبلہ', 'Duas': 'دعائیں', 'Uthmani script and translations from the Tanzil project via alquran.cloud.': 'عثمانی رسم الخط اور تراجم تنزیل پراجیکٹ سے، alquran.cloud کے ذریعے۔',
  'Streams from everyayah.com. Downloaded surahs play without internet.': 'everyayah.com سے سٹریم ہوتی ہے۔ ڈاؤن لوڈ کی ہوئی سورتیں انٹرنیٹ کے بغیر چلتی ہیں۔',
  'Calculated offline on your device with the Adhan library.': 'آپ کی ڈیوائس پر Adhan لائبریری سے آف لائن حساب کیا جاتا ہے۔',
  'Given with their hadith or Quran references; please verify with a qualified scholar.': 'حدیث یا قرآن کے حوالوں کے ساتھ دی گئی ہیں؛ براہ کرم کسی مستند عالم سے تصدیق کریں۔',
  'In the name of Allah, the Entirely Merciful, the Especially Merciful.': 'شروع اللہ کے نام سے جو نہایت مہربان، بے حد رحم والا ہے۔',
  'Prayer time alerts': 'نماز کے اوقات کی اطلاع', 'Says “Allahu Akbar” when each prayer begins, even if the app is closed': 'ہر نماز کا وقت شروع ہونے پر ”اللہ اکبر“ کی آواز، ایپ بند ہو تب بھی',
  'Islamic day alerts': 'اسلامی دنوں کی اطلاع', 'Notify on the day itself, such as Eid or the first of Ramadan': 'عید یا یکم رمضان جیسے دن، اسی روز اطلاع',
  'Daily Quran reminder': 'روزانہ قرآن کی یاد دہانی', 'A notification at your chosen time every day': 'آپ کے مقرر کردہ وقت پر روزانہ اطلاع', 'Reminder time': 'یاد دہانی کا وقت',
  'Read a few ayahs of the Quran today.': 'آج قرآن کی چند آیات پڑھیں۔', 'Time for your Quran reading': 'قرآن پڑھنے کا وقت',
  'Noorvia · Islamic Companion': 'نورویا · اسلامی ساتھی', 'Language': 'زبان', 'Country': 'ملک', 'Language & region': 'زبان اور ملک', 'Not set': 'مقرر نہیں', 'Open the app to load prayer times': 'نماز کے اوقات لوڈ کرنے کے لیے ایپ کھولیں', 'Home screen widget': 'ہوم اسکرین ویجٹ',
  'Next prayer with a live countdown, right on your home screen': 'اگلی نماز اور لائیو کاؤنٹ ڈاؤن، سیدھا آپ کی ہوم اسکرین پر', 'Add': 'شامل کریں',
  'Touch and hold your home screen, choose Widgets, then Noorvia.': 'ہوم اسکرین کو دبائے رکھیں، ویجٹس چنیں، پھر نورویا۔', 'Widget requested. Confirm it on your home screen.': 'ویجٹ کی درخواست بھیج دی گئی۔ اپنی ہوم اسکرین پر تصدیق کریں۔', 'Notifications': 'اطلاعات', 'Notifications are blocked. Allow them in system settings.': 'اطلاعات بلاک ہیں۔ سسٹم سیٹنگز میں انہیں اجازت دیں۔',
  'HRS': 'گھنٹے', 'MIN': 'منٹ', 'SEC': 'سیکنڈ', 'Alert on': 'اطلاع آن', 'Alert off': 'اطلاع بند',
  // account
  'Log in': 'لاگ ان کریں', 'Not now': 'ابھی نہیں', 'Account': 'اکاؤنٹ', 'Create an account': 'نیا اکاؤنٹ', 'Create account': 'اکاؤنٹ بنائیں',
  'Log in to change the beads': 'تسبیح کے دانے بدلنے کے لیے لاگ ان کریں',
  'Log in to find masajid near you': 'قریبی مساجد دیکھنے کے لیے لاگ ان کریں',
  'Log in to change the voice': 'آواز بدلنے کے لیے لاگ ان کریں',
  'Log in to change the reciter': 'قاری بدلنے کے لیے لاگ ان کریں',
  'Log in to change the target': 'ہدف بدلنے کے لیے لاگ ان کریں',
  'Log in to add your own event': 'اپنا ایونٹ شامل کرنے کے لیے لاگ ان کریں',
  'See masajid on the map, with distance and directions.': 'مساجد نقشے پر دیکھیں، فاصلے اور راستے کے ساتھ۔',
  'Your bookmarks, prayer record and tasbih are saved in your account and come back on a new phone.':
      'آپ کے نشانات، نمازوں کا ریکارڈ اور تسبیح آپ کے اکاؤنٹ میں محفوظ ہوتے ہیں اور نئے فون پر واپس آ جاتے ہیں۔',
  'Continue with Google': 'گوگل سے جاری رکھیں', 'Continue with Apple': 'ایپل سے جاری رکھیں', 'Or use your email': 'یا اپنی ای میل استعمال کریں',
  'Email': 'ای میل', 'Password': 'پاس ورڈ', 'New password': 'نیا پاس ورڈ', 'Code': 'کوڈ', 'Show': 'دکھائیں', 'Hide': 'چھپائیں',
  'Forgot password': 'پاس ورڈ بھول گئے', 'Forgot password?': 'پاس ورڈ بھول گئے؟', 'New here? Create an account': 'نئے ہیں؟ اکاؤنٹ بنائیں',
  'Already have an account? Log in': 'پہلے سے اکاؤنٹ ہے؟ لاگ ان کریں', 'What we save: privacy policy': 'ہم کیا محفوظ کرتے ہیں: پرائیویسی پالیسی',
  'Confirm your email': 'ای میل کی تصدیق', 'Confirm': 'تصدیق کریں', 'Send code': 'کوڈ بھیجیں', 'Send a new code': 'نیا کوڈ بھیجیں',
  'Save and log in': 'محفوظ کر کے لاگ ان کریں', 'Use another email': 'دوسری ای میل استعمال کریں', 'Back to log in': 'لاگ ان پر واپس جائیں', 'Please wait': 'انتظار کریں',
  'We send a code to your email. With it you can choose a new password.': 'ہم آپ کی ای میل پر کوڈ بھیجیں گے۔ اس سے آپ نیا پاس ورڈ رکھ سکتے ہیں۔',
  'Enter the code we sent to this email:': 'اس ای میل پر بھیجا گیا کوڈ لکھیں:', 'It can take a minute. Look in spam too.': 'ایک منٹ لگ سکتا ہے۔ اسپیم میں بھی دیکھیں۔',
  'A new code is on its way.': 'نیا کوڈ بھیج دیا گیا ہے۔', 'At least 8 characters': 'کم از کم 8 حروف', 'Use at least 8 characters': 'کم از کم 8 حروف رکھیں',
  'Enter your email, such as name@example.com': 'اپنی ای میل لکھیں، جیسے name@example.com', 'Enter your password': 'اپنا پاس ورڈ لکھیں',
  'Enter the numbers from the email': 'ای میل میں آیا ہوا نمبر لکھیں',
  'No internet. Check your connection and try again.': 'انٹرنیٹ نہیں ہے۔ کنکشن دیکھ کر دوبارہ کوشش کریں۔',
  'The email or password is not right.': 'ای میل یا پاس ورڈ درست نہیں۔', 'This email is not confirmed yet.': 'اس ای میل کی ابھی تصدیق نہیں ہوئی۔',
  'This email already has an account. Log in instead.': 'اس ای میل کا اکاؤنٹ پہلے سے موجود ہے۔ لاگ ان کریں۔', 'Choose a stronger password.': 'زیادہ مضبوط پاس ورڈ رکھیں۔',
  'The code is wrong or too old. Ask for a new one.': 'کوڈ غلط ہے یا پرانا ہو چکا ہے۔ نیا کوڈ منگوائیں۔',
  'Too many tries. Wait a few minutes and try again.': 'بہت زیادہ کوششیں ہو گئیں۔ چند منٹ بعد دوبارہ کوشش کریں۔', 'Something went wrong. Please try again.': 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔',
  'Keep your data when you change phones': 'فون بدلنے پر بھی اپنا ڈیٹا محفوظ رکھیں', 'Log out': 'لاگ آؤٹ کریں', 'Log out?': 'لاگ آؤٹ کریں؟', 'You are logged out': 'آپ لاگ آؤٹ ہو گئے',
  'Your data stays on this phone. If another person logs in here, theirs takes its place.': 'آپ کا ڈیٹا اس فون پر رہے گا۔ اگر یہاں کوئی اور لاگ ان کرے تو اس کی جگہ اس کا ڈیٹا آ جائے گا۔',
  'Delete account': 'اکاؤنٹ مٹائیں', 'Delete your account?': 'اپنا اکاؤنٹ مٹائیں؟', 'Your account is deleted': 'آپ کا اکاؤنٹ مٹا دیا گیا',
  'Your account and everything saved in it are deleted for good. What is on this phone stays here.': 'آپ کا اکاؤنٹ اور اس میں محفوظ سب کچھ ہمیشہ کے لیے مٹ جائے گا۔ جو اس فون پر ہے وہ یہیں رہے گا۔',
  'Saving…': 'محفوظ ہو رہا ہے…', 'Could not save. It will try again by itself.': 'محفوظ نہیں ہو سکا۔ ایپ خود دوبارہ کوشش کرے گی۔', 'Not saved yet': 'ابھی محفوظ نہیں ہوا', 'Save now': 'ابھی محفوظ کریں',
  'Saved in your account: settings, bookmarks, last read ayah, prayer record, qaza counts, tasbih and your own calendar events. Your location is not.':
      'آپ کے اکاؤنٹ میں محفوظ: ترتیبات، نشانات، آخری پڑھی ہوئی آیت، نمازوں کا ریکارڈ، قضا کی گنتی، تسبیح اور کیلنڈر میں آپ کے اپنے ایونٹس۔ آپ کا مقام محفوظ نہیں ہوتا۔',
  // prayer alert check
  'Allahu Akbar voice': 'اللہ اکبر کی آواز',
  'Allahu Akbar voices': 'اللہ اکبر کی آوازیں',
  'Tap the play button to listen. Tap a voice to use it for prayer alerts.': 'سننے کے لیے پلے کا بٹن دبائیں۔ نماز کی اطلاع کے لیے چننا ہو تو آواز پر ٹیپ کریں۔',
  'Recorded up close': 'قریب سے ریکارڈ کی گئی',
  'Recorded at mosques': 'مساجد سے ریکارڈ کی گئی',
  'Aaqib Azeez': 'عاقب عزیز',
  'The voice could not be played. Please try again.': 'آواز نہیں چل سکی۔ دوبارہ کوشش کریں۔',
  'Listen': 'سنیں',
  'Atlas Mountains, Morocco': 'کوہِ اطلس، مراکش',
  'Lebanon': 'لبنان',
  'Abu Dhabi': 'ابوظہبی',
  'Michigan, USA': 'مشی گن، امریکہ',
  'Said once': 'ایک بار',
  'Said twice': 'دو بار',
  'Said once, short': 'ایک بار، مختصر',
  'Spoken once, without melody': 'ایک بار، سادہ لہجے میں',
  'Parts of longer recordings, with less noise and even loudness.': 'لمبی ریکارڈنگز کے حصے، شور کم اور آواز برابر کی گئی۔',
  'Test and check alerts': 'اطلاع آزمائیں اور جانچیں',
  'Hear a test and see what can stop alerts': 'آزمائشی آواز سنیں اور دیکھیں کہ اطلاع کیوں رک سکتی ہے',
  'Prayer alerts are blocked': 'نماز کی اطلاعات بلاک ہیں',
  'Prayer alerts may come late': 'نماز کی اطلاعات دیر سے آ سکتی ہیں',
  'Tap to see how to fix it': 'ٹھیک کرنے کا طریقہ دیکھنے کے لیے دبائیں',
  'Prayer alert check': 'نماز کی اطلاعات کی جانچ',
  'No alert is set. Go back and choose at least one prayer.': 'کوئی اطلاع مقرر نہیں۔ واپس جا کر کم از کم ایک نماز چنیں۔',
  'Test azan': 'اذان آزمائیں',
  'Press the button, then lock your phone. The alert comes after 10 seconds.': 'بٹن دبائیں، پھر فون لاک کر دیں۔ اطلاع 10 سیکنڈ بعد آئے گی۔',
  'Lock your phone now. The alert comes in 10 seconds.': 'اب فون لاک کر دیں۔ اطلاع 10 سیکنڈ میں آئے گی۔',
  'The test could not be started. Please try again.': 'آزمائش شروع نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
  'To silence the voice, press the power or volume button.': 'آواز بند کرنے کے لیے پاور یا والیوم کا بٹن دبائیں۔',
  'On this phone': 'اس فون پر',
  'Allowed': 'اجازت ہے',
  'Blocked, so no alert can show': 'بلاک ہیں، اس لیے کوئی اطلاع نہیں آ سکتی',
  'Alert sound': 'اطلاع کی آواز',
  'On': 'آن',
  'Turned off for prayer times': 'نماز کے اوقات کے لیے بند ہے',
  'Notification volume': 'اطلاعات کا والیوم',
  'Muted, so alerts make no sound': 'خاموش ہے، اس لیے آواز نہیں آئے گی',
  'Exact time': 'عین وقت',
  'Not allowed, so alerts may come late': 'اجازت نہیں، اس لیے اطلاع دیر سے آ سکتی ہے',
  'Battery use': 'بیٹری کا استعمال',
  'Not restricted': 'کوئی پابندی نہیں',
  'Battery saving may delay or stop alerts': 'بیٹری کی بچت اطلاع کو روک یا مؤخر کر سکتی ہے',
  'Fix': 'ٹھیک کریں',
  'OK': 'ٹھیک ہے',
  'If alerts still do not come': 'اگر اطلاع پھر بھی نہ آئے',
  'The names can differ a little on your model.': 'آپ کے ماڈل پر نام کچھ مختلف ہو سکتے ہیں۔',
  'Do not press Force stop on Noorvia. It stops every alert until you open the app again.': 'نورویا پر Force stop نہ دبائیں۔ اس سے ایپ دوبارہ کھولنے تک تمام اطلاعات بند ہو جاتی ہیں۔',
  'Open app settings': 'ایپ کی سیٹنگز کھولیں',
  'Open Noorvia at least once a week. iPhone does not let an app set more alerts than that.': 'کم از کم ہفتے میں ایک بار نورویا کھولیں۔ آئی فون اس سے زیادہ اطلاعات مقرر نہیں کرنے دیتا۔',
  'Could not check your phone': 'فون کی جانچ نہیں ہو سکی',
  'Your alerts are not changed. Please try again.': 'آپ کی اطلاعات میں کوئی تبدیلی نہیں ہوئی۔ دوبارہ کوشش کریں۔',
  'Test prayer alert': 'نماز کی آزمائشی اطلاع',
  'Your prayer alerts will come like this.': 'نماز کی اطلاع اسی طرح آئے گی۔',
  'Open Noorvia to keep your prayer alerts on.': 'نماز کی اطلاعات جاری رکھنے کے لیے نورویا کھولیں۔',
  'Settings > Battery > Background usage limits > Never sleeping apps: add Noorvia': 'Settings > Battery > Background usage limits > Never sleeping apps میں نورویا شامل کریں',
  'Settings > Apps > Noorvia > Battery: choose Unrestricted': 'Settings > Apps > Noorvia > Battery میں Unrestricted چنیں',
  'Settings > Apps > Permissions > Background autostart: turn on Noorvia': 'Settings > Apps > Permissions > Background autostart میں نورویا کو آن کریں',
  'Settings > Apps > Manage apps > Noorvia > Battery saver: choose No restrictions': 'Settings > Apps > Manage apps > Noorvia > Battery saver میں No restrictions چنیں',
  'Settings > Apps > Noorvia > Battery usage: turn on Allow background activity and Allow auto launch': 'Settings > Apps > Noorvia > Battery usage میں Allow background activity اور Allow auto launch آن کریں',
  'Settings > Battery > Battery optimization > Noorvia: choose Don\'t optimize': 'Settings > Battery > Battery optimization > Noorvia میں Don\'t optimize چنیں',
  'Settings > Battery > High background power consumption: turn on Noorvia': 'Settings > Battery > High background power consumption میں نورویا کو آن کریں',
  'Settings > Battery > App launch > Noorvia: turn off automatic management': 'Settings > Battery > App launch > Noorvia میں خودکار انتظام بند کریں',
  'On the same page, turn on Auto-launch, Secondary launch and Run in background': 'اسی صفحے پر Auto-launch، Secondary launch اور Run in background آن کریں',
  'Settings > App management > Auto-start management: turn on Noorvia': 'Settings > App management > Auto-start management میں نورویا کو آن کریں',
  'Settings > App management > App list > Noorvia > Battery: choose Unrestricted': 'Settings > App management > App list > Noorvia > Battery میں Unrestricted چنیں',
  // onboarding
  'Welcome': 'خوش آمدید', 'Choose your language': 'اپنی زبان منتخب کریں', 'The whole app and the Quran translation will use it.': 'پوری ایپ اور قرآن کا ترجمہ اسی زبان میں ہوگا۔',
  'Choose your country': 'اپنا ملک منتخب کریں', 'It sets how prayer times are calculated. You choose your city next.': 'اس سے نماز کے اوقات کا حساب طے ہوگا۔ شہر آپ اگلے مرحلے میں چنیں گے۔',
  'Choose your city': 'اپنا شہر منتخب کریں', 'These prayer times are for Karachi': 'نماز کے یہ اوقات کراچی کے ہیں', 'Prayer times change by several minutes from one city to the next.': 'ہر شہر میں نماز کا وقت چند منٹ مختلف ہوتا ہے۔',
  'City locations': 'شہروں کے مقامات', 'From GeoNames (geonames.org), licensed under CC BY 4.0.': 'GeoNames (geonames.org) سے، لائسنس CC BY 4.0۔',
  'Search country': 'ملک تلاش کریں', 'Continue': 'جاری رکھیں', 'Get started': 'شروع کریں', 'Skip for now': 'ابھی چھوڑیں', 'Back': 'واپس', 'No country found': 'کوئی ملک نہیں ملا',
  'You can change these any time in Settings.': 'آپ انہیں کسی بھی وقت ترتیبات میں بدل سکتے ہیں۔',
  // countries
  'Pakistan': 'پاکستان', 'India': 'بھارت', 'Bangladesh': 'بنگلہ دیش', 'Saudi Arabia': 'سعودی عرب', 'United Arab Emirates': 'متحدہ عرب امارات', 'Qatar': 'قطر',
  'Kuwait': 'کویت', 'Oman': 'عمان', 'Bahrain': 'بحرین', 'Turkey': 'ترکیہ', 'Egypt': 'مصر', 'Jordan': 'اردن', 'Iraq': 'عراق', 'Iran': 'ایران', 'Afghanistan': 'افغانستان',
  'Indonesia': 'انڈونیشیا', 'Malaysia': 'ملائیشیا', 'Singapore': 'سنگاپور', 'Sri Lanka': 'سری لنکا', 'Morocco': 'مراکش', 'Algeria': 'الجزائر', 'Tunisia': 'تیونس',
  'Nigeria': 'نائجیریا', 'United Kingdom': 'برطانیہ', 'United States': 'امریکہ', 'Canada': 'کینیڈا', 'Australia': 'آسٹریلیا', 'Germany': 'جرمنی', 'France': 'فرانس',
  // dua categories
  'Morning & Evening': 'صبح و شام', 'Sleep': 'نیند', 'Food': 'کھانا', 'Cleanliness': 'طہارت', 'Home & Travel': 'گھر اور سفر', 'Prayer & Masjid': 'نماز اور مسجد',
  'Hardship & Forgiveness': 'مشکل اور مغفرت', 'Family & Knowledge': 'خاندان اور علم', 'Daily Life': 'روزمرہ زندگی', 'Ramadan': 'رمضان',
  // misc
  'Masajid': 'مساجد', 'Masjid Directions': 'مسجد کا راستہ',
  // 99 names meanings
  'The Most Gracious': 'نہایت مہربان', 'The Most Merciful': 'بے حد رحم کرنے والا', 'The King': 'بادشاہ', 'The Most Holy': 'نہایت پاک', 'The Source of Peace': 'سلامتی دینے والا',
  'The Granter of Security': 'امن عطا کرنے والا', 'The Guardian': 'نگہبان', 'The Almighty': 'سب پر غالب', 'The Compeller': 'زبردست قوت والا', 'The Supreme': 'بڑائی والا',
  'The Creator': 'پیدا کرنے والا', 'The Evolver': 'وجود بخشنے والا', 'The Fashioner': 'صورت گر', 'The Repeatedly Forgiving': 'بار بار بخشنے والا', 'The Subduer': 'سب کو مغلوب کرنے والا',
  'The Bestower': 'بہت عطا کرنے والا', 'The Provider': 'رزق دینے والا', 'The Opener': 'کھولنے والا', 'The All-Knowing': 'سب کچھ جاننے والا', 'The Withholder': 'تنگی دینے والا',
  'The Extender': 'کشادگی دینے والا', 'The Reducer': 'پست کرنے والا', 'The Exalter': 'بلند کرنے والا', 'The Honourer': 'عزت دینے والا', 'The Humbler': 'ذلت دینے والا',
  'The All-Hearing': 'سب کچھ سننے والا', 'The All-Seeing': 'سب کچھ دیکھنے والا', 'The Judge': 'فیصلہ کرنے والا', 'The Utterly Just': 'کامل انصاف والا', 'The Subtle': 'باریک بین مہربان',
  'The All-Aware': 'ہر بات سے باخبر', 'The Forbearing': 'بردبار', 'The Magnificent': 'عظمت والا', 'The Forgiving': 'بخشنے والا', 'The Appreciative': 'قدر دان',
  'The Most High': 'بلند و بالا', 'The Most Great': 'سب سے بڑا', 'The Preserver': 'حفاظت کرنے والا', 'The Sustainer': 'روزی پہنچانے والا', 'The Reckoner': 'حساب لینے والا',
  'The Majestic': 'جلال والا', 'The Generous': 'کرم کرنے والا', 'The Watchful': 'نگران', 'The Responsive': 'دعا قبول کرنے والا', 'The All-Encompassing': 'وسعت والا',
  'The All-Wise': 'حکمت والا', 'The Loving': 'محبت کرنے والا', 'The Glorious': 'بزرگی والا', 'The Resurrector': 'دوبارہ اٹھانے والا', 'The Witness': 'ہر چیز کا گواہ',
  'The Truth': 'سراسر حق', 'The Trustee': 'کارساز', 'The Most Strong': 'نہایت طاقتور', 'The Firm': 'مضبوط', 'The Protecting Friend': 'مددگار دوست',
  'The Praiseworthy': 'لائقِ حمد', 'The Accounter': 'ہر چیز کا شمار رکھنے والا', 'The Originator': 'ابتدا کرنے والا', 'The Restorer': 'لوٹانے والا', 'The Giver of Life': 'زندگی دینے والا',
  'The Bringer of Death': 'موت دینے والا', 'The Ever-Living': 'ہمیشہ زندہ', 'The Self-Subsisting': 'قائم رکھنے والا', 'The Perceiver': 'پانے والا', 'The Noble': 'شان والا',
  'The One': 'ایک', 'The Unique': 'یکتا', 'The Eternal Refuge': 'بے نیاز', 'The Capable': 'قدرت والا', 'The Omnipotent': 'کامل اقتدار والا', 'The Expediter': 'آگے کرنے والا',
  'The Delayer': 'پیچھے کرنے والا', 'The First': 'سب سے پہلے', 'The Last': 'سب کے بعد', 'The Manifest': 'ظاہر', 'The Hidden': 'پوشیدہ', 'The Governor': 'والی و مالک',
  'The Self Exalted': 'نہایت بلند', 'The Source of Goodness': 'احسان کرنے والا', 'The Accepter of Repentance': 'توبہ قبول کرنے والا', 'The Avenger': 'بدلہ لینے والا',
  'The Pardoner': 'معاف کرنے والا', 'The Compassionate': 'نہایت شفیق', 'Master of the Kingdom': 'بادشاہی کا مالک', 'Lord of Majesty and Generosity': 'جلال اور اکرام والا',
  'The Equitable': 'انصاف کرنے والا', 'The Gatherer': 'جمع کرنے والا', 'The Self-Sufficient': 'بے پرواہ', 'The Enricher': 'غنی کرنے والا', 'The Preventer': 'روکنے والا',
  'The Distresser': 'نقصان کا اختیار رکھنے والا', 'The Benefactor': 'نفع دینے والا', 'The Light': 'نور', 'The Guide': 'ہدایت دینے والا', 'The Incomparable Originator': 'بے مثال موجد',
  'The Ever-Surviving': 'ہمیشہ باقی رہنے والا', 'The Inheritor': 'سب کا وارث', 'The Guide to the Right Path': 'راہِ راست دکھانے والا', 'The Patient': 'بہت صبر کرنے والا',
};
