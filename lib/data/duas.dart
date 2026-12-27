class Dua {
  const Dua({
    required this.category,
    required this.title,
    required this.urduTitle,
    required this.arabic,
    required this.urdu,
    required this.english,
    required this.reference,
  });

  final String category;
  final String title;
  final String urduTitle;
  final String arabic;
  final String urdu;
  final String english;
  final String reference;
}

const duaCategories = [
  'Morning & Evening',
  'Sleep',
  'Food',
  'Cleanliness',
  'Home & Travel',
  'Prayer & Masjid',
  'Hardship & Forgiveness',
  'Family & Knowledge',
  'Daily Life',
  'Ramadan',
];

const duas = <Dua>[
  // ───────── Morning & Evening
  Dua(
    category: 'Morning & Evening',
    title: 'Morning supplication',
    urduTitle: 'صبح کی دعا',
    arabic:
        'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
    urdu:
        'اے اللہ! تیرے ہی نام سے ہم نے صبح کی، تیرے ہی نام سے شام کی، تیرے ہی نام سے ہم جیتے ہیں اور تیرے ہی نام سے مریں گے، اور تیری ہی طرف اٹھ کر جانا ہے۔',
    english:
        'O Allah, by You we enter the morning and by You we enter the evening; by You we live and by You we die, and to You is the resurrection.',
    reference: 'Tirmidhi 3391',
  ),
  Dua(
    category: 'Morning & Evening',
    title: 'Evening supplication',
    urduTitle: 'شام کی دعا',
    arabic:
        'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
    urdu:
        'اے اللہ! تیرے ہی نام سے ہم نے شام کی، تیرے ہی نام سے صبح کی، تیرے ہی نام سے ہم جیتے ہیں اور تیرے ہی نام سے مریں گے، اور تیری ہی طرف لوٹنا ہے۔',
    english:
        'O Allah, by You we enter the evening and by You we enter the morning; by You we live and by You we die, and to You is the final return.',
    reference: 'Tirmidhi 3391',
  ),
  Dua(
    category: 'Morning & Evening',
    title: 'Sayyid al-Istighfar',
    urduTitle: 'سید الاستغفار',
    arabic:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    urdu:
        'اے اللہ! تو میرا رب ہے، تیرے سوا کوئی معبود نہیں، تو نے مجھے پیدا کیا اور میں تیرا بندہ ہوں، اور اپنی طاقت بھر تیرے عہد و وعدے پر قائم ہوں۔ میں نے جو کچھ کیا اس کے شر سے تیری پناہ مانگتا ہوں۔ میں تیری نعمت کا اقرار کرتا ہوں اور اپنے گناہ کا اعتراف کرتا ہوں، پس مجھے بخش دے کیونکہ تیرے سوا کوئی گناہ نہیں بخش سکتا۔',
    english:
        'O Allah, You are my Lord; there is no god but You. You created me and I am Your servant, and I keep Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me and I acknowledge my sin, so forgive me, for none forgives sins but You.',
    reference: 'Sahih al-Bukhari 6306',
  ),
  // ───────── Sleep
  Dua(
    category: 'Sleep',
    title: 'Before sleeping',
    urduTitle: 'سونے سے پہلے',
    arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    urdu:
        'اے اللہ! تیرے ہی نام سے میں مرتا ہوں (سوتا ہوں) اور جیتا ہوں (جاگتا ہوں)۔',
    english: 'In Your name, O Allah, I die and I live.',
    reference: 'Sahih al-Bukhari 6324',
  ),
  Dua(
    category: 'Sleep',
    title: 'On waking up',
    urduTitle: 'نیند سے جاگنے کی دعا',
    arabic:
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    urdu:
        'تمام تعریف اللہ کے لیے ہے جس نے ہمیں مارنے (سلانے) کے بعد زندہ (بیدار) کیا، اور اسی کی طرف اٹھ کر جانا ہے۔',
    english:
        'All praise is for Allah who gave us life after causing us to die, and to Him is the resurrection.',
    reference: 'Sahih al-Bukhari 6312',
  ),
  // ───────── Food
  Dua(
    category: 'Food',
    title: 'Before eating',
    urduTitle: 'کھانے سے پہلے',
    arabic: 'بِسْمِ اللَّهِ',
    urdu:
        'اللہ کے نام سے (شروع کرتا ہوں)۔ اگر شروع میں بھول جائیں تو یاد آنے پر کہیں: «بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ»۔',
    english:
        'In the name of Allah. If you forget at the start, say when you remember: "Bismillahi awwalahu wa akhirahu".',
    reference: 'Abu Dawud 3767, Tirmidhi 1858',
  ),
  Dua(
    category: 'Food',
    title: 'After eating',
    urduTitle: 'کھانے کے بعد',
    arabic:
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    urdu:
        'تمام تعریف اللہ کے لیے ہے جس نے مجھے یہ کھانا کھلایا اور میری کسی طاقت و قوت کے بغیر مجھے عطا فرمایا۔',
    english:
        'Praise be to Allah who fed me this and provided it for me without any might or power on my part.',
    reference: 'Abu Dawud 4023, Tirmidhi 3458',
  ),
  // ───────── Cleanliness
  Dua(
    category: 'Cleanliness',
    title: 'Entering the toilet',
    urduTitle: 'بیت الخلا میں داخل ہونے کی دعا',
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    urdu: 'اے اللہ! میں ناپاک جنوں (نر و مادہ) کے شر سے تیری پناہ مانگتا ہوں۔',
    english: 'O Allah, I seek refuge in You from male and female evil spirits.',
    reference: 'Sahih al-Bukhari 142, Sahih Muslim 375',
  ),
  Dua(
    category: 'Cleanliness',
    title: 'Leaving the toilet',
    urduTitle: 'بیت الخلا سے نکلنے کی دعا',
    arabic: 'غُفْرَانَكَ',
    urdu: 'اے اللہ! میں تیری بخشش چاہتا ہوں۔',
    english: 'I seek Your forgiveness.',
    reference: 'Abu Dawud 30, Tirmidhi 7',
  ),
  Dua(
    category: 'Cleanliness',
    title: 'After wudu',
    urduTitle: 'وضو کے بعد',
    arabic:
        'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
    urdu:
        'میں گواہی دیتا ہوں کہ اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے اس کا کوئی شریک نہیں، اور میں گواہی دیتا ہوں کہ محمد ﷺ اس کے بندے اور رسول ہیں۔',
    english:
        'I bear witness that there is no god but Allah alone, with no partner, and I bear witness that Muhammad is His servant and Messenger.',
    reference: 'Sahih Muslim 234',
  ),
  // ───────── Home & Travel
  Dua(
    category: 'Home & Travel',
    title: 'Leaving home',
    urduTitle: 'گھر سے نکلتے وقت',
    arabic:
        'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    urdu:
        'اللہ کے نام سے، میں نے اللہ پر بھروسا کیا، اور گناہ سے بچنے کی طاقت اور نیکی کی قوت اللہ ہی کی مدد سے ہے۔',
    english:
        'In the name of Allah, I place my trust in Allah; there is no might nor power except with Allah.',
    reference: 'Abu Dawud 5095, Tirmidhi 3426',
  ),
  Dua(
    category: 'Home & Travel',
    title: 'Entering home',
    urduTitle: 'گھر میں داخل ہوتے وقت',
    arabic:
        'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى رَبِّنَا تَوَكَّلْنَا',
    urdu:
        'اللہ کے نام سے ہم داخل ہوئے، اللہ کے نام سے ہم نکلے، اور اپنے رب ہی پر ہم نے بھروسا کیا۔ (پھر گھر والوں کو سلام کریں۔)',
    english:
        'In the name of Allah we enter, in the name of Allah we leave, and upon our Lord we rely. (Then greet your family with salam.)',
    reference: 'Abu Dawud 5096',
  ),
  Dua(
    category: 'Home & Travel',
    title: 'Dua for travel',
    urduTitle: 'سفر کی دعا',
    arabic:
        'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    urdu:
        'پاک ہے وہ ذات جس نے اس (سواری) کو ہمارے تابع کر دیا، حالانکہ ہم اسے قابو میں لانے والے نہ تھے، اور بے شک ہم اپنے رب ہی کی طرف لوٹنے والے ہیں۔',
    english:
        'Glory to Him who has subjected this to us, and we could never have done it ourselves; and to our Lord we shall surely return.',
    reference: 'Quran 43:13-14; Sahih Muslim 1342',
  ),
  // ───────── Prayer & Masjid
  Dua(
    category: 'Prayer & Masjid',
    title: 'Entering the masjid',
    urduTitle: 'مسجد میں داخل ہونے کی دعا',
    arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    urdu: 'اے اللہ! میرے لیے اپنی رحمت کے دروازے کھول دے۔',
    english: 'O Allah, open for me the doors of Your mercy.',
    reference: 'Sahih Muslim 713',
  ),
  Dua(
    category: 'Prayer & Masjid',
    title: 'Leaving the masjid',
    urduTitle: 'مسجد سے نکلنے کی دعا',
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    urdu: 'اے اللہ! میں تجھ سے تیرے فضل کا سوال کرتا ہوں۔',
    english: 'O Allah, I ask You of Your bounty.',
    reference: 'Sahih Muslim 713',
  ),
  Dua(
    category: 'Prayer & Masjid',
    title: 'After the adhan',
    urduTitle: 'اذان کے بعد کی دعا',
    arabic:
        'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ',
    urdu:
        'اے اللہ! اس کامل پکار اور قائم ہونے والی نماز کے رب! محمد ﷺ کو وسیلہ اور فضیلت عطا فرما، اور انہیں اس مقامِ محمود پر پہنچا جس کا تو نے ان سے وعدہ کیا ہے۔',
    english:
        'O Allah, Lord of this perfect call and established prayer, grant Muhammad the intercession and favour, and raise him to the praised station You have promised him.',
    reference: 'Sahih al-Bukhari 614',
  ),
  Dua(
    category: 'Prayer & Masjid',
    title: 'Establishing prayer',
    urduTitle: 'نماز قائم رکھنے کی دعا',
    arabic:
        'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
    urdu:
        'اے میرے رب! مجھے نماز قائم کرنے والا بنا اور میری اولاد میں سے بھی۔ اے ہمارے رب! میری دعا قبول فرما۔',
    english:
        'My Lord, make me an establisher of prayer, and from my descendants. Our Lord, accept my supplication.',
    reference: 'Quran 14:40',
  ),
  // ───────── Hardship & Forgiveness
  Dua(
    category: 'Hardship & Forgiveness',
    title: 'In distress',
    urduTitle: 'پریشانی کے وقت',
    arabic:
        'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الْأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ',
    urdu:
        'اللہ کے سوا کوئی معبود نہیں، جو عظمت والا اور بردبار ہے۔ اللہ کے سوا کوئی معبود نہیں، جو عرشِ عظیم کا رب ہے۔ اللہ کے سوا کوئی معبود نہیں، جو آسمانوں کا رب، زمین کا رب اور عرشِ کریم کا رب ہے۔',
    english:
        'There is no god but Allah, the Mighty, the Forbearing. There is no god but Allah, Lord of the Mighty Throne. There is no god but Allah, Lord of the heavens, Lord of the earth and Lord of the noble Throne.',
    reference: 'Sahih al-Bukhari 6346',
  ),
  Dua(
    category: 'Hardship & Forgiveness',
    title: 'Against worry and debt',
    urduTitle: 'غم، فکر اور قرض سے پناہ',
    arabic:
        'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْبُخْلِ وَالْجُبْنِ وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    urdu:
        'اے اللہ! میں فکر، غم، عاجزی، سستی، بخل، بزدلی، قرض کے بوجھ اور لوگوں کے غلبے سے تیری پناہ مانگتا ہوں۔',
    english:
        'O Allah, I seek refuge in You from worry and grief, helplessness and laziness, miserliness and cowardice, the burden of debt and being overpowered by men.',
    reference: 'Sahih al-Bukhari 6369',
  ),
  Dua(
    category: 'Hardship & Forgiveness',
    title: 'Dua of Yunus (AS)',
    urduTitle: 'دعائے یونس علیہ السلام',
    arabic:
        'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    urdu:
        'تیرے سوا کوئی معبود نہیں، تو پاک ہے، بے شک میں ہی ظالموں میں سے تھا۔',
    english:
        'There is no god but You; glory be to You. Indeed, I have been among the wrongdoers.',
    reference: 'Quran 21:87; Tirmidhi 3505',
  ),
  Dua(
    category: 'Hardship & Forgiveness',
    title: 'Good in both worlds',
    urduTitle: 'دنیا و آخرت کی بھلائی',
    arabic:
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    urdu:
        'اے ہمارے رب! ہمیں دنیا میں بھی بھلائی دے اور آخرت میں بھی بھلائی دے، اور ہمیں آگ کے عذاب سے بچا۔',
    english:
        'Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
    reference: 'Quran 2:201; Sahih al-Bukhari 4522',
  ),
  Dua(
    category: 'Hardship & Forgiveness',
    title: 'Visiting the sick',
    urduTitle: 'بیمار کی عیادت',
    arabic: 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
    urdu:
        'کوئی حرج نہیں، ان شاء اللہ (یہ بیماری) گناہوں سے پاکیزگی کا ذریعہ ہے۔',
    english: 'No harm; it is a purification, if Allah wills.',
    reference: 'Sahih al-Bukhari 3616',
  ),
  // ───────── Family & Knowledge
  Dua(
    category: 'Family & Knowledge',
    title: 'For parents',
    urduTitle: 'والدین کے لیے دعا',
    arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    urdu:
        'اے میرے رب! ان دونوں پر رحم فرما جیسا کہ انہوں نے بچپن میں مجھے پالا۔',
    english:
        'My Lord, have mercy upon them as they brought me up when I was small.',
    reference: 'Quran 17:24',
  ),
  Dua(
    category: 'Family & Knowledge',
    title: 'Increase in knowledge',
    urduTitle: 'علم میں اضافے کی دعا',
    arabic: 'رَبِّ زِدْنِي عِلْمًا',
    urdu: 'اے میرے رب! میرے علم میں اضافہ فرما۔',
    english: 'My Lord, increase me in knowledge.',
    reference: 'Quran 20:114',
  ),
  Dua(
    category: 'Family & Knowledge',
    title: 'Righteous family',
    urduTitle: 'نیک اہل و عیال کی دعا',
    arabic:
        'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    urdu:
        'اے ہمارے رب! ہمیں اپنی بیویوں اور اولاد کی طرف سے آنکھوں کی ٹھنڈک عطا فرما اور ہمیں پرہیزگاروں کا امام بنا۔',
    english:
        'Our Lord, grant us from our spouses and offspring comfort to our eyes and make us a leader for the righteous.',
    reference: 'Quran 25:74',
  ),
  // ───────── Daily Life
  Dua(
    category: 'Daily Life',
    title: 'Wearing new clothes',
    urduTitle: 'نیا لباس پہننے کی دعا',
    arabic:
        'اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ أَسْأَلُكَ خَيْرَهُ وَخَيْرَ مَا صُنِعَ لَهُ وَأَعُوذُ بِكَ مِنْ شَرِّهِ وَشَرِّ مَا صُنِعَ لَهُ',
    urdu:
        'اے اللہ! تیرے ہی لیے تعریف ہے، تو نے مجھے یہ پہنایا۔ میں تجھ سے اس کی بھلائی اور جس مقصد کے لیے یہ بنا اس کی بھلائی مانگتا ہوں، اور اس کے شر اور جس مقصد کے لیے بنا اس کے شر سے پناہ مانگتا ہوں۔',
    english:
        'O Allah, to You belongs all praise; You clothed me with it. I ask You for its good and the good it was made for, and I seek refuge in You from its evil and the evil it was made for.',
    reference: 'Abu Dawud 4020, Tirmidhi 1767',
  ),
  Dua(
    category: 'Daily Life',
    title: 'Looking in the mirror',
    urduTitle: 'آئینہ دیکھتے وقت',
    arabic: 'اللَّهُمَّ أَنْتَ حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
    urdu: 'اے اللہ! تو نے میری صورت اچھی بنائی، پس میرے اخلاق بھی اچھے کر دے۔',
    english:
        'O Allah, You have made my form beautiful, so make my character beautiful too.',
    reference: 'Musnad Ahmad 3823',
  ),
  Dua(
    category: 'Daily Life',
    title: 'When it rains',
    urduTitle: 'بارش کے وقت',
    arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
    urdu: 'اے اللہ! اسے نفع بخش بارش بنا دے۔',
    english: 'O Allah, make it a beneficial rain.',
    reference: 'Sahih al-Bukhari 1032',
  ),
  Dua(
    category: 'Daily Life',
    title: 'After sneezing',
    urduTitle: 'چھینک آنے پر',
    arabic: 'الْحَمْدُ لِلَّهِ',
    urdu:
        'چھینکنے والا کہے: «الحمد للہ»۔ سننے والا کہے: «يَرْحَمُكَ اللَّهُ» (اللہ تم پر رحم کرے)۔ چھینکنے والا جواب دے: «يَهْدِيكُمُ اللَّهُ وَيُصْلِحُ بَالَكُمْ» (اللہ تمہیں ہدایت دے اور تمہارا حال درست کرے)۔',
    english:
        'The sneezer says "Alhamdulillah". The listener says "Yarhamukallah". The sneezer replies "Yahdikumullahu wa yuslihu balakum".',
    reference: 'Sahih al-Bukhari 6224',
  ),
  Dua(
    category: 'Daily Life',
    title: 'Seeing the new moon',
    urduTitle: 'نیا چاند دیکھ کر',
    arabic:
        'اللَّهُمَّ أَهِلَّهُ عَلَيْنَا بِالْأَمْنِ وَالْإِيمَانِ وَالسَّلَامَةِ وَالْإِسْلَامِ رَبِّي وَرَبُّكَ اللَّهُ',
    urdu:
        'اے اللہ! اس چاند کو ہم پر امن، ایمان، سلامتی اور اسلام کے ساتھ طلوع فرما۔ (اے چاند!) میرا اور تیرا رب اللہ ہے۔',
    english:
        'O Allah, bring it over us with security and faith, with safety and Islam. My Lord and your Lord is Allah.',
    reference: 'Tirmidhi 3451',
  ),
  // ───────── Ramadan
  Dua(
    category: 'Ramadan',
    title: 'Breaking the fast',
    urduTitle: 'افطار کی دعا',
    arabic:
        'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    urdu: 'پیاس بجھ گئی، رگیں تر ہو گئیں اور ان شاء اللہ اجر ثابت ہو گیا۔',
    english:
        'The thirst is gone, the veins are moistened, and the reward is confirmed, if Allah wills.',
    reference: 'Abu Dawud 2357',
  ),
  Dua(
    category: 'Ramadan',
    title: 'Laylat al-Qadr',
    urduTitle: 'شبِ قدر کی دعا',
    arabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    urdu:
        'اے اللہ! بے شک تو معاف کرنے والا ہے، معافی کو پسند کرتا ہے، پس مجھے معاف فرما دے۔',
    english: 'O Allah, You are Forgiving and love forgiveness, so forgive me.',
    reference: 'Tirmidhi 3513, Ibn Majah 3850',
  ),
];
