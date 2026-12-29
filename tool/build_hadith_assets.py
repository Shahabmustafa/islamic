"""Builds assets/hadith/<language>.bin from the HadeethEnc.com data.

HadeethEnc.com allows republishing, also in apps and offline, when the text is
unchanged, the site is credited and the latest version is used. Run this again
before a release: it prints the version of each language.

    python3 -I tool/build_hadith_assets.py <new folder for the downloads>

Needs curl. The Arabic details, one small file for each hadith, take a minute
or two. Files that are in the folder already are not downloaded again.

Each output file is gzipped JSON. It is called .bin because Android build tools
unpack and rename assets that end in .gz.
"""

import csv
import gzip
import html
import json
import os
import re
import subprocess
import sys

SITE = "https://hadeethenc.com"
LANGUAGES = "ar bn de en fa fr ha hi id ms ps si ta tr ur".split()
OUT = "assets/hadith"

# The order is that of HadithBook in lib/data/hadith_books.dart.
BOOKS = [
    ("bukhari", "البخاري"),
    ("muslim", "مسلم"),
    ("abudawud", "أبو داود|أبي داود"),
    ("tirmidhi", "الترمذي|التَرمذي|التُرمذي"),
    ("nasai", "النسائي"),
    ("ibnmajah", "ابن ماجه"),
    ("malik", "مالك"),
    ("ahmad", "أحمد"),
    ("darimi", "الدارمي"),
]
OTHER = len(BOOKS)

# Text after these words is about the wording or about another narration.
NOTES = re.compile(r"ملحوظة|ملاحظة|للفائدة|تنبيه|[،,.]? ?و?أصله|[،,.]? ?أصل الحديث|وليس عندهم")
# Other works by the same authors, chains without a full isnad, and names of
# narrators that contain the name of an author.
NOT_THE_BOOK = re.compile(
    r"(ال)?نسائي (في )?(السنن )?الكبرى"
    r"|أما النسائي فرواه في الكبرى"
    r"|بعضه في الصحيحين"
    r"|البخاري في (الأدب المفرد|خلق أفعال العباد|التاريخ الكبير)"
    r"|(و?ذكره )?البخاري (في صحيحه )?(مع?لَّ?قً?ا|تعليقً?ا)"
    r"|مسلم في مقدمته"
    r"|أبو داود الطيالسي"
    r"|عبد الله بن (الإمام )?أحمد"
    r"|أحمد شاكر"
    r"|أنس بن مالك"
    r"|دون مسلم"
)


def books(attribution):
    """Books that the Arabic attribution line names as holding the hadith."""
    text = NOTES.split(attribution)[0] or attribution
    text = re.sub(r"[\"“«(][^\"”»)]*[\"”»)]", " ", text)
    text = NOT_THE_BOOK.sub(" ", text)
    found = {
        i
        for i, (_, name) in enumerate(BOOKS)
        if re.search(rf"(?<!\w)(و|ل|ال)?({name})(?!\w)", text)
    }
    if re.search(r"متفق علي|الصحيحين", text):
        found |= {0, 1}
    return sorted(found) or [OTHER]


# How the reference list on HadeethEnc.com writes each book, and the last number
# in the usual editions. A higher number would be a typing error.
IN_REFERENCES = [
    ("صحيح البخاري", 7563),
    ("صحيح مسلم", 3033),
    ("سنن أبي داود", 5274),
    ("(?:سنن|جامع) الترمذي", 3956),
    ("سنن النسائي", 5761),
    ("سنن ابن ماجه", 4341),
    ("موطأ (?:الإمام )?مالك", 3676),
    ("مسند (?:الإمام )?أحمد", 28199),
    ("سنن الدارمي", 3546),
]
# Numbers left out, by book and hadith. In a comparison with the texts of the
# whole books (mhashim6/Open-Hadith-Data), another place in the book than the
# number says had these words: a typing error, or a hadith that comes repeatedly.
DOUBTFUL = {
    0: {
        2753, 2944, 3031, 3061, 3293, 3390, 3469, 3512, 4236, 5394, 5478, 6180, 65124,
        65326, 65575, 65705, 66360, 66537,
    },
    1: {
        2964, 3061, 3534, 4311, 4568, 5394, 6086, 65022, 65134, 65544, 65551, 65659,
        65699, 65719, 65732, 65810, 65837, 65902, 65942, 65990, 66085, 66123, 66125,
        66126, 66133, 66137, 66265, 66276, 66344, 66517, 66527,
    },
    2: {
        65750, 66058,
    },
    3: {
        3317, 66061, 66157,
    },
    4: {
        3588, 65601, 65736,
    },
    5: {
        8905,
    },
    7: {
        3359, 3470, 3602, 4964, 5403, 5799, 5886, 5989, 6257, 8355, 10930, 64597, 65014,
        65253, 65315, 65331, 65361, 65892, 66009, 66036, 66061, 66072, 66397,
    },
    8: {
        65177, 65662,
    },
}
EASTERN_DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")


def numbers(hadith, reference, in_books):
    """Numbers of the hadith in its books, such as {0: "1521"}.

    Only from entries in the full form "book (volume/ page) (number)". All
    others are left out, as it is not certain what their figures mean.
    """
    reference = reference.translate(EASTERN_DIGITS)
    out = {}
    for i in in_books:
        if i == OTHER or hadith in DOUBTFUL.get(i, ()):
            continue
        name, last = IN_REFERENCES[i]
        entry = (
            rf"(?:^|[\n،,.؛])\s*(?:[-–•]\s*)?{name}\s*"
            r"\(\s*\d+\s*/\s*\d+(?:\s*[-–،,]\s*\d+)*\s*\)\s*[،,]?\s*"
            r"\(\s*(\d+(?:\s*[-–،,]\s*\d+)*)\s*\)"
        )
        found = []
        for text in re.findall(entry, reference):
            if any(not 0 < int(n) <= last for n in re.findall(r"\d+", text)):
                continue
            text = re.sub(r"\s*[-–]\s*", "-", text)
            text = re.sub(r"\s*[،,]\s*", ", ", text)
            if text not in found:
                found.append(text)
        if found:
            out[i] = ", ".join(found)
    return out


def load(folder, language):
    """The version and the rows of the official CSV file."""
    path = os.path.join(folder, f"{language}.csv")
    if not os.path.exists(path):
        url = f"{SITE}/en/browse/download/{language}/csv"
        subprocess.run(["curl", "-sSfL", "--retry", "4", "-o", path, url], check=True)
    csv.field_size_limit(10**9)
    with open(path, encoding="utf-8-sig", newline="") as f:
        lines = list(csv.reader(f))
    head = next(i for i, line in enumerate(lines) if line and line[0] == "id")
    about = "\n".join(cell for line in lines[:head] for cell in line)
    version = re.search(r"Last update: .*\(v([\d.]+)\)", about)[1]
    rows = {}
    for line in lines[head + 1 :]:
        if not line:
            continue
        row = dict(zip(lines[head], line, strict=True))
        assert int(row["id"]) not in rows, (language, row["id"])
        rows[int(row["id"])] = row
    return version, rows


def load_references(folder, ids):
    """The Arabic reference list of each hadith, which the CSV does not have."""
    folder = os.path.join(folder, "one")
    os.makedirs(folder, exist_ok=True)
    path = {i: os.path.join(folder, f"{i}.json") for i in ids}
    missing = [i for i in ids if not os.path.exists(path[i])]
    if missing:
        config = "".join(
            f'url = "{SITE}/api/v1/hadeeths/one/?language=ar&id={i}"\noutput = "{path[i]}"\n'
            for i in missing
        )
        subprocess.run(
            ["curl", "-sSf", "--retry", "4", "--parallel", "--parallel-max", "8", "-K", "-"],
            input=config.encode(),
            check=True,
        )
    out = {}
    for i in ids:
        with open(path[i], encoding="utf-8") as f:
            details = json.load(f)
        assert int(details["id"]) == i, i
        out[i] = details.get("reference") or ""
    return out


def clean(text):
    """Only undoes HTML escapes such as &gt; and drops blank ends."""
    return html.unescape(text).strip()


def line(text):
    """The CSV files of the translations put these short lines in [ ]."""
    text = clean(text)
    return text[1:-1].strip() if text.startswith("[") and text.endswith("]") else text


def main(folder):
    os.makedirs(folder, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    arabic_version, arabic = load(folder, "ar")
    references = load_references(folder, sorted(arabic))
    in_books = {i: books(line(r["takhrij"])) for i, r in arabic.items()}
    in_numbers = {i: numbers(i, references[i], in_books[i]) for i in arabic}
    for n, (name, _) in enumerate(BOOKS):
        total = sum(n in b for b in in_books.values())
        print(name, total, "hadiths,", sum(n in x for x in in_numbers.values()), "with a number")
    for language in LANGUAGES:
        version, rows = (arabic_version, arabic) if language == "ar" else load(folder, language)
        out = []
        for i in sorted(rows):
            r = rows[i]
            texts = [clean(r[k]) for k in ("title", "hadith_text", "explanation", "benefits")]
            row = [i, *texts, line(r["grade"]), line(r["takhrij"])]
            assert row[1] and row[2] and row[5] and row[6], (language, i)
            assert i in arabic, (language, i)
            if language == "ar":
                row += [in_books[i], [in_numbers[i].get(b, "") for b in in_books[i]]]
            out.append(row)
        file = {"version": version, "hadiths": out}
        data = json.dumps(file, ensure_ascii=False, separators=(",", ":")).encode()
        with open(f"{OUT}/{language}.bin", "wb") as f:
            f.write(gzip.compress(data, 9, mtime=0))
        size = os.path.getsize(f"{OUT}/{language}.bin") // 1024
        print(language, version, len(out), "hadiths,", size, "KB")


if __name__ == "__main__":
    main(sys.argv[1])
