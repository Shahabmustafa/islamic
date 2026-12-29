/// The privacy policy, in the app and at docs/privacy-policy.html.
///
/// It must describe what the code really does. When the app starts to store or
/// send something new, change this text and [privacyUpdated], then run
/// `dart run tool/privacy_html.dart` to rebuild the web page.
library;

/// Email address where people can ask about their data, or for their account to
/// be deleted. The section is left out while empty, and Google Play needs it
/// before release.
const privacyContact = 'shahabmustafa18@gmail.com';

/// Date of the last change to the text below.
final privacyUpdated = DateTime(2026, 12, 29);

typedef PrivacySection = ({String title, List<String> body});

List<PrivacySection> privacyPolicy({
  required bool urdu,
  String contact = privacyContact,
}) => [
  ...(urdu ? _ur : _en),
  if (contact.isNotEmpty) privacyContactSection(urdu: urdu, contact: contact),
];

/// Google Play asks for a way to delete the account without the app, so the
/// web page has a link straight to this section.
PrivacySection privacyContactSection({
  required bool urdu,
  required String contact,
}) => (
  title: urdu ? 'رابطہ اور اکاؤنٹ مٹانا' : 'Contact and account deletion',
  body: urdu
      ? [
          'اپنے ڈیٹا کے بارے میں سوال یہاں بھیجیں: $contact',
          'اگر ایپ آپ کے پاس نہیں رہی اور آپ اپنا اکاؤنٹ مٹانا چاہتے ہیں تو اسی پتے پر لکھیں، اسی ای میل سے جس سے آپ لاگ ان ہوتے تھے۔ ہم آپ کا اکاؤنٹ اور اس میں محفوظ سب کچھ مٹا دیں گے۔',
        ]
      : [
          'Send questions about your data to: $contact',
          'To delete your account without the app, write to the same address '
              'from the email you log in with. We will delete the account '
              'and everything saved in it.',
        ],
);

const _en = <PrivacySection>[
  (
    title: 'In short',
    body: [
      'Noorvia has no ads and no tracking, and we never sell your data. '
          'Quran, prayer times, Qibla and duas work without an account.',
      'Without an account, what you save in the app stays on your phone. If '
          'you log in, a copy is kept in your account. Some features also '
          'contact other services. They are listed below.',
    ],
  ),
  (
    title: 'Your account',
    body: [
      'You log in with an email and password. We receive your email address '
          'and give your account an ID.',
      'While you are logged in, a copy of these is kept in your account so '
          'that it comes back on another phone: your settings, country, '
          'bookmarks, last read ayah and page, prayer tracker, qaza prayer '
          'counts, changes to prayer times, jamaat times, tasbih counts, '
          'targets and daily history, and your own calendar events. These '
          'can show your religion and how you practise it. We use them only '
          'to give them back to you and, if you join it, for the leaderboard.',
      'The leaderboard is optional. If you choose a name for it, everyone who '
          'is logged in can open your profile there. It shows that name, your '
          'place and how many days in a row you marked at least one prayer. '
          'If "Show my prayer totals" is on, it also shows how many prayers '
          'you have marked in total, your longest streak and the number of '
          'days with all five prayers. The switch is on when you join, and '
          'you can turn it off before joining or at any time later. Others '
          'cannot see your email, or which prayer you marked on which day. '
          'Choose a name that is not your real one if you like. You can leave '
          'the leaderboard there at any time, and your name and profile are '
          'then deleted from it.',
      'Your location and the zakat amounts are not saved in the account.',
      'The accounts are stored by Supabase, the company that runs our '
          'database. Apart from your leaderboard profile, only you can '
          'open your data from the app. We do not share it with anyone else.',
      'To delete the account, open Settings, Account, Delete account. The '
          'account and everything in it are deleted from the database at '
          'once. Backup copies of the database can remain for a short time.',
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
      'When you search in the Masjid tab, or change the distance or place there, '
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
      'The hadiths are inside the app too. "View on HadeethEnc.com" opens '
          'that hadith on the website hadeethenc.com.',
      'The namaz guide is inside the app. Some of its sources open as pages of '
          'the website islamqa.org.',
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
      'Your login if you use one, your settings, location, country, bookmarks, last read ayah and page, '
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
      'Everything stays until you delete it.',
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
      'The app is for all ages and can be used without an account. Children '
          'should create an account only together with a parent.',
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
      'نورویا میں نہ اشتہار ہے، نہ ٹریکنگ، اور ہم آپ کا ڈیٹا کبھی نہیں بیچتے۔ قرآن، نماز کے اوقات، قبلہ اور دعائیں اکاؤنٹ کے بغیر چلتی ہیں۔',
      'اکاؤنٹ کے بغیر، جو کچھ آپ ایپ میں محفوظ کرتے ہیں وہ آپ کے فون پر رہتا ہے۔ لاگ ان کرنے پر اس کی نقل آپ کے اکاؤنٹ میں رکھی جاتی ہے۔ کچھ سہولیات دوسری سروسز سے بھی رابطہ کرتی ہیں۔ ان کی تفصیل نیچے ہے۔',
    ],
  ),
  (
    title: 'آپ کا اکاؤنٹ',
    body: [
      'آپ ای میل اور پاس ورڈ سے لاگ ان کرتے ہیں۔ ہمیں آپ کا ای میل پتہ ملتا ہے اور آپ کے اکاؤنٹ کو ایک شناختی نمبر دیا جاتا ہے۔',
      'جب تک آپ لاگ ان ہیں، ان چیزوں کی نقل آپ کے اکاؤنٹ میں رہتی ہے تاکہ دوسرے فون پر واپس آ سکیں: آپ کی ترتیبات، ملک، نشانات، آخری پڑھی ہوئی آیت اور صفحہ، نمازوں کا ریکارڈ، قضا نمازوں کی گنتی، نماز کے اوقات میں تبدیلیاں، جماعت کے اوقات، تسبیح کی گنتی، ہدف اور روزانہ کا ریکارڈ، اور کیلنڈر میں آپ کے اپنے ایونٹس۔ ان سے آپ کا مذہب اور آپ کی عبادت ظاہر ہو سکتی ہے۔ ہم انہیں صرف آپ کو واپس دینے کے لیے، اور اگر آپ شامل ہوں تو لیڈر بورڈ کے لیے، استعمال کرتے ہیں۔',
      'لیڈر بورڈ میں شامل ہونا آپ کی مرضی ہے۔ اگر آپ اس کے لیے نام منتخب کریں تو لاگ ان کیے ہوئے سب لوگ وہاں آپ کی پروفائل کھول سکتے ہیں۔ اس میں وہ نام، آپ کا نمبر اور یہ نظر آتا ہے کہ آپ نے لگاتار کتنے دن کم از کم ایک نماز پر نشان لگایا۔ اگر "میری نمازوں کی کل تعداد دکھائیں" آن ہو تو یہ بھی نظر آتا ہے کہ آپ نے کل کتنی نمازوں پر نشان لگایا، آپ کا سب سے لمبا تسلسل اور پانچوں نمازوں والے دنوں کی تعداد۔ شامل ہوتے وقت یہ آن ہوتا ہے، اور آپ اسے شامل ہونے سے پہلے یا بعد میں کبھی بھی بند کر سکتے ہیں۔ دوسروں کو آپ کا ای میل یا یہ نظر نہیں آتا کہ کس دن کس نماز پر نشان ہے۔ چاہیں تو اصلی نام کے بجائے کوئی اور نام رکھیں۔ آپ لیڈر بورڈ کسی بھی وقت وہیں سے چھوڑ سکتے ہیں، پھر آپ کا نام اور پروفائل اس سے مٹ جاتے ہیں۔',
      'آپ کا مقام اور زکوٰۃ کی رقم اکاؤنٹ میں محفوظ نہیں ہوتی۔',
      'اکاؤنٹ Supabase کے پاس محفوظ ہوتے ہیں، جو ہمارا ڈیٹا بیس چلانے والی کمپنی ہے۔ لیڈر بورڈ کی پروفائل کے سوا، ایپ سے آپ کا ڈیٹا صرف آپ کھول سکتے ہیں۔ ہم اسے کسی اور کو نہیں دیتے۔',
      'اکاؤنٹ مٹانے کے لیے ترتیبات، اکاؤنٹ، پھر اکاؤنٹ مٹائیں پر جائیں۔ اکاؤنٹ اور اس کا سب کچھ ڈیٹا بیس سے فوراً مٹ جاتا ہے۔ ڈیٹا بیس کے بیک اپ میں نقل تھوڑے عرصے تک رہ سکتی ہے۔',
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
      'جب آپ مسجد والے ٹیب میں تلاش کریں، یا وہاں فاصلہ یا جگہ بدلیں، تو ایپ میں منتخب کیا ہوا مقام یا شہر اوپن اسٹریٹ میپ کے تلاش والے سرور overpass-api.de کو بھیجا جاتا ہے، اور وہ نہ چلے تو overpass.kumi.systems کو۔ مقام بالکل درست بھیجا جاتا ہے۔ اس علاقے کے نقشے کی تصویریں CARTO سے آتی ہیں۔',
      '”راستہ“ دبانے سے گوگل میپس مسجد کی جگہ کے ساتھ کھلتا ہے۔ ”مسجد شامل کریں“ دبانے سے اوپن اسٹریٹ میپ کی ویب سائٹ آپ کے منتخب مقام پر کھلتی ہے۔',
    ],
  ),
  (
    title: 'تلاوت، ترجمے اور تفسیر',
    body: [
      'تلاوت everyayah.com سے چلتی اور ڈاؤن لوڈ ہوتی ہے۔ یہ سائٹ دیکھ سکتی ہے کہ کون سی آیت اور کون سا قاری مانگا گیا۔',
      'قرآن کا متن اور بنیادی انگریزی اور اردو ترجمہ ایپ کے اندر موجود ہیں۔ باقی ترجمے اور تفسیر quranenc.com سے آتے ہیں۔ یہ سائٹ دیکھ سکتی ہے کہ کون سی سورت اور کون سا ترجمہ یا تفسیر مانگی گئی۔ ایپ کبھی کبھی اس سے یہ بھی پوچھتی ہے کہ کوئی ترجمہ یا تفسیر بدلی تو نہیں۔',
      'احادیث بھی ایپ کے اندر موجود ہیں۔ ”HadeethEnc.com پر دیکھیں“ دبانے سے وہ حدیث hadeethenc.com کی ویب سائٹ پر کھلتی ہے۔',
      'نماز سیکھنے کا حصہ ایپ کے اندر موجود ہے۔ اس کے کچھ حوالے islamqa.org کی ویب سائٹ پر کھلتے ہیں۔',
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
      'اگر آپ لاگ ان ہیں تو آپ کا لاگ ان، آپ کی ترتیبات، مقام، ملک، نشانات، آخری پڑھی ہوئی آیت اور صفحہ، نمازوں کا ریکارڈ، قضا نمازوں کی گنتی، نماز کے اوقات میں آپ کی تبدیلیاں، آپ کی مسجد کی جماعت کے اوقات، تسبیح کی گنتی، ہدف اور روزانہ کا ریکارڈ، کیلنڈر میں آپ کے اپنے ایونٹس، اور وہ تلاوت، ترجمے اور تفسیر جو آپ نے کھولے یا ڈاؤن لوڈ کیے۔ زکوٰۃ کیلکولیٹر میں لکھی ہوئی رقم محفوظ نہیں ہوتی۔',
      'اگر آپ کے فون میں بیک اپ آن ہے تو گوگل یا ایپل ان کی نقل آپ کے اپنے اکاؤنٹ میں رکھ سکتا ہے۔ اینڈرائیڈ پر تلاوت، ترجمے اور تفسیر آن لائن بیک اپ میں شامل نہیں ہوتے۔',
      'اطلاعات فون کے اندر ہی بنتی ہیں۔',
    ],
  ),
  (
    title: 'کب تک رہتا ہے، اور کیسے مٹائیں',
    body: [
      'سب کچھ اس وقت تک رہتا ہے جب تک آپ خود نہ مٹائیں۔',
      'نشانات، ایونٹس اور ڈاؤن لوڈ آپ ایپ میں ہی ہٹا سکتے ہیں۔ سب کچھ مٹانے کے لیے ایپ ان انسٹال کریں، یا اینڈرائیڈ پر فون کی سیٹنگز میں ایپ کی اسٹوریج صاف کریں۔ بیک اپ آپ اپنے گوگل یا ایپل اکاؤنٹ سے بھی مٹا سکتے ہیں۔',
      'لوکیشن اور اطلاعات کی اجازت آپ فون کی سیٹنگز سے کسی بھی وقت واپس لے سکتے ہیں۔',
    ],
  ),
  (
    title: 'بچے',
    body: [
      'یہ ایپ ہر عمر کے لیے ہے اور اکاؤنٹ کے بغیر استعمال ہو سکتی ہے۔ بچے صرف والدین کے ساتھ مل کر اکاؤنٹ بنائیں۔',
    ],
  ),
  (
    title: 'تبدیلیاں',
    body: [
      'جب ایپ ڈیٹا کو کسی نئے طریقے سے استعمال کرے گی تو یہ صفحہ نئی تاریخ کے ساتھ بدل دیا جائے گا۔',
    ],
  ),
];
