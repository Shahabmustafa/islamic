"""Makes assets/sounds/bead.wav: one tasbih bead landing against the next.

The sound is computed here, so the app owns it. No recording was used.
Run from the project folder: python3 tool/make_bead_sound.py
"""

import math
import random
import struct
import wave

RATE = 44100
LENGTH = 0.09

# Pitch in Hz, loudness and fade-out time in seconds of each ringing part.
# Small hard balls ring high and stop almost at once.
PARTS = [
    (1850, 0.55, 0.0070),
    (2960, 1.00, 0.0085),
    (4410, 0.60, 0.0055),
    (6230, 0.35, 0.0035),
    (8900, 0.18, 0.0020),
]
# Start, loudness and pitch of each touch. The second is the bead settling.
TOUCHES = [(0.0, 1.0, 1.0), (0.021, 0.22, 1.07)]


def main():
    noise = random.Random(33)
    samples = [0.0] * int(RATE * LENGTH)
    for start, loudness, pitch in TOUCHES:
        first = int(start * RATE)
        for i in range(first, len(samples)):
            t = (i - first) / RATE
            attack = min(1.0, t / 0.0004)
            ring = sum(
                a * math.exp(-t / fade) * math.sin(2 * math.pi * hz * pitch * t)
                for hz, a, fade in PARTS
            )
            contact = 0.5 * noise.uniform(-1, 1) * math.exp(-t / 0.0009)
            samples[i] += loudness * attack * (ring + contact)

    # Ends in silence, without a click of its own.
    tail = int(RATE * 0.01)
    for i in range(tail):
        samples[-1 - i] *= i / tail
    peak = max(abs(s) for s in samples)
    with wave.open("assets/sounds/bead.wav", "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(
            b"".join(struct.pack("<h", round(s / peak * 0.7 * 32767)) for s in samples)
        )


if __name__ == "__main__":
    main()
