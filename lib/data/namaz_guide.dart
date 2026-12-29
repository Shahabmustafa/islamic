import 'hadith_books.dart';
import 'namaz_recitations.dart';

/// How to pray, in the Hanafi way.
///
/// The words said come from [Recitations] and the Quran of the app, never from
/// here. The instructions follow the pages in [methodSources]; the rakats follow
/// those in [rakatSources].

enum Posture {
  raisingHands,
  handsFolded,
  standing,
  ruku,
  sajda,
  sitting,
  salam,
}

/// A part of what is said in a step.
sealed class Words {
  const Words();
}

class SaidWords extends Words {
  const SaidWords(this.recitation);
  final Recitation recitation;
}

class SaidAyahs extends Words {
  const SaidAyahs(this.surah, this.from, this.to);
  final int surah, from, to;
}

/// Where a step is from.
sealed class Reference {
  const Reference();
}

/// A hadith in assets/hadith. [books] is what the asset has, so that a step can
/// name them before the asset is loaded; test/namaz_test.dart compares them.
class HadithReference extends Reference {
  const HadithReference(this.id, this.books);
  final int id;
  final Map<HadithBook, String?> books;
}

class MusannafReference extends Reference {
  const MusannafReference(this.number);
  final int number;
}

class QuranReference extends Reference {
  const QuranReference(this.surah, this.ayah);
  final int surah, ayah;
}

/// A page of a Darul Ifta.
class PageReference extends Reference {
  const PageReference(this.title, this.url);
  final String title, url;
}

class NamazStep {
  const NamazStep({
    required this.title,
    required this.posture,
    required this.instruction,
    required this.words,
    this.after,
    this.women,
    this.behindImam,
    required this.references,
  });

  final String title;
  final Posture posture;
  final String instruction;
  final List<Words> words;

  /// What to do once the words are said.
  final String? after;
  final String? women;
  final String? behindImam;
  final List<Reference> references;
}

const _afterSana = 'Stop after Sana. Stay silent and listen until ruku.';
const _sevenBones = HadithReference(10925, {
  HadithBook.bukhari: '812',
  HadithBook.muslim: '490',
});
const _tasbih = HadithReference(3727, {HadithBook.muslim: null});
const _wholePrayer = HadithReference(5216, {HadithBook.muslim: null});
const _threeTimes = MusannafReference(2573);

/// Titles of the parts of the prayer with the steps in them.
const namazParts = <(String, List<NamazStep>)>[
  (
    'Standing',
    [
      NamazStep(
        title: 'Takbeer',
        posture: Posture.raisingHands,
        instruction:
            'Stand facing the Qibla and intend in your heart which prayer you are praying. Raise your hands to your earlobes and say:',
        words: [SaidWords(Recitations.takbeer)],
        women: 'Raise your hands to your shoulders.',
        references: [
          HadithReference(4560, {
            HadithBook.bukhari: '6953',
            HadithBook.muslim: '1907',
          }),
          HadithReference(65098, {
            HadithBook.bukhari: '803',
            HadithBook.muslim: '392',
          }),
        ],
      ),
      NamazStep(
        title: 'Sana',
        posture: Posture.handsFolded,
        instruction:
            'Place your right hand over your left, below the navel. Look at the place of sajda and say quietly:',
        words: [SaidWords(Recitations.sana)],
        women: 'Place your hands on your chest.',
        references: [
          HadithReference(10905, {
            HadithBook.abuDawud: null,
            HadithBook.nasai: null,
            HadithBook.ibnMajah: null,
            HadithBook.ahmad: null,
          }),
          MusannafReference(2387),
          MusannafReference(3939),
        ],
      ),
      NamazStep(
        title: 'Ta’awwudh and Bismillah',
        posture: Posture.handsFolded,
        instruction: 'In the first rakat, say both quietly:',
        words: [SaidWords(Recitations.taawwudh), SaidAyahs(1, 1, 1)],
        after: 'In the other rakats, start with Bismillah only.',
        behindImam: _afterSana,
        references: [QuranReference(16, 98), MusannafReference(2457)],
      ),
      NamazStep(
        title: 'Surah Al-Fatihah',
        posture: Posture.handsFolded,
        instruction: 'After Bismillah, recite Al-Fatihah in every rakat:',
        words: [SaidAyahs(1, 2, 7)],
        after: 'Then say Ameen quietly.',
        behindImam: _afterSana,
        references: [
          HadithReference(5378, {
            HadithBook.bukhari: '756',
            HadithBook.muslim: '394',
          }),
          HadithReference(5844, {
            HadithBook.bukhari: null,
            HadithBook.muslim: null,
          }),
        ],
      ),
      NamazStep(
        title: 'Another surah',
        posture: Posture.handsFolded,
        instruction:
            'Recite another surah, or at least three short ayahs. Al-Ikhlas is one example:',
        words: [SaidAyahs(112, 1, 4)],
        after:
            'In farz, do this only in the first two rakats. In sunnah, nafl and witr, do it in every rakat.',
        behindImam: _afterSana,
        references: [MusannafReference(3723)],
      ),
    ],
  ),
  (
    'Ruku and sajda',
    [
      NamazStep(
        title: 'Ruku',
        posture: Posture.ruku,
        instruction:
            'Say Allahu Akbar and bow. Hold your knees, keep your back straight, and say three times:',
        words: [SaidWords(Recitations.ruku)],
        women:
            'Bow only until your hands reach your knees, and keep your fingers together.',
        references: [_tasbih, _threeTimes],
      ),
      NamazStep(
        title: 'Standing after ruku',
        posture: Posture.standing,
        instruction:
            'Rise from ruku until you stand straight, with your hands at your sides, and say:',
        words: [SaidWords(Recitations.rising)],
        behindImam: 'Say only the second part.',
        references: [
          HadithReference(65101, {HadithBook.muslim: '476'}),
          HadithReference(3105, {
            HadithBook.bukhari: null,
            HadithBook.muslim: null,
          }),
        ],
      ),
      NamazStep(
        title: 'First sajda',
        posture: Posture.sajda,
        instruction:
            'Say Allahu Akbar and go down. Put your knees, hands, nose and forehead on the ground, with your toes facing the Qibla. Keep your elbows off the ground. Say three times:',
        words: [SaidWords(Recitations.sajda)],
        women:
            'Rest your arms on the ground and keep your body close together.',
        references: [_sevenBones, _tasbih, _threeTimes],
      ),
      NamazStep(
        title: 'Sitting between the sajdas',
        posture: Posture.sitting,
        instruction:
            'Say Allahu Akbar and sit on your left foot, with the right foot upright and your hands on your thighs. Here you can say:',
        words: [SaidWords(Recitations.sitting)],
        women: 'Sit on the ground with both feet out to the right.',
        references: [
          HadithReference(65104, {
            HadithBook.abuDawud: '874',
            HadithBook.nasai: '1145',
            HadithBook.ibnMajah: '897',
            HadithBook.ahmad: '23375',
          }),
          _wholePrayer,
        ],
      ),
      NamazStep(
        title: 'Second sajda',
        posture: Posture.sajda,
        instruction:
            'Say Allahu Akbar and make a second sajda like the first. Say three times:',
        words: [SaidWords(Recitations.sajda)],
        after:
            'One rakat is complete. Say Allahu Akbar and stand up for the next one. After the second rakat, stay seated.',
        references: [_sevenBones, _tasbih, _threeTimes],
      ),
    ],
  ),
  (
    'Sitting and salam',
    [
      NamazStep(
        title: 'Tashahhud',
        posture: Posture.sitting,
        instruction:
            'Sit after the second rakat and in the last rakat. Raise your index finger at “la ilaha” and lower it at “illallah”. Say quietly:',
        words: [SaidWords(Recitations.tashahhud)],
        after:
            'If your prayer has three or four rakats, stand up now and pray the rest.',
        references: [
          HadithReference(3096, {
            HadithBook.bukhari: '6265',
            HadithBook.muslim: '402',
          }),
        ],
      ),
      NamazStep(
        title: 'Durood',
        posture: Posture.sitting,
        instruction: 'In the last rakat, say after Tashahhud:',
        words: [SaidWords(Recitations.durood)],
        references: [
          HadithReference(5377, {
            HadithBook.bukhari: '6357',
            HadithBook.muslim: '406',
          }),
        ],
      ),
      NamazStep(
        title: 'Dua before salam',
        posture: Posture.sitting,
        instruction: 'Then make a dua, such as this one from the Quran:',
        words: [SaidAyahs(14, 40, 41)],
        references: [QuranReference(14, 40), QuranReference(14, 41)],
      ),
      NamazStep(
        title: 'Salam',
        posture: Posture.salam,
        instruction:
            'Turn your face to the right, then to the left, and say each time:',
        words: [SaidWords(Recitations.salam)],
        after: 'Your prayer is complete.',
        references: [
          HadithReference(10945, {HadithBook.abuDawud: '997'}),
          MusannafReference(3044),
        ],
      ),
    ],
  ),
  (
    'In Witr',
    [
      NamazStep(
        title: 'Dua Qunoot',
        posture: Posture.handsFolded,
        instruction:
            'In the third rakat of Witr, after the surah, raise your hands, say Allahu Akbar and fold them again. Then say quietly:',
        words: [SaidWords(Recitations.qunoot)],
        after:
            'Then go into ruku. If you do not know it yet, you can make another dua here.',
        references: [MusannafReference(6893)],
      ),
    ],
  ),
];

final namazSteps = [for (final (_, steps) in namazParts) ...steps];

const methodSources = [
  PageReference(
    'The Complete Hanafi Prayer',
    'https://islamqa.org/hanafi/qibla-hanafi/34451/the-complete-hanafi-prayer/',
  ),
  PageReference(
    'Method of Hanafi Salah',
    'https://islamqa.org/hanafi/daruliftaa-birmingham/135565/method-of-hanafi-salah/',
  ),
];

enum RakatKind {
  farz('Farz', 'You must pray it.'),
  witr('Witr', 'Wajib: you must pray it, after the farz of Isha.'),
  sunnah('Sunnah', 'Sunnah muakkadah. Do not leave it out without a reason.'),
  optionalSunnah(
    'Optional sunnah',
    'Sunnah ghair muakkadah. It brings reward, and leaving it out is no sin.',
  ),
  nafl('Nafl', 'Extra prayers for more reward.');

  const RakatKind(this.title, this.explanation);
  final String title;
  final String explanation;
}

class PrayerRakats {
  const PrayerRakats(this.name, this.rakats, {this.note});

  final String name;
  final String? note;

  /// In the order in which they are prayed.
  final List<(int, RakatKind)> rakats;

  int get total => rakats.fold(0, (sum, r) => sum + r.$1);
}

const dailyRakats = [
  PrayerRakats('Fajr', [(2, RakatKind.sunnah), (2, RakatKind.farz)]),
  PrayerRakats('Dhuhr', [
    (4, RakatKind.sunnah),
    (4, RakatKind.farz),
    (2, RakatKind.sunnah),
    (2, RakatKind.nafl),
  ]),
  PrayerRakats('Asr', [(4, RakatKind.optionalSunnah), (4, RakatKind.farz)]),
  PrayerRakats('Maghrib', [(3, RakatKind.farz), (2, RakatKind.sunnah)]),
  PrayerRakats('Isha', [
    (4, RakatKind.optionalSunnah),
    (4, RakatKind.farz),
    (2, RakatKind.sunnah),
    (2, RakatKind.nafl),
    (3, RakatKind.witr),
    (2, RakatKind.nafl),
  ]),
];

const fridayRakats = PrayerRakats('Jumu’ah', [
  (4, RakatKind.sunnah),
  (2, RakatKind.farz),
  (4, RakatKind.sunnah),
  (2, RakatKind.optionalSunnah),
], note: 'On Friday in congregation, in place of Dhuhr');

/// Rakats of this kind in the five prayers of one day.
int rakatsPerDay(RakatKind kind) => [
  for (final p in dailyRakats)
    for (final (n, k) in p.rakats)
      if (k == kind) n,
].fold(0, (a, b) => a + b);

const rakatSources = <Reference>[
  HadithReference(11249, {HadithBook.bukhari: '1182'}),
  HadithReference(11252, {
    HadithBook.abuDawud: null,
    HadithBook.tirmidhi: null,
    HadithBook.ahmad: null,
  }),
  HadithReference(11271, {
    HadithBook.abuDawud: null,
    HadithBook.tirmidhi: null,
    HadithBook.nasai: null,
    HadithBook.ibnMajah: null,
    HadithBook.ahmad: null,
  }),
  MusannafReference(5975),
  PageReference(
    'Darul Uloom Deoband, fatwa 671/1430',
    'https://islamqa.org/hanafi/darulifta-deoband/109003/how-many-rakats-in-hanafi-fiqh-daily-prayers/',
  ),
  PageReference(
    'Darul Uloom Deoband, fatwa 725/1431',
    'https://islamqa.org/hanafi/darulifta-deoband/27545/how-many-sunnah-rakats-are-to-be-offered-during-jum-ah-salaah/',
  ),
];
