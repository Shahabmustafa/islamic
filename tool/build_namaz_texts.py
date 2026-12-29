"""Writes lib/data/namaz_recitations.dart: what is said in the prayer.

No text is typed here as new content. The Arabic and the meanings are cut out
of published texts, and the script stops when a passage is not in its source:

* assets/hadith (HadeethEnc.com, see tool/build_hadith_assets.py).
* Musannaf Ibn Abi Shaybah. Arabic: public domain. English by Abu Sultana:
  CC0. https://huggingface.co/datasets/freococo/musannaf_ibn_abi_shaybah

    python3 -I tool/build_namaz_texts.py <musannaf_complete.json>

Run it again after tool/build_hadith_assets.py. test/namaz_test.dart compares
the result with assets/hadith.
"""

import gzip
import json
import os
import re
import sys
import unicodedata

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
LANGUAGES = "bn de en fa fr ha hi id ps si ta tr ur".split()
TEXT, EXPLANATION = 2, 3

# name: (Arabic source, Arabic, {language: (hadith, field, passages)}).
# The Arabic source is ("h", hadith number) or ("m", number in the Musannaf).
# A passage is "from the first words ... to the last words", or the whole of it.
RECITATIONS = {
    "takbeer": (("h", 65098), "اللهُ أَكْبَرُ", {
        "en": (65098, TEXT, ["Allah is the Greatest"]),
        "ur": (5475, TEXT, ["اللہ سب سے بڑا ہے"]),
        "hi": (5475, TEXT, ["अल्लाह सबसे बड़ा है"]),
        "bn": (6112, EXPLANATION, ["আল্লাহ সবচেয়ে মহান"]),
        "fa": (6112, TEXT, ["الله بزرگ‌تر است"]),
        "ps": (65012, TEXT, ["الله ستر دی"]),
        "de": (6076, TEXT, ["Allah ist der Größte"]),
        "fr": (3105, EXPLANATION, ["Allah est plus grand que tout"]),
        "id": (5475, TEXT, ["Allah Mahabesar"]),
        "tr": (6259, EXPLANATION, ["Allah en büyüktür"]),
        "ta": (5475, TEXT, ["அல்லாஹ் மிகப்பெரியவன்"]),
        "si": (2971, TEXT, ["අල්ලාහ් අති ශ්‍රේෂ්ඨය"]),
        "ha": (3791, TEXT, ["Allah ne Mafi girma"]),
    }),
    "sana": (
        ("m", 2387),
        "سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ",
        {
            "en": (10905, TEXT, ["Glory be to You, O Allah ... worthy of worship but You"]),
            "ur": (10905, TEXT, ["اے اللہ! تو اپنی تعریف ... علاوہ کوئی معبود نہیں"]),
            "bn": (10905, TEXT, ["হে আল্লাহ! আপনার পবিত্রতা ... কোনো হক্ব ইলাহ্ নেই"]),
            "fa": (10905, TEXT, ["پروردگارا، تو را ... معبود بر حقّی جز تو نيست"]),
            "fr": (10905, TEXT, ["Gloire et Pureté à Toi ... en dehors de Toi !"]),
            "hi": (10905, TEXT, ["ऐ अल्लाह, तू पवित्र है ... सच्चा पूज्य नहीं।"]),
            "id": (10905, TEXT, ["Maha Suci Engkau ya Allah ... Ilah selain Engkau"]),
            "tr": (10905, TEXT, ["Allah’ım! Seni tesbîh ... hiçbir ilah yoktur."]),
        },
    ),
    "taawwudh": (("m", 2457), "أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ", {
        "en": (3578, EXPLANATION, ["I seek refuge with Allah from the accursed devil"]),
        "ur": (3578, TEXT, ["میں شیطان مردود سے اللہ کی پناہ میں آتا ہوں"]),
        "bn": (3578, EXPLANATION, ["আমি বিতাড়িত শয়তান হতে ... পানাহ চাই"]),
        "de": (3578, EXPLANATION, ["Ich suche Zuflucht bei Allah vor dem verfluchten Satan"]),
        "ha": (3578, EXPLANATION, ["Ina neman tsarin Allah daga Shaiɗan abin jefewa"]),
        "ta": (3578, EXPLANATION, ["எடுத்தெறியப்பட்ட ஷைத்தானை ... பாதுகாப்புத் தேடுகின்றேன்"]),
        "tr": (3578, EXPLANATION, ["Kovulmuş Şeytan'dan Allah'a sığınırım"]),
        "si": (3578, TEXT, ["හෙළා දමන ලද ... අල්ලාහ්ගෙන් පතමි."]),
    }),
    "ruku": (("m", 2557), "سُبْحَانَ رَبِّيَ الْعَظِيمِ", {
        "en": (10922, EXPLANATION, ["Glory be to my Lord, the Greatest"]),
        "fr": (3727, TEXT, ["Gloire et Pureté à mon Seigneur, le Majestueux"]),
        "id": (3727, TEXT, ["Mahasuci Tuhanku Yang Maha Agung"]),
        "tr": (10922, EXPLANATION, ["En yüce olan Rabbimi ... tenzih ederim"]),
    }),
    "rising": (("h", 65101), "سَمِعَ اللهُ لِمَنْ حَمِدَهُ، اللَّهُمَّ رَبَّنَا لَكَ الْحَمْدُ", {
        "en": (65101, TEXT, ["Allah hears he who praises Him", "O Allah, our Lord, to You is the praise"]),
        "ur": (65101, TEXT, ["اللہ نے اس کی سن لی، جس نے اس کی تعریف کی", "اے اللہ! ہمارے رب! تیری ہی تعریف ہے"]),
        "bn": (65101, TEXT, ["প্রশংসাকারীর প্রশংসা আল্লাহ শুনেন", "হে আল্লাহ! আমাদের রব, প্রশংসা আপনারই জন্য"]),
        "de": (65101, TEXT, ["Allah hört den, der Ihn lobt", "O Allah, unser Herr, Dir gebührt das Lob"]),
        "fa": (65101, TEXT, ["الله شنید آنکه را حمدش گفت", "بارالها و پروردگارا، حمد و ستایش از آن توست"]),
        "fr": (65101, TEXT, ["Allah a entendu quiconque L'a loué", "Ô Allah ! Notre Seigneur ! La louange T'appartient"]),
        "ha": (65101, TEXT, ["Allah Ya ji wanda ya gode maSa", "ya Allah Ubangijimmu godiya ta tabbata gareKa"]),
        "hi": (65101, TEXT, ["अल्लाह ने उसकी सुन ली, जिसने उसकी प्रशंसा की", "ऐ अल्लाह! हमारे रब! तेरी ही प्रशंसा है"]),
        "id": (65101, TEXT, ["Allah Maha Mendengar orang yang memuji-Nya", "Ya Allah, Tuhan kami, hanya milik-Mu seluruh pujian"]),
        "ps": (65101, TEXT, ["الله د هغه چا - وینا - واورېده چې د هغه ثنا یې وویله", "اې الله زمونږه ربه ستا لره ستاینه ده"]),
    }),
    "sajda": (("m", 2557), "سُبْحَانَ رَبِّيَ الْأَعْلَى", {
        "en": (10922, EXPLANATION, ["Glory be to My Lord, the Most High"]),
        "fr": (3727, TEXT, ["Gloire et Pureté à mon Seigneur, le Très-Haut"]),
        "id": (3727, TEXT, ["Mahasuci Tuhanku Yang Maha Luhur"]),
        "tr": (10922, EXPLANATION, ["En yüce olan Rabbimi ... tenzih ederim"]),
    }),
    "sitting": (("h", 65104), "رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي", {
        "en": (65104, TEXT, ["My Lord, forgive me; my Lord, forgive me"]),
        "ur": (65104, TEXT, ["اے میرے رب! مجھے بخش دے۔ اے میرے رب مجھے بخش دے۔"]),
        "bn": (65104, TEXT, ["হে আমার রব, তুমি আমাকে ক্ষমা করো। হে আমার রব, তুমি আমাকে ক্ষমা করো"]),
        "de": (65104, TEXT, ["Mein Herr, vergib mir, mein Herr, vergib mir."]),
        "fr": (65104, TEXT, ["Seigneur ! Pardonne-moi ! Seigneur ! Pardonne-moi."]),
        "ha": (65104, TEXT, ["Ya Ubangijina Ka gafarta mini, ya Ubangijina Ka gafarta min"]),
        "hi": (65104, TEXT, ["ऐ मेरे रब! मुझे क्षमा कर दे। ऐ मेरे रब! मुझे क्षमा कर दे।"]),
        "id": (65104, TEXT, ["Tuhanku, ampunilah aku. Tuhanku, ampunilah aku"]),
        "ps": (65104, EXPLANATION, ["ربه ما ته بښنه وکړه، ربه ما ته بښنه وکړه"]),
        "ta": (65104, TEXT, ["எனது இரட்சகனே! ... மன்னிப்பளிப்பாயாக, எனது இரட்சகனே! எனக்கு மன்னிப்பளிப்பாயாக"]),
    }),
    "tashahhud": (
        ("h", 3096),
        "التَّحِيَّاتُ لِلَّهِ، وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لاَ إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ",
        {
            "en": (3096, TEXT, ["Greetings, prayers, and good ... His slave and Messenger"]),
            # Three languages have the meaning only in the explanation, phrase
            # by phrase.
            "ur": (3096, EXPLANATION, ['"التَّحِيَّات لله" : ... رسول ہونے کا اقرار کرتا ہوں۔']),
            "fa": (3096, EXPLANATION, ["«التَّحِيَّات لله»: ... آخرین پیامبر است معترفم."]),
            "tr": (3096, EXPLANATION, ['"Et-tahıyyâtü lillâhi": ... <ikrar ve kabul ediyorum.']),
            "bn": (3096, TEXT, ["সকল বড়ত্ব ও প্রশংসা ... তাঁর বান্দা ও রাসূল।"]),
            "de": (3096, TEXT, ["Alle Ehrerweisungen ... Sein Diener und Gesandter ist."]),
            "fr": (3096, TEXT, ["Les salutations sont à Allah ... Son serviteur et Son Messager."]),
            "ha": (3096, TEXT, ["(Tsarkakan) Gaisuwa ... ManzonSa ne"]),
            "hi": (3096, TEXT, ["सारे सम्मान सूचक ... उसके रसूल हैं।"]),
            "id": (3096, TEXT, ["Segala ucapan selamat ... hamba dan utusan-Nya"]),
            "ps": (3096, TEXT, ["ټولې ستاینې ژبنې ... بنده او رسول دی"]),
            "ta": (3096, TEXT, ["அனைத்துக் காணிக்கைகளும் ... நான் உறுதி கூறுகிறேன்)"]),
        },
    ),
    "durood": (
        ("h", 5377),
        "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ",
        {
            "en": (5377, TEXT, ["O Allah, bestow Your grace ... <All-Glorious"]),
            "ur": (5377, TEXT, ["اے اللہ ! محمد (ﷺ) پر اپنی رحمت ... <پاک ہے۔"]),
            "bn": (5377, TEXT, ["হে আল্লাহ! তুমি মুহাম্মাদের উপর ... <মহিমান্বিত।"]),
            "de": (5377, TEXT, ["O Allah, sende Segen ... <der Ruhmreiche."]),
            "fa": (5377, TEXT, ["بارالها، بر محمد ... <با شکوهی"]),
            "fr": (5377, TEXT, ["Ô Allah ! Prie sur Muhammad ... <Majestueux."]),
            "ha": (5377, TEXT, ["Ya Allah ka yi salati ... <Mai girma"]),
            "hi": (5377, TEXT, ["ऐ अल्लाह! मुहम्मद और ... <महिमावान है।"]),
            "id": (5377, TEXT, ["Ya Allah! berikanlah selawat ... <Mahamulia"]),
            "ps": (5377, TEXT, ["یا الله! پر محمد ... <لوی یې"]),
            "tr": (5377, TEXT, ["Allah'ım! İbrahim’e ... <yüce olansın."]),
            "si": (5377, TEXT, ["අහෝ දෙවියනි! ඉබ්රාහීම් ... <කීර්තිමත්ය."]),
        },
    ),
    "salam": (("h", 10945), "السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ", {
        "en": (10945, TEXT, ["May Allah's peace and mercy be upon you"]),
        "ha": (10945, TEXT, ["Aminci ya tabbata agare ku da rahamar Allah"]),
    }),
    "qunoot": (
        ("m", 6893),
        "اللَّهُمَّ إِنَّا نَسْتَعِينُكَ وَنَسْتَغْفِرُكَ، وَنُؤْمِنُ بِكَ وَنُثْنِي عَلَيْكَ الْخَيْرَ، وَلَا نَكْفُرُكَ وَنَخْلَعُ وَنَتْرُكُ مَنْ يَفْجُرُكَ، اللَّهُمَّ إِيَّاكَ نَعْبُدُ، وَلَكَ نُصَلِّي، وَنَسْجُدُ، وَإِلَيْكَ نَسْعَى وَنَحْفِدُ، وَنَرْجُو رَحْمَتَكَ، وَنَخْشَى عَذَابَكَ، إِنَّ عَذَابَكَ الْجِدَّ بِالْكُفَّارِ مُلْحِقٌ",
        {"en": ("m", 6893, ["O Allah, we seek Your help ... overtake the disbelievers."])},
    ),
}


def clusters(text):
    """Letters with their marks. The order of the marks differs between editors."""
    out = []
    for c in text:
        if unicodedata.combining(c) and out:
            out[-1] += c
        else:
            out.append(c)
    return out


def as_published(text, wanted, where):
    """[wanted] with its marks in the order in which [text] has them."""
    def key(c):
        return "".join(sorted(unicodedata.normalize("NFD", c)))
    have, want = clusters(text), [key(c) for c in clusters(wanted)]
    keys = [key(c) for c in have]
    for i in range(len(keys)):
        if keys[i : i + len(want)] == want:
            return "".join(have[i : i + len(want)])
    raise SystemExit(f"{where}: {wanted!r} is not in the source")


def cut(text, passage, where):
    """The passage as [text] has it. `<` before the last words: their last use."""
    first, _, last = passage.partition(" ... ")
    first = as_published(text, first, where)
    if last:
        sign = "<" if last.startswith("<") else ""
        last = sign + as_published(text, last.removeprefix("<"), where)
    start = text.find(first)
    if not last:
        return first.strip()
    if last.startswith("<"):
        end = text.rfind(last[1:]) + len(last) - 1
    else:
        end = text.find(last, start)
        assert end >= 0, f"{where}: {last!r} comes before {first!r}"
        end += len(last)
    return text[start:end].strip()


def dart(s):
    escaped = s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$")
    return "'" + escaped.replace("\n", "\\n") + "'"


def main():
    hadith = {}
    for code in ["ar", *LANGUAGES]:
        with gzip.open(f"{ROOT}/assets/hadith/{code}.bin") as f:
            hadith[code] = {r[0]: r for r in json.load(f)["hadiths"]}
    with open(sys.argv[1], encoding="utf-8") as f:
        musannaf = {r["hadith_id"]: r for r in json.load(f)}

    out = [
        "// Written by tool/build_namaz_texts.py. Do not edit.",
        "",
        "/// Words of the prayer, cut unchanged out of a published text.",
        "class Recitation {",
        "  const Recitation(this.arabic, this.meanings);",
        "",
        "  final String arabic;",
        "",
        "  /// By language code. A language that the source has no translation in is",
        "  /// left out; English is always there.",
        "  final Map<String, String> meanings;",
        "}",
        "",
        "abstract final class Recitations {",
    ]
    for name, ((source, number), arabic, meanings) in RECITATIONS.items():
        text = hadith["ar"][number][TEXT] if source == "h" else musannaf[number]["arabic_text"]
        arabic = as_published(text, arabic, name)
        out += [f"  static const {name} = Recitation(", f"    {dart(arabic)},", "    {"]
        for code, (a, b, passages) in sorted(meanings.items()):
            text = musannaf[b]["english_text"] if a == "m" else hadith[code][a][b]
            found = [cut(text, p, f"{name} {code}") for p in passages]
            if name == "tashahhud" and b == EXPLANATION:
                # Each phrase of the source on a line of its own.
                found = re.split(r"(?<=[.。۔]) (?=[\"«])", found[0])
            out.append(f"      '{code}': {dart(chr(10).join(found))},")
        out += ["    },", "  );"]
    out.append("}")
    with open(f"{ROOT}/lib/data/namaz_recitations.dart", "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")


main()
