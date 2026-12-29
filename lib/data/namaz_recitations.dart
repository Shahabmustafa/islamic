// Written by tool/build_namaz_texts.py. Do not edit.

/// Words of the prayer, cut unchanged out of a published text.
class Recitation {
  const Recitation(this.arabic, this.meanings);

  final String arabic;

  /// By language code. A language that the source has no translation in is
  /// left out; English is always there.
  final Map<String, String> meanings;
}

abstract final class Recitations {
  static const takbeer = Recitation(
    'اللهُ أَكْبَرُ',
    {
      'bn': 'আল্লাহ সবচেয়ে মহান',
      'de': 'Allah ist der Größte',
      'en': 'Allah is the Greatest',
      'fa': 'الله بزرگ‌تر است',
      'fr': 'Allah est plus grand que tout',
      'ha': 'Allah ne Mafi girma',
      'hi': 'अल्लाह सबसे बड़ा है',
      'id': 'Allah Mahabesar',
      'ps': 'الله ستر دی',
      'si': 'අල්ලාහ් අති ශ්‍රේෂ්ඨය',
      'ta': 'அல்லாஹ் மிகப்பெரியவன்',
      'tr': 'Allah en büyüktür',
      'ur': 'اللہ سب سے بڑا ہے',
    },
  );
  static const sana = Recitation(
    'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ',
    {
      'bn': 'হে আল্লাহ! আপনার পবিত্রতা ও আপনার প্রশংসা এবং আপনার নাম বড়ই বরকতময়, আপনার প্রতিপত্তি অতি উচ্চ। আর আপনি ব্যতীত অন্য কোনো হক্ব ইলাহ্ নেই',
      'en': 'Glory be to You, O Allah, and praise. Blessed is Your name, exalted is Your greatness, and there is nothing worthy of worship but You',
      'fa': 'پروردگارا، تو را از ناتوانی ها و ناشايستی ها، پاک و منزّه می دانم و ستايش و سپاس تو را بيان می دارم و نام تو، بزرگ و با برکت است و عظمت و بزرگی تو، والا و ارجمند است و هيچ معبود بر حقّی جز تو نيست',
      'fr': 'Gloire et Pureté à Toi, ô Allah et par Ta Louange ! Béni soit-Ton Nom et Élevé sois-Tu ! Il n’y a aucune divinité, digne d’adoration, en dehors de Toi !',
      'hi': 'ऐ अल्लाह, तू पवित्र है अपनी प्रशंसा समेत, तेरा नाम बड़ी बरकत वाला है, तेरी शान बड़ी बुलंद है और तेरे सिवा कोई सच्चा पूज्य नहीं।',
      'id': 'Maha Suci Engkau ya Allah dan dengan memuji-Mu, Maha berkah nama-Mu, Maha tinggi kemuliaan-Mu, dan tidak ada Ilah selain Engkau',
      'tr': 'Allah’ım! Seni tesbîh ve sana hamd ederim. İsmin mübârek, şânın yücedir. Senden başka ibâdete lâyık hiçbir ilah yoktur.',
      'ur': 'اے اللہ! تو اپنی تعریف کے ساتھ پاک ہے اور تیرا نام بابرکت ہے، تیری بزرگی بہت بلند ہے اور تیرے علاوہ کوئی معبود نہیں',
    },
  );
  static const taawwudh = Recitation(
    'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
    {
      'bn': 'আমি বিতাড়িত শয়তান হতে আল্লাহর নিকট পানাহ চাই',
      'de': 'Ich suche Zuflucht bei Allah vor dem verfluchten Satan',
      'en': 'I seek refuge with Allah from the accursed devil',
      'ha': 'Ina neman tsarin Allah daga Shaiɗan abin jefewa',
      'si': 'හෙළා දමන ලද ෂෙයිතාන්ගෙන් සිට ආරක්ෂාව මම අල්ලාහ්ගෙන් පතමි.',
      'ta': 'எடுத்தெறியப்பட்ட ஷைத்தானை விட்டும் அல்லாஹ்விடம் பாதுகாப்புத் தேடுகின்றேன்',
      'tr': 'Kovulmuş Şeytan\'dan Allah\'a sığınırım',
      'ur': 'میں شیطان مردود سے اللہ کی پناہ میں آتا ہوں',
    },
  );
  static const ruku = Recitation(
    'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
    {
      'en': 'Glory be to my Lord, the Greatest',
      'fr': 'Gloire et Pureté à mon Seigneur, le Majestueux',
      'id': 'Mahasuci Tuhanku Yang Maha Agung',
      'tr': 'En yüce olan Rabbimi her türlü noksanlıktan tenzih ederim',
    },
  );
  static const rising = Recitation(
    'سَمِعَ اللهُ لِمَنْ حَمِدَهُ، اللَّهُمَّ رَبَّنَا لَكَ الْحَمْدُ',
    {
      'bn': 'প্রশংসাকারীর প্রশংসা আল্লাহ শুনেন\nহে আল্লাহ! আমাদের রব, প্রশংসা আপনারই জন্য',
      'de': 'Allah hört den, der Ihn lobt\nO Allah, unser Herr, Dir gebührt das Lob',
      'en': 'Allah hears he who praises Him\nO Allah, our Lord, to You is the praise',
      'fa': 'الله شنید آنکه را حمدش گفت\nبارالها و پروردگارا، حمد و ستایش از آن توست',
      'fr': 'Allah a entendu quiconque L\'a loué\nÔ Allah ! Notre Seigneur ! La louange T\'appartient',
      'ha': 'Allah Ya ji wanda ya gode maSa\nya Allah Ubangijimmu godiya ta tabbata gareKa',
      'hi': 'अल्लाह ने उसकी सुन ली, जिसने उसकी प्रशंसा की\nऐ अल्लाह! हमारे रब! तेरी ही प्रशंसा है',
      'id': 'Allah Maha Mendengar orang yang memuji-Nya\nYa Allah, Tuhan kami, hanya milik-Mu seluruh pujian',
      'ps': 'الله د هغه چا - وینا - واورېده چې د هغه ثنا یې وویله\nاې الله زمونږه ربه ستا لره ستاینه ده',
      'ur': 'اللہ نے اس کی سن لی، جس نے اس کی تعریف کی\nاے اللہ! ہمارے رب! تیری ہی تعریف ہے',
    },
  );
  static const sajda = Recitation(
    'سُبْحَانَ رَبِّيَ الْأَعْلَى',
    {
      'en': 'Glory be to My Lord, the Most High',
      'fr': 'Gloire et Pureté à mon Seigneur, le Très-Haut',
      'id': 'Mahasuci Tuhanku Yang Maha Luhur',
      'tr': 'En yüce olan Rabbimi her türlü noksanlıktan tenzih ederim',
    },
  );
  static const sitting = Recitation(
    'رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي',
    {
      'bn': 'হে আমার রব, তুমি আমাকে ক্ষমা করো। হে আমার রব, তুমি আমাকে ক্ষমা করো',
      'de': 'Mein Herr, vergib mir, mein Herr, vergib mir.',
      'en': 'My Lord, forgive me; my Lord, forgive me',
      'fr': 'Seigneur ! Pardonne-moi ! Seigneur ! Pardonne-moi.',
      'ha': 'Ya Ubangijina Ka gafarta mini, ya Ubangijina Ka gafarta min',
      'hi': 'ऐ मेरे रब! मुझे क्षमा कर दे। ऐ मेरे रब! मुझे क्षमा कर दे।',
      'id': 'Tuhanku, ampunilah aku. Tuhanku, ampunilah aku',
      'ps': 'ربه ما ته بښنه وکړه، ربه ما ته بښنه وکړه',
      'ta': 'எனது இரட்சகனே! எனக்கு மன்னிப்பளிப்பாயாக, எனது இரட்சகனே! எனக்கு மன்னிப்பளிப்பாயாக',
      'ur': 'اے میرے رب! مجھے بخش دے۔ اے میرے رب مجھے بخش دے۔',
    },
  );
  static const tashahhud = Recitation(
    'التَّحِيَّاتُ لِلَّهِ، وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لاَ إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
    {
      'bn': 'সকল বড়ত্ব ও প্রশংসা,সালাতসমূহ:এমনকি সকল মৌখিক, দৈহিক,আর্থিক ও অন্তর্গত ‘ইবাদত  এবং সকল পবিত্রতা-উত্তমতা আল্লাহরই জন্য। হে নবী ! আপনার উপর আল্লাহর পক্ষ থেকে সবধরনের নিরাপত্তা, রহমত ও বরকত বর্ষিত হোক।বর্ষিত হোক সকল বিপদ থেকে নিরাপত্তা-সালাম আমাদের এবং আল্লাহর নেক বান্দাদের উপর। আমি সাক্ষ্য দিচ্ছি যে, আল্লাহ ব্যতীত প্রকৃত কোনো মা‘বূদ নেই এবং আমি আরো সাক্ষ্য দিচ্ছি যে, নিশ্চয়ই মুহাম্মাদ তাঁর বান্দা ও রাসূল।',
      'de': 'Alle Ehrerweisungen, Gebete und schöne Worte gebühren Allah. Der Friede sei auf dir, o Prophet, die Barmherzigkeit Allahs und Sein Segen. Der Friede sei auf uns und den rechtschaffenen Dienern Allahs. Ich bezeuge, dass niemand würdig ist angebetet zu werden außer Allah und ich bezeuge, dass Muhammad Sein Diener und Gesandter ist.',
      'en': 'Greetings, prayers, and good things are due to Allah. May the peace, mercy, and blessings of Allah be upon you, O Prophet. Peace be upon us and upon the righteous slaves of Allah. I bear witness that there is no god but Allah, and I bear witness that Muhammad is His slave and Messenger',
      'fa': '«التَّحِيَّات لله»: تحیات یعنی هر گفتار یا کرداری که دال بر تعظیم باشد؛ همهٔ این بزرگداشت‌ها شایستهٔ الله عزوجل است.\n«الصَّلَوَاتُ»: همان صلاة یعنی نماز معروف است که فرض و نفل آن برای الله تعالی است.\n«الطَّيِّبَاتُ»: گفتارها و کردارها و اوصاف پاکی است که دال بر کمال هستند؛ همهٔ اینها شایستهٔ الله تعالی است.\n«السلام عليك أيها النبي ورحمة الله وبركاته»: دعایی است برای پیامبر جهت سالم ماندن از هر آفت و امر ناپسندی و افزون‌طلبی هر خیر و خوبی برای ایشان.\n«السلام علينا وعلى عباد الله الصالحين»: دعایی است برای سلامت نمازگزار و هر بندهٔ نیکوکاری در آسمان و زمین.\n«أشهد أن لا إله إلا الله»: یعنی به قطع اقرار می‌کنم که معبودی به حق نیست جز الله.\n«وأَنَّ مُحَمَّدًا عَبْدُهُ ورسولُهُ»: به بندگی ایشان و اینکه آخرین پیامبر است معترفم.',
      'fr': 'Les salutations sont à Allah, ainsi que les prières et les bonnes choses. Que le salut soit sur toi, ô Prophète, ainsi que la miséricorde d’Allah et Sa bénédiction. Que le salut soit sur nous et sur les vertueux serviteurs d’Allah. Je témoigne qu’il n’y a aucune divinité [digne d’adoration] excepté Allah et je témoigne que Muḥammad est Son serviteur et Son Messager.',
      'ha': '(Tsarkakan) Gaisuwa ta tabbata ga Allah, da salloli da tsarkake-tsarkake, aminci ya tabbata agareka Ya kai wannan Annabi da rahamar Allah da albarkarSa, aminci ya tabbata agaremu da bayin Allah na gari, ina shaida cewa babu abin bautawa da gaskiya sai Allah, kuma ina shaida cewa Annabi Muhammadu bawanSa ne kuma ManzonSa ne',
      'hi': 'सारे सम्मान सूचक कथन एवं कार्य, नमाज़ें और सारे पवित्र कथन, कार्य एवं गुण अल्लाह के लिए हैं। ऐ नबी! आपके लिए शांति तथा सुरक्षा हो, अल्लाह की कृपा हो और उसकी बरकतें हों। हमारे तथा अल्लाह के सदाचारी बंदों के लिए भी शांति तथा सुरक्षा हो। मैं गवाही देता हूँ कि अल्लाह के अतिरिक्त कोई सत्य पूज्य नहीं है, और मैं गवाही देता हूँ कि मुहम्मद अल्लाह के बंदे और उसके रसूल हैं।',
      'id': 'Segala ucapan selamat, salat dan kebaikan hanya milik Allah. Semoga keselamatan terlimpah kepadamu, wahai Nabi, dan rahmat Allah serta berkah-Nya. Semoga keselamatan terlimpah pada kami dan hamba-hamba Allah yang saleh. Aku bersaksi bahwa tiada ilah yang berhak disembah selain Allah dan aku bersaksi bahwa Muhammad adalah hamba dan utusan-Nya',
      'ps': 'ټولې ستاینې ژبنې، بدني، او مالي عبادتونه الله جل جلاله لره دي، سلام او د الله رحمتونه او برکتونه دې وي پر تا ای پیغمبره، سلام دې وي پر مونږ او د الله پر نیکو بنده ګانو، ګواهي ورکوم چې له الله تعالی پرته بل هېڅوک د عبادت وړ نشته او ګواهي ورکوم چې محمد صلی الله علیه وسلم د الله بنده او رسول دی',
      'ta': 'அனைத்துக் காணிக்கைகளும் வணக்கங்களும்-தொழுகைகளும்- பாராட்டுகளும் அல்லாஹ்வுக்கே உரியன. நபியே! உங்களின் மீது சாந்தியும் அல்லாஹ்வின் அருளும் சுபிட்சமும் நிலவட்டுமாக! எங்களின் மீதும் அல்லாஹ்வின் நல்லடியார்களின் மீதும் சாந்தி நிலவட்டுமாக! வணக்கத்திற்குரியவன் அல்லாஹ் ஒருவனைத் தவிர வேறெருவமில்லை என்று நான் உறுதி கூறுகிறேன். மேலும், முஹம்மத்(ஸல்) அவர்கள் அல்லாஹ்வின் அடியாராகவும் தூதராகவும் இருக்கிறார்கள் என்றும் நான் உறுதி கூறுகிறேன்)',
      'tr': '"Et-tahıyyâtü lillâhi": Tazim içeren bütün söz ve fiiller bu kapsama girmektedir. Bütün bu tazimler Allah -Azze ve Celle-\'nin hakkıdır.\n"es-salevâtu": Farzları ve nafileleri ile bütün namazlar Allah Teâlâ\'ya aittir.\n"et-tayyibâtu": Mükemmelliği ifade eden güzel söz, fiil ve özelliklerdir. Bütün bunlar Allah Teâlâ\'nın hakkıdır.\n"Esselâmu aleyke eyyuhen-Nebiyyu ve rahmetullâhi ve berakâtuh": Nebi -sallallahu aleyhi ve sellem-\'in her türlü musibet ve zarardan selamette olması, her türlü hayrın onun için artması ve bereketlenmesi için niyazda bulunmaktır.\n"Esselâmu aleynâ ve alâ ibâdillâhis-sâlihîn": Namaz kılan, yerlerde ve gökte bulunan bütün salih kullar için selamette olmalarını niyaz etmektir.\n"Eşhedu en lâ ilâhe illallâh": Allah\'tan başka hak ilah olmadığını kesin bir şekilde ikrar ve kabul ediyorum.\n"ve enne Muhammeden abduhu ve rasûluhu": Peygamber Efendimiz -sallallahu aleyhi ve sellem-\'in kulluğunu ve son peygamber olduğunu ikrar ve kabul ediyorum.',
      'ur': '"التَّحِيَّات لله" : اس سے مراد ہر وہ قول یا فعل ہے جو تعظیم پر دلالت کرتا ہو۔ اس طرح کے سارے اقوال اور افعال کا مستحق صرف اللہ ہے۔\n"الصَّلَوَاتُ" : یعنی ساری نمازیں، فرض ہوں کہ نفل اللہ کے لیے ہیں۔\n"الطَّيِّبَاتُ" : پاکی اور کمال پر دلالت کرنے والے سارے اقوال، افعال اور اوصاف اللہ تعالی کے لیے ہیں۔\n"السلام عليك أيها النبي ورحمة الله وبركاته" : آپ صلی اللہ علیہ وسلم کے لیے ہر آفت اور ناپسندیدہ چیز سے سلامتی اور ہر بھلائی میں اضافہ اور کثرت کی دعا۔\n"السلام علينا وعلى عباد الله الصالحين" : نمازی اور آسمان اور زمین میں رہنے والے ہر صالح بندے کے لیے سلامتی کی دعا۔\n"أشهد أن لا إله إلا الله" : یعنی پورے یقین کے ساتھ اس بات کا اقرار کرتا ہوں کہ اللہ کے سوا کوئی برحق معبود نہيں ہے۔\n"وأَنَّ مُحَمَّدًا عَبْدُهُ ورسولُهُ" : میں آپ کے اللہ کا بندہ ہونے اور آخری رسول ہونے کا اقرار کرتا ہوں۔',
    },
  );
  static const durood = Recitation(
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
    {
      'bn': 'হে আল্লাহ! তুমি মুহাম্মাদের উপর এবং মুহাম্মাদের পরিবার-পরিজনের উপর রহমত বর্ষন করো। যেমন তুমি রহমত বর্ষন করেছো ইবরাহীমের উপর। নিশ্চয় তুমি প্রশংসিত ও মহিমান্বিত। হে আল্লাহ! তুমি বরকত নাযিল করো মুহাম্মাদের উপর এবং মুহাম্মাদের পরিবার পরিজনের উপর যেমন বরকত নাযিল করেছো ইবরাহীমের উপর। নিশ্চয় তুমি প্রশংসিত ও মহিমান্বিত।',
      'de': 'O Allah, sende Segen auf Muhammad und auf die Familie Muhammads, so wie Du Segen auf die Familie Ibrahims gesandt hast. Wahrlich, Du bist der Preiswürdige, der Ruhmreiche. O Allah, segne Muhammad und die Familie Muhammads, so wie Du die Familie Ibrahims gesegnet hast. Wahrlich, Du bist der Preiswürdige, der Ruhmreiche.',
      'en': 'O Allah, bestow Your grace upon Muhammad and the family of Muhammad just as You bestowed Your grace upon the family of Abraham. Verily, You are Praiseworthy, All-Glorious. O Allah, bless Muhammad and the family of Muhammad just as You blessed the family of Abraham. Verily, You are Praiseworthy, All-Glorious',
      'fa': 'بارالها، بر محمد و بر آل محمد درود بفرست چنانکه بر آل ابراهیم درود ارزانی داشتی، همانا تو ستوده‌شده و باشکوهی، بارالها بر محمد و بر آل محمد برکت ارزانی دار چنانکه بر آل ابراهیم برکت ارزانی داشتی، براستی تو ستوده شده و با شکوهی',
      'fr': 'Ô Allah ! Prie sur Muhammad et sur la famille de Muhammad, comme Tu as prié sur Ibrâhîm et sur la famille d\'Ibrahîm. Certes, Tu es Digne de louanges, Majestueux. Ô Allah ! Bénis Muhammad et la famille de Muhammad, comme Tu as béni Ibrâhîm et la famille d\'Ibrâhîm. Certes, Tu es Digne de louanges, Majestueux.',
      'ha': 'Ya Allah ka yi salati ga (Annabi) Muhammad da alayen (Annabi) Muhammad, kamar yanda Ka yi salati ga (Annabi) Ibrahim da alayen (Annabi) Ibrahim, lallai cewa kai abin yabo ne  kuma Mai girma. ya Allah Ka yi albarka ga (Annabi) Muhammad da alayen (Annabi) Muhammad, kamar yadda ka yi albarka ga (Annabi) Ibrahim da alayen (Annabi) Ibrahim, lallai kai abin yabo ne  kuma Mai girma',
      'hi': 'ऐ अल्लाह! मुहम्मद और मुहम्मद के परिवार-परिजन पर रहमत नाज़िल फरमा, जैसे तूने इबराहीम के परिवार-परिजन पर रहमत नाज़िल की थी। बेशक तू प्रशंसा के योग्य और महिमावान है। ऐ अल्लाह! मुहम्मद और मुहम्मद के परिवार-परिजन पर बरकत नाज़िल फरमा, जैसे तूने इबराहीम के परिवार-परिजन पर बरकत नाज़िल की थी। बेशक तू प्रशंसा के योग्य और महिमावान है।',
      'id': 'Ya Allah! berikanlah selawat kepada Muhammad dan kepada keluarga Muhammad, sebagaimana Engkau memberikan selawat kepada keluarga Ibrahim. Sesungguhnya Engkau Maha Terpuji lagi Mahamulia. Ya Allah! berikanlah keberkahan kepada Muhammad dan kepada keluarga Muhammad, sebagaimana Engkau memberikan keberkahan kepada keluarga Ibrahim. Sesungguhnya Engkau Maha Terpuji lagi Mahamulia',
      'ps': 'یا الله! پر محمد - صلی الله علیه وسلم - او د هغه پرکورنۍ رحمت ووروه، لکه پر ابراهیم -علیه السلام- او د هغه پرکورنۍ دې چې ورولی و، بېشکه ته ستایل شوی او لوی یې. یا الله! پر محمد صلی الله علیه وسلم او د هغه پر کورنۍ برکتونه ووروه، لکه پر ابراهیم - علیه السلام - او د هغه پرکورنۍ دې چې ورولي و، بېشکه ته ستایل شوی او لوی یې',
      'si': 'අහෝ දෙවියනි! ඉබ්රාහීම් තුමාගේ පවුලේ අය වෙත ඔබ ආශිර්වාද කළාක් මෙන් මුහම්මද් තුමාණන් හා එතුමාණන්ගේ පවුලේ ඥාතීන්හට ආශිර්වාද කරත්වා! සැබැවින්ම ඔබ ප්‍රශංසාලාබීය. කීර්තිමත්ය. දෙවියනි, ඉබ්රාහීම් තුමාගේ පවුලේ උදවිය වෙත ඔබ සමෘද්ධිය ඇති කළාක් මෙන් මුහම්මද් තුමාණන්  හා මුහම්මද් තුමාගේ පවුලේ ඥාතීන්හට සමෘද්ධිය ලබා දෙත්වා! සැබැවින්ම ඔබ ප්‍රශංසාලාබීය, කීර්තිමත්ය.',
      'tr': 'Allah\'ım! İbrahim’e (ve ailesine) rahmet ettiğin gibi Muhammed -sallallahu aleyhi ve sellem-\'e ve ailesine de rahmet et. Şüphesiz sen övülmeye lâyık olan ve yüce olansın. Allah’ım! İbrahim’e (ve ailesine) hayır ve bereket lütfettiğin gibi Muhammed -sallallahu aleyhi ve sellem-\'e ve ailesine de hayır ve bereket ihsan et. Şüphesiz sen övülmeye layık olan ve yüce olansın.',
      'ur': 'اے اللہ ! محمد (ﷺ) پر اپنی رحمت نازل کر اور آل محمد (ﷺ)پر، جیسا کہ تو نے آل ابراہیم پر رحمت نازل کی ہے۔ بلاشبہ تو تعریف کیا ہوا اور پاک ہے۔ اے اللہ ! محمد (ﷺ) پر اور آل محمد (ﷺ) پر برکت نازل کر، جیسا کہ تو نے آل ابراہیم پر برکت نازل کی ہے۔ بلاشبہ تو تعریف کیا ہوا اور پاک ہے۔',
    },
  );
  static const salam = Recitation(
    'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
    {
      'en': 'May Allah\'s peace and mercy be upon you',
      'ha': 'Aminci ya tabbata agare ku da rahamar Allah',
    },
  );
  static const qunoot = Recitation(
    'اللَّهُمَّ إِنَّا نَسْتَعِينُكَ وَنَسْتَغْفِرُكَ، وَنُؤْمِنُ بِكَ وَنُثْنِي عَلَيْكَ الْخَيْرَ، وَلَا نَكْفُرُكَ وَنَخْلَعُ وَنَتْرُكُ مَنْ يَفْجُرُكَ، اللَّهُمَّ إِيَّاكَ نَعْبُدُ، وَلَكَ نُصَلِّي، وَنَسْجُدُ، وَإِلَيْكَ نَسْعَى وَنَحْفِدُ، وَنَرْجُو رَحْمَتَكَ، وَنَخْشَى عَذَابَكَ، إِنَّ عَذَابَكَ الْجِدَّ بِالْكُفَّارِ مُلْحِقٌ',
    {
      'en': 'O Allah, we seek Your help and ask for Your forgiveness, and we believe in You and praise You for all good. We do not deny You, and we disown and abandon whoever disobeys You. O Allah, You alone we worship, and to You we pray and prostrate, and to You we strive and hasten. We hope for Your mercy and fear Your punishment. Indeed, Your severe punishment will overtake the disbelievers.',
    },
  );
}
