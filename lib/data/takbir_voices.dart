/// The recordings of "Allahu Akbar" a prayer alert can play. All are people,
/// cut from longer recordings and brought to the same loudness.
///
/// Each is bundled twice: `res/raw/<file>.ogg` on Android and
/// `ios/Runner/<file>.caf` on iOS. None may be longer than 7 seconds: see
/// SOUND_MS in PrayerAlarmReceiver.kt.
enum TakbirVoice {
  morocco(
    'allahu_akbar',
    'Morocco',
    'Said once',
    'florianreichelt, CC0, freesound.org/s/469705',
  ),
  atlas(
    'allahu_akbar_atlas',
    'Atlas Mountains, Morocco',
    'Said twice',
    'iainmccurdy, CC BY 4.0, freesound.org/s/807484',
  ),
  lebanon(
    'allahu_akbar_lebanon',
    'Lebanon',
    'Said twice',
    'The_Sound_Side, CC BY 4.0, freesound.org/s/262229',
  ),
  abuDhabi(
    'allahu_akbar_abudhabi',
    'Abu Dhabi',
    'Said once, short',
    'nikitralala, CC0, freesound.org/s/331518',
  ),
  michigan(
    'allahu_akbar_michigan',
    'Michigan, USA',
    'Said once',
    'RJStefanski, CC BY 3.0, freesound.org/s/255231',
  ),
  egypt(
    'allahu_akbar_egypt',
    'Egypt',
    'Spoken once, without melody',
    'Assem Khidhr, CC BY-SA 4.0, commons.wikimedia.org',
  );

  const TakbirVoice(this.file, this.title, this.detail, this.credit);

  /// Also what is saved in the settings, so a name here must never change.
  final String file;

  /// Where it was recorded.
  final String title;
  final String detail;

  /// Author, licence and source, which most of the licences ask us to show.
  final String credit;

  static TakbirVoice fromFile(String? file) =>
      values.firstWhere((v) => v.file == file, orElse: () => morocco);
}
