/// The privacy policy, in the app and at docs/privacy-policy.html.
///
/// It must describe what the code really does. When the app starts to store or
/// send something new, change this text and [privacyUpdated], then run
/// `dart run tool/privacy_html.dart` to rebuild the web page.
library;

/// Where people can ask about their data. The section is left out while empty,
/// and Google Play needs it before release.
const privacyContact = '';

/// Date of the last change to the text below.
final privacyUpdated = DateTime(2026, 12, 27);

typedef PrivacySection = ({String title, List<String> body});

List<PrivacySection> privacyPolicy({required bool urdu}) => [
  ...(urdu ? _ur : _en),
  if (privacyContact.isNotEmpty)
    (
      title: urdu ? 'رابطہ' : 'Contact',
      body: [
        urdu
            ? 'اپنے ڈیٹا کے بارے میں سوال یہاں بھیجیں: $privacyContact'
            : 'Send questions about your data to: $privacyContact',
      ],
    ),
];

const _en = <PrivacySection>[
  (
    title: 'In short',
    body: [
      'Noorvia has no account, no ads and no tracking. We have no server that '
          'receives your data, and we never sell it.',
      'What you save in the app stays on your phone. Some features need the '
          'internet and contact other services. They are listed below.',
    ],
  ),
  (
    title: 'Your location',
    body: [
      'The app reads your phone\'s location only when you tap a button that '
          'asks for it, and only at that moment. It never reads it in the '
          'background. You can refuse and pick a city instead.',
      'The last location is saved on your phone. Prayer times and the Qibla '
          'direction are calculated from it on the phone.',
      'To show the name of your city, the location is sent to the address '
          'service of your phone, which is run by Google or Apple.',
    ],
  ),
  (
    title: 'Masjid finder',
    body: [
      'When you open the Masjid tab, or change the distance or place there, '
          'the exact location or city chosen in the app is sent to the '
          'OpenStreetMap search servers overpass-api.de and, if that fails, '
          'overpass.kumi.systems. The map pictures of that area come from '
          'CARTO.',
      '"Directions" opens Google Maps with the place of the masjid. "Add a '
          'missing masjid" opens the OpenStreetMap website at your chosen '
          'location.',
    ],
  ),
  (
    title: 'Recitation, translations and tafseer',
    body: [
      'Recitations are played and downloaded from everyayah.com, which can '
          'see which ayah and reciter was asked for.',
      'The Quran text and the basic English and Urdu translations are inside '
          'the app. The other translations and the tafseer come from '
          'quranenc.com, which can see which surah and edition was asked for. '
          'The app also asks it now and then whether an edition has changed.',
    ],
  ),
  (
    title: 'What other services see',
    body: [
      'Like every website you visit, the services above see your internet '
          'address (IP) and may keep records under their own privacy '
          'policies. The app adds no name, email or ID. Its requests to them '
          'use an encrypted connection (HTTPS).',
    ],
  ),
  (
    title: 'What is saved on your phone',
    body: [
      'Your settings, location, country, bookmarks, last read ayah and page, '
          'prayer tracker, qaza prayer counts, your changes to prayer times, '
          'the jamaat times of your masjid, tasbih counts, targets and daily '
          'history, your own calendar events, and the recitations, '
          'translations and tafseer you opened or downloaded. Amounts you '
          'enter in the zakat calculator are not saved.',
      'If backup is on in your phone, Google or Apple may keep a copy of '
          'these in your own account. On Android the recitations, '
          'translations and tafseer are left out of the online backup.',
      'Notifications are created on the phone itself.',
    ],
  ),
  (
    title: 'How long it is kept, and how to delete it',
    body: [
      'Everything stays until you delete it. The prayer tracker keeps about '
          'the last 400 days.',
      'You can remove bookmarks, events and downloads in the app. To delete '
          'everything, uninstall the app, or on Android clear its storage in '
          'the phone\'s settings. You can also delete the backup in your '
          'Google or Apple account.',
      'You can take back the location and notification permissions in the '
          'phone\'s settings at any time.',
    ],
  ),
  (
    title: 'Children',
    body: [
      'The app is for all ages. We do not collect personal information from '
          'anyone, including children.',
    ],
  ),
  (
    title: 'Changes',
    body: [
      'When the app starts to use data in a new way, this page is updated '
          'with a new date.',
    ],
  ),
];

const _ur = <PrivacySection>[
  (
    title: 'مختصر بات',
    body: [
      'نورویا میں نہ اکاؤنٹ ہے، نہ اشتہار، نہ ٹریکنگ۔ ہمارا کوئی سرور نہیں جو آپ کا ڈیٹا وصول کرے، اور ہم اسے کبھی نہیں بیچتے۔',
      'جو کچھ آپ ایپ میں محفوظ کرتے ہیں وہ آپ کے فون پر رہتا ہے۔ کچھ سہولیات کو انٹرنیٹ چاہیے اور وہ دوسری سروسز سے رابطہ کرتی ہیں۔ ان کی تفصیل نیچے ہے۔',
    ],
  ),
  (
    title: 'آپ کا مقام',
    body: [
      'ایپ فون کی لوکیشن صرف اس وقت لیتی ہے جب آپ اس کا بٹن دبائیں، اور صرف اسی لمحے۔ پس منظر میں کبھی نہیں لیتی۔ آپ منع کر کے شہر بھی منتخب کر سکتے ہیں۔',
      'آخری مقام آپ کے فون پر محفوظ رہتا ہے۔ نماز کے اوقات اور قبلے کی سمت کا حساب اسی سے فون پر ہوتا ہے۔',
      'شہر کا نام دکھانے کے لیے مقام آپ کے فون کی پتہ بتانے والی سروس کو بھیجا جاتا ہے، جسے گوگل یا ایپل چلاتا ہے۔',
    ],
  ),
  (
    title: 'مسجد کی تلاش',
    body: [
      'جب آپ مسجد والا ٹیب کھولیں، یا وہاں فاصلہ یا جگہ بدلیں، تو ایپ میں منتخب کیا ہوا مقام یا شہر اوپن اسٹریٹ میپ کے تلاش والے سرور overpass-api.de کو بھیجا جاتا ہے، اور وہ نہ چلے تو overpass.kumi.systems کو۔ مقام بالکل درست بھیجا جاتا ہے۔ اس علاقے کے نقشے کی تصویریں CARTO سے آتی ہیں۔',
      '”راستہ“ دبانے سے گوگل میپس مسجد کی جگہ کے ساتھ کھلتا ہے۔ ”مسجد شامل کریں“ دبانے سے اوپن اسٹریٹ میپ کی ویب سائٹ آپ کے منتخب مقام پر کھلتی ہے۔',
    ],
  ),
  (
    title: 'تلاوت، ترجمے اور تفسیر',
    body: [
      'تلاوت everyayah.com سے چلتی اور ڈاؤن لوڈ ہوتی ہے۔ یہ سائٹ دیکھ سکتی ہے کہ کون سی آیت اور کون سا قاری مانگا گیا۔',
      'قرآن کا متن اور بنیادی انگریزی اور اردو ترجمہ ایپ کے اندر موجود ہیں۔ باقی ترجمے اور تفسیر quranenc.com سے آتے ہیں۔ یہ سائٹ دیکھ سکتی ہے کہ کون سی سورت اور کون سا ترجمہ یا تفسیر مانگی گئی۔ ایپ کبھی کبھی اس سے یہ بھی پوچھتی ہے کہ کوئی ترجمہ یا تفسیر بدلی تو نہیں۔',
    ],
  ),
  (
    title: 'دوسری سروسز کیا دیکھتی ہیں',
    body: [
      'ہر ویب سائٹ کی طرح اوپر والی سروسز آپ کا انٹرنیٹ پتہ (IP) دیکھتی ہیں، اور اپنی پرائیویسی پالیسی کے مطابق ریکارڈ رکھ سکتی ہیں۔ ایپ ساتھ میں کوئی نام، ای میل یا شناختی نمبر نہیں بھیجتی۔ ان سے ایپ کا رابطہ محفوظ کنکشن (HTTPS) پر ہوتا ہے۔',
    ],
  ),
  (
    title: 'فون پر کیا محفوظ ہوتا ہے',
    body: [
      'آپ کی ترتیبات، مقام، ملک، نشانات، آخری پڑھی ہوئی آیت اور صفحہ، نمازوں کا ریکارڈ، قضا نمازوں کی گنتی، نماز کے اوقات میں آپ کی تبدیلیاں، آپ کی مسجد کی جماعت کے اوقات، تسبیح کی گنتی، ہدف اور روزانہ کا ریکارڈ، کیلنڈر میں آپ کے اپنے ایونٹس، اور وہ تلاوت، ترجمے اور تفسیر جو آپ نے کھولے یا ڈاؤن لوڈ کیے۔ زکوٰۃ کیلکولیٹر میں لکھی ہوئی رقم محفوظ نہیں ہوتی۔',
      'اگر آپ کے فون میں بیک اپ آن ہے تو گوگل یا ایپل ان کی نقل آپ کے اپنے اکاؤنٹ میں رکھ سکتا ہے۔ اینڈرائیڈ پر تلاوت، ترجمے اور تفسیر آن لائن بیک اپ میں شامل نہیں ہوتے۔',
      'اطلاعات فون کے اندر ہی بنتی ہیں۔',
    ],
  ),
  (
    title: 'کب تک رہتا ہے، اور کیسے مٹائیں',
    body: [
      'سب کچھ اس وقت تک رہتا ہے جب تک آپ خود نہ مٹائیں۔ نمازوں کا ریکارڈ تقریباً پچھلے 400 دن کا رہتا ہے۔',
      'نشانات، ایونٹس اور ڈاؤن لوڈ آپ ایپ میں ہی ہٹا سکتے ہیں۔ سب کچھ مٹانے کے لیے ایپ ان انسٹال کریں، یا اینڈرائیڈ پر فون کی سیٹنگز میں ایپ کی اسٹوریج صاف کریں۔ بیک اپ آپ اپنے گوگل یا ایپل اکاؤنٹ سے بھی مٹا سکتے ہیں۔',
      'لوکیشن اور اطلاعات کی اجازت آپ فون کی سیٹنگز سے کسی بھی وقت واپس لے سکتے ہیں۔',
    ],
  ),
  (
    title: 'بچے',
    body: [
      'یہ ایپ ہر عمر کے لیے ہے۔ ہم کسی سے بھی، بچوں سمیت، ذاتی معلومات جمع نہیں کرتے۔',
    ],
  ),
  (
    title: 'تبدیلیاں',
    body: [
      'جب ایپ ڈیٹا کو کسی نئے طریقے سے استعمال کرے گی تو یہ صفحہ نئی تاریخ کے ساتھ بدل دیا جائے گا۔',
    ],
  ),
];
