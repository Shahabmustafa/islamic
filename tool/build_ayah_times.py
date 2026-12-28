#!/usr/bin/env python3
"""Builds assets/ayah_times/<reciter id>.bin: the length of every ayah.

The player needs them for one seek bar over a whole surah, because it learns
the length of a file only when it opens it.

Each file holds 6236 little-endian uint16 values, in units of 20 ms, in the
order of the mushaf. A length is the size of the file on everyayah.com, without
its ID3 tag, divided by the bitrate in its first MP3 frame. Three files of each
surah are looked at, and every file where a reciter's files differ (EVERY_FILE)
or the three do not agree.

Usage: python3 tool/build_ayah_times.py [cache folder] [reciter id ...]
Needs curl. What is in the cache folder is not downloaded again.
"""

import json
import re
import statistics
import subprocess
import sys
from array import array
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "ayah_times"
SITE = "https://everyayah.com/data"
UNIT_MS = 20
HEAD_BYTES = 4096
EVERY_FILE = {"alafasy", "sudais", "maher", "hudhaify"}

# Seconds, counted frame by frame: this file changes its bitrate on the way.
MEASURED = {("maher", "001001"): 3.58}

KBPS = {
    1: [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
    2: [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
}
LISTED = re.compile(
    r'<span class="name">(\d{6})\.mp3</span>.*?data-order="(\d+)"', re.S
)


def reciters():
    text = (ROOT / "lib/data/reciters.dart").read_text(encoding="utf-8")
    return re.findall(
        r"Reciter\(\s*'(\w+)',\s*'[^']*',\s*'[^']*',\s*'([\w-]+)'", text
    )


def fetch(jobs, *options):
    """Downloads (url, path) pairs over a few connections."""
    jobs = [(u, p) for u, p in jobs if not p.exists() or not p.stat().st_size]
    if not jobs:
        return
    config = "".join(f'url = "{u}"\noutput = "{p}"\n' for u, p in jobs)
    subprocess.run(
        ["curl", "-sfZ", "--parallel-max", "8", "--retry", "3", *options, "-K", "-"],
        input=config.encode(),
        check=False,
    )


def frame(data, at):
    """(kbps, size in bytes) of the layer III frame at [at], or None."""
    if at + 4 > len(data) or data[at] != 0xFF or data[at + 1] & 0xE0 != 0xE0:
        return None
    version, layer = data[at + 1] >> 3 & 3, data[at + 1] >> 1 & 3
    rate, sample = data[at + 2] >> 4, data[at + 2] >> 2 & 3
    if version == 1 or layer != 1 or rate in (0, 15) or sample == 3:
        return None
    hz = [44100, 48000, 32000][sample] // {3: 1, 2: 2, 0: 4}[version]
    kbps = KBPS[1 if version == 3 else 2][rate]
    samples = 144 if version == 3 else 72
    return kbps, samples * kbps * 1000 // hz + (data[at + 2] >> 1 & 1)


def read_head(path):
    """(ID3 bytes, kbps) of a file. kbps is None where no frame is found."""
    data = path.read_bytes() if path.exists() else b""
    tag = 0
    if data[:3] == b"ID3":
        tag = 10 + sum((data[6 + i] & 127) << (21 - 7 * i) for i in range(4))
    for at in range(tag, len(data)):
        first = frame(data, at)
        # The next frame must follow, or the bytes only looked like one.
        if first and frame(data, at + first[1]):
            return tag, first[0]
    return tag, None


def build(rid, folder, cache):
    listing = cache / f"{folder}.html"
    fetch([(f"{SITE}/{folder}/", listing)])
    sizes = {k: int(v) for k, v in LISTED.findall(listing.read_text())}
    # Some folders hold more, such as a Bismillah as ayah 000.
    keys = [
        f"{s['n']:03}{a + 1:03}"
        for s in json.loads((ROOT / "assets/data/quran.json").read_text("utf-8"))
        for a in range(len(s["ay"]))
    ]
    assert len(keys) == 6236 and sizes.keys() >= set(keys), rid

    heads = {}

    def look_at(wanted):
        files = {k: cache / f"{folder}-{k}" for k in wanted}
        fetch(
            [(f"{SITE}/{folder}/{k}.mp3", p) for k, p in files.items()],
            "-r",
            f"0-{HEAD_BYTES - 1}",
        )
        heads.update({k: read_head(p) for k, p in files.items()})

    surahs = {}
    for k in keys:
        surahs.setdefault(k[:3], []).append(k)
    if rid in EVERY_FILE:
        look_at(keys)
    else:
        look_at({k for s in surahs.values() for k in (s[0], s[len(s) // 2], s[-1])})
        look_at(
            {
                k
                for s in surahs.values()
                if len({heads[k][1] for k in s if k in heads}) > 1
                for k in s
            }
        )

    lengths = array("H")
    unknown = 0
    for s in surahs.values():
        seen = [heads[k] for k in s if k in heads]
        rates = [kbps for _, kbps in seen if kbps]
        usual = (
            int(statistics.median(tag for tag, _ in seen)),
            statistics.mode(rates) if rates else int(re.search(r"(\d+)kbps", folder)[1]),
        )
        for k in s:
            tag, kbps = heads.get(k, usual)
            if not kbps:
                # Mostly a tag longer than what was read.
                unknown += 1
                kbps = usual[1]
            ms = MEASURED.get((rid, k), 0) * 1000 or (sizes[k] - tag) * 8 / kbps
            lengths.append(round(ms / UNIT_MS))
    if sys.byteorder == "big":
        lengths.byteswap()
    OUT.mkdir(exist_ok=True)
    (OUT / f"{rid}.bin").write_bytes(lengths.tobytes())
    hours = sum(lengths) * UNIT_MS / 3.6e6
    print(f"{rid}: {hours:.1f} h, looked at {len(heads)}, unclear {unknown}", flush=True)


def main():
    cache = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/ayah_times")
    cache.mkdir(parents=True, exist_ok=True)
    only = set(sys.argv[2:])
    for rid, folder in reciters():
        if not only or rid in only:
            build(rid, folder, cache)


if __name__ == "__main__":
    main()
