/// The books that hadiths are listed under, in the order that
/// tool/build_hadith_assets.py numbers them.
enum HadithBook {
  bukhari('Sahih al-Bukhari', 'صحيح البخاري'),
  muslim('Sahih Muslim', 'صحيح مسلم'),
  abuDawud('Sunan Abi Dawud', 'سنن أبي داود'),
  tirmidhi('Jami at-Tirmidhi', 'جامع الترمذي'),
  nasai('Sunan an-Nasai', 'سنن النسائي'),
  ibnMajah('Sunan Ibn Majah', 'سنن ابن ماجه'),
  malik('Muwatta Malik', 'موطأ مالك'),
  ahmad('Musnad Ahmad', 'مسند أحمد'),
  darimi('Sunan ad-Darimi', 'سنن الدارمي'),

  /// Collections such as those of Ibn Hibban, al-Hakim and al-Bayhaqi.
  others('Other collections', null);

  const HadithBook(this.title, this.arabic);
  final String title;
  final String? arabic;
}
