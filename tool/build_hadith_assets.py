"""Builds assets/hadith/<language>.bin from the HadeethEnc.com data.

HadeethEnc.com allows republishing, also in apps and offline, when the text is
unchanged, the site is credited and the latest version is used. The files come
from https://huggingface.co/datasets/quranlab/hadith (configs hadeethenc-*),
which keeps an unchanged copy.

    pip install pandas pyarrow
    python3 tool/build_hadith_assets.py <folder for the downloads>

Each file is gzipped JSON. It is called .bin because Android build tools unpack
and rename assets that end in .gz.
"""

import gzip
import html
import json
import os
import re
import sys
import urllib.request

import pandas as pd

SOURCE = (
    "https://huggingface.co/datasets/quranlab/hadith/resolve/main/"
    "hadeethenc-{0}/train-00000-of-00001.parquet"
)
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


def load(folder, language):
    path = os.path.join(folder, f"hadeethenc-{language}.pq")
    if not os.path.exists(path):
        urllib.request.urlretrieve(SOURCE.format(language), path)
    table = pd.read_parquet(path).fillna("")
    assert not table.hadeethenc_id.duplicated().any(), language
    return {int(r.hadeethenc_id): r for r in table.itertuples()}


def clean(text):
    """Only undoes HTML escapes such as &gt; and drops blank ends."""
    return html.unescape(text).strip()


def main(folder):
    os.makedirs(folder, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    arabic = load(folder, "ar")
    in_books = {i: books(r.attribution_text) for i, r in arabic.items()}
    for language in LANGUAGES:
        rows = arabic if language == "ar" else load(folder, language)
        out = []
        for i in sorted(rows):
            r = rows[i]
            row = [i, *map(clean, (r.title, r.text, r.explanation, r.grade, r.attribution_text))]
            assert row[1] and row[2] and row[4] and row[5], (language, i)
            assert i in arabic, (language, i)
            if language == "ar":
                row.append(in_books[i])
            out.append(row)
        data = json.dumps(out, ensure_ascii=False, separators=(",", ":")).encode()
        with open(f"{OUT}/{language}.bin", "wb") as f:
            f.write(gzip.compress(data, 9, mtime=0))
        print(language, len(out), "hadiths,", os.path.getsize(f"{OUT}/{language}.bin") // 1024, "KB")


if __name__ == "__main__":
    main(sys.argv[1])
