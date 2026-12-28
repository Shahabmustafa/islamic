import '../core/l10n.dart';

class Reciter {
  const Reciter(
    this.id,
    this.name,
    this.arabic,
    this.folder, {
    this.photoCredit,
  });
  final String id;
  final String name;
  final String arabic;

  /// Folder name on everyayah.com.
  final String folder;

  /// Author and licence of `assets/reciters/<id>.jpg`, or null without a photo.
  /// Sources are listed in PHOTO_CREDITS.md.
  final String? photoCredit;

  String? get photo => photoCredit == null ? null : 'assets/reciters/$id.jpg';

  /// "folder/SSSAAA.mp3", both on everyayah.com and in the downloads folder.
  String ayahFile(int surah, int ayah) =>
      '$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  String ayahUrl(int surah, int ayah) =>
      'https://everyayah.com/data/${ayahFile(surah, ayah)}';
}

const reciters = <Reciter>[
  Reciter(
    'alafasy',
    'Mishary Rashid Alafasy',
    'مشاري راشد العفاسي',
    'Alafasy_128kbps',
  ),
  Reciter(
    'sudais',
    'Abdur-Rahman As-Sudais',
    'عبدالرحمن السديس',
    'Abdurrahmaan_As-Sudais_192kbps',
    photoCredit: "Prime Minister's Office, Government of India, GODL-India",
  ),
  Reciter(
    'shuraym',
    'Saud Ash-Shuraym',
    'سعود الشريم',
    'Saood_ash-Shuraym_128kbps',
    photoCredit:
        "Vice President's Secretariat, Government of India, GODL-India",
  ),
  Reciter(
    'basit',
    'Abdul Basit (Murattal)',
    'عبد الباسط عبد الصمد',
    'Abdul_Basit_Murattal_192kbps',
    photoCredit: 'Muslim News, 1966, public domain',
  ),
  Reciter(
    'husary',
    'Mahmoud Khalil Al-Husary',
    'محمود خليل الحصري',
    'Husary_128kbps',
  ),
  Reciter(
    'minshawi',
    'Mohamed Siddiq Al-Minshawi',
    'محمد صديق المنشاوي',
    'Minshawy_Murattal_128kbps',
    photoCredit: 'Unknown photographer, before 1969, public domain',
  ),
  Reciter(
    'maher',
    'Maher Al-Muaiqly',
    'ماهر المعيقلي',
    'Maher_AlMuaiqly_64kbps',
    photoCredit: 'Sazwanmisuari, CC0 1.0',
  ),
  Reciter(
    'hudhaify',
    'Ali Al-Hudhaify',
    'علي الحذيفي',
    'Hudhaify_128kbps',
    photoCredit: 'آيات, CC BY 3.0 (creativecommons.org/licenses/by/3.0)',
  ),
  Reciter(
    'shatri',
    'Abu Bakr Ash-Shatri',
    'أبو بكر الشاطري',
    'Abu_Bakr_Ash-Shaatree_128kbps',
  ),
  Reciter(
    'ghamdi',
    'Saad Al-Ghamdi',
    'سعد الغامدي',
    'Ghamadi_40kbps',
  ),
  // Added after checking on everyayah.com that all 6236 files are there, none
  // is cut short and no two ayahs in a row are the same recording.
  Reciter('ayyoub', 'Muhammad Ayyoub', 'محمد أيوب', 'Muhammad_Ayyoub_128kbps'),
  Reciter(
    'basfar',
    'Abdullah Basfar',
    'عبد الله بصفر',
    'Abdullah_Basfar_192kbps',
  ),
  Reciter('jaber', 'Ali Jaber', 'علي جابر', 'Ali_Jaber_64kbps'),
  Reciter(
    'juhany',
    'Abdullah Awad Al-Juhany',
    'عبد الله عواد الجهني',
    'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
  ),
  Reciter(
    'dussary',
    'Yasser Ad-Dussary',
    'ياسر الدوسري',
    'Yasser_Ad-Dussary_128kbps',
  ),
  Reciter(
    'qatami',
    'Nasser Al-Qatami',
    'ناصر القطامي',
    'Nasser_Alqatami_128kbps',
  ),
  Reciter(
    'basit_mujawwad',
    'Abdul Basit (Mujawwad)',
    'عبد الباسط عبد الصمد',
    'Abdul_Basit_Mujawwad_128kbps',
  ),
  Reciter(
    'husary_muallim',
    'Mahmoud Khalil Al-Husary (slow, for learning)',
    'محمود خليل الحصري',
    'Husary_Muallim_128kbps',
  ),
];

Reciter reciterById(String id) =>
    reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

extension ReciterLook on Reciter {
  /// The name in the letters of [lang]. Two reciters have a second recording,
  /// which the Arabic name alone would not tell apart.
  String label(AppLang lang) => !lang.isRtl
      ? name
      : switch (id) {
          'husary_muallim' when lang != AppLang.ur => '$arabic (المعلم)',
          'basit' => '$arabic (مرتل)',
          'basit_mujawwad' => '$arabic (مجود)',
          'husary_muallim' => '$arabic (سیکھنے کے لیے)',
          _ => arabic,
        };

  /// Two Arabic initials (first and last word of the name), used as the avatar monogram.
  String get monogram {
    final w = arabic.split(' ').where((x) => x.isNotEmpty).toList();
    if (w.length < 2) return w.first.substring(0, 1);
    return '${w.first.substring(0, 1)} ${w.last.substring(0, 1)}';
  }

  /// A stable accent colour per reciter.
  int get hue => (id.codeUnits.fold<int>(7, (a, c) => a * 31 + c) % 360).abs();
}
