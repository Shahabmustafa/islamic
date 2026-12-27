"""Builds assets/data/mushaf_lines.json and assets/data/quran_search.json.

Source: npm package @quran.ws/text 0.1.0, data/hafs.json (CC BY 4.0,
https://github.com/quran-ws/quran-text), made from the King Fahd Complex files.
Only word positions and plain search spellings are taken from it. The Quran text
that the app shows always comes from assets/data/quran.json, which this script
reads and never writes.

Usage: python3 tool/build_quran_assets.py <path to hafs.json>
"""

import json
import re
import sys

WAQF = "\u06d6-\u06dc"
MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u08d3-\u08ff\u0640]")
BISMILLAH_WORDS = 4

# Lines whose first word is one word too late in the source. Checked against the
# King Fahd Complex page fonts (QCF4, 1441H): only this break gives both lines
# the printed width. Source word position -> corrected position.
CORRECTED_LINES = {44318: 44317, 74517: 74516}


def skeleton(word):
    return MARKS.sub("", word).replace("\u0671", "\u0627")


def words_of(ayah):
    """The same words as MushafLayout.wordsOf() in Dart."""
    text = re.sub(f" (?=[{WAQF}])", "", ayah)
    text = text.replace("\u06de ", "\u06de\u00a0").replace(" \u06e9", "\u00a0\u06e9")
    return text.split(" ")


def main(source_path):
    quran = json.load(open("assets/data/quran.json", encoding="utf-8"))
    src = json.load(open(source_path, encoding="utf-8"))
    src_words, spelling = src["words"], src["rasm_imlai"]
    starts = src["ayah_starts"] + [len(src_words)]
    bismillah = [skeleton(w) for w in words_of(quran[0]["ay"][0]["a"])]

    to_app = {}  # source word -> app word
    search = []
    total = ayah_index = 0
    for surah in quran:
        for number, ayah in enumerate(surah["ay"], 1):
            app = words_of(ayah["a"])
            if surah["n"] != 1 and number == 1:
                if [skeleton(w) for w in app[:BISMILLAH_WORDS]] == bismillah:
                    app = app[BISMILLAH_WORDS:]  # QuranRepo drops it too
            a, b = starts[ayah_index], starts[ayah_index + 1]
            plain = [[] for _ in app]
            i = j = 0
            while i < len(app):
                # Letters used so far decide which words belong together, because
                # the two texts split "ba'dama" and "lawma" differently.
                to_app[a + j] = total + i
                left, right = skeleton(app[i]), skeleton(src_words[a + j])
                first = i
                plain[first].append(spelling[a + j] or skeleton(src_words[a + j]))
                while len(left) != len(right) and abs(len(left) - len(right)) >= 2:
                    if len(left) < len(right) and len(app) != b - a:
                        i += 1
                        left += skeleton(app[i])
                    elif len(left) > len(right) and len(app) != b - a:
                        j += 1
                        to_app[a + j] = total + first
                        right += skeleton(src_words[a + j])
                        plain[first].append(
                            spelling[a + j] or skeleton(src_words[a + j])
                        )
                    else:
                        break
                i, j = i + 1, j + 1
            assert a + j == b, (surah["n"], number, app, src_words[a:b])
            # "_" keeps one app word together when its plain spelling has a space.
            search.append(
                " ".join(" ".join(p).replace(" ", "_") or "_" for p in plain)
            )
            total += len(app)
            ayah_index += 1

    lines = [CORRECTED_LINES.get(p, p) for p in src["line_starts"]]
    bounds = src["page_starts"] + [len(src_words)]
    pages = [
        [to_app[p] for p in lines if bounds[n] <= p < bounds[n + 1]]
        for n in range(604)
    ]
    assert sum(map(len, pages)) == 8820
    write("assets/data/mushaf_lines.json", {"words": total, "pages": pages})
    write("assets/data/quran_search.json", search)
    print(total, "words,", len(search), "ayahs")


def write(path, value):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(value, f, ensure_ascii=False, separators=(",", ":"))


main(sys.argv[1])
