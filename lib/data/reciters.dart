class Reciter {
  const Reciter(this.id, this.name, this.arabic, this.folder);
  final String id;
  final String name;
  final String arabic;

  /// Folder name on everyayah.com.
  final String folder;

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
  ),
  Reciter(
    'shuraym',
    'Saud Ash-Shuraym',
    'سعود الشريم',
    'Saood_ash-Shuraym_128kbps',
  ),
  Reciter(
    'basit',
    'Abdul Basit (Murattal)',
    'عبد الباسط عبد الصمد',
    'Abdul_Basit_Murattal_192kbps',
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
  ),
  Reciter(
    'maher',
    'Maher Al-Muaiqly',
    'ماهر المعيقلي',
    'Maher_AlMuaiqly_64kbps',
  ),
  Reciter('hudhaify', 'Ali Al-Hudhaify', 'علي الحذيفي', 'Hudhaify_128kbps'),
  Reciter(
    'shatri',
    'Abu Bakr Ash-Shatri',
    'أبو بكر الشاطري',
    'Abu_Bakr_Ash-Shaatree_128kbps',
  ),
  Reciter('ghamdi', 'Saad Al-Ghamdi', 'سعد الغامدي', 'Ghamadi_40kbps'),
];

Reciter reciterById(String id) =>
    reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

extension ReciterLook on Reciter {
  /// Two Arabic initials (first and last word of the name), used as the avatar monogram.
  String get monogram {
    final w = arabic.split(' ').where((x) => x.isNotEmpty).toList();
    if (w.length < 2) return w.first.substring(0, 1);
    return '${w.first.substring(0, 1)} ${w.last.substring(0, 1)}';
  }

  /// A stable accent colour per reciter.
  int get hue => (id.codeUnits.fold<int>(7, (a, c) => a * 31 + c) % 360).abs();
}
