/// The recordings of "Allahu Akbar" a prayer alert can play. All are people,
/// cut from longer recordings and brought to the same loudness.
///
/// Each is bundled twice: `res/raw/<file>.ogg` on Android and
/// `ios/Runner/<file>.caf` on iOS. None may be longer than 7 seconds: see
/// SOUND_MS in PrayerAlarmReceiver.kt.
enum TakbirVoice {
  aaqib(
    'allahu_akbar_aaqib',
    'Aaqib Azeez',
    'Said twice',
    5.4,
    'Atcovi, CC0, commons.wikimedia.org',
    closeUp: true,
  ),
  egypt(
    'allahu_akbar_egypt',
    'Egypt',
    'Spoken once, without melody',
    1.55,
    'Assem Khidhr, CC BY-SA 4.0, commons.wikimedia.org',
    closeUp: true,
  ),
  morocco(
    'allahu_akbar',
    'Morocco',
    'Said once',
    4.62,
    'florianreichelt, CC0, freesound.org/s/469705',
  ),
  lebanon(
    'allahu_akbar_lebanon',
    'Lebanon',
    'Said twice',
    6.9,
    'The_Sound_Side, CC BY 4.0, freesound.org/s/262229',
  ),
  michigan(
    'allahu_akbar_michigan',
    'Michigan, USA',
    'Said once',
    5.12,
    'RJStefanski, CC BY 3.0, freesound.org/s/255231',
  ),
  abuDhabi(
    'allahu_akbar_abudhabi',
    'Abu Dhabi',
    'Said once, short',
    2.75,
    'nikitralala, CC0, freesound.org/s/331518',
  ),
  atlas(
    'allahu_akbar_atlas',
    'Atlas Mountains, Morocco',
    'Said twice',
    5.7,
    'iainmccurdy, CC BY 4.0, freesound.org/s/807484',
  );

  const TakbirVoice(
    this.file,
    this.title,
    this.detail,
    this.seconds,
    this.credit, {
    this.closeUp = false,
  });

  /// Also what is saved in the settings, so a name here must never change.
  final String file;

  /// Where it was recorded, or who recites when that is not known.
  final String title;
  final String detail;

  /// Length of the recording.
  final double seconds;

  /// Author, licence and source, which most of the licences ask us to show.
  final String credit;

  /// Recorded next to the speaker, not from the loudspeakers of a mosque.
  final bool closeUp;

  static TakbirVoice fromFile(String? file) =>
      values.firstWhere((v) => v.file == file, orElse: () => morocco);
}
