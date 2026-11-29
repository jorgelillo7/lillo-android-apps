"""Generates El Gran Llorón's sounds into assets/sounds/ (committed): the kick, the referee's
whistle, the crowd's loop, its roar and its groan, a clausulazo's sting, a signing's coin, a
fusion's sparkle, a fall and the button click.

Every sound is synthesised with engine/core/tools/lillo_sfx.py: nothing is sampled from anywhere.
Usage (repo root): .venv/bin/python engine/league-cards/tools/generate_sounds.py
"""
import math
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "core" / "tools"))
from lillo_sfx import RATE, mix, note, noise, sequence, silence, tone, write  # noqa: E402

OUT = ROOT / "assets" / "sounds"


def whistle(length: float, volume=0.45) -> list:
    """A pea whistle: a high tone warbling fast as the pea rattles."""
    return mix(tone(2900, 2850, length, "sine", volume, attack=0.01, decay=1.5, vibrato=0.035),
               tone(5800, 5700, length, "sine", volume * 0.15, attack=0.01, decay=1.5, vibrato=0.035))


def crowd(length: float, volume=0.35, seed=11, swell=0.0) -> list:
    """Many voices far away: low-passed noise that breathes, rising by `swell` towards the end."""
    rng = random.Random(seed)
    out, last, slow = [], 0.0, 0.0
    count = int(length * RATE)
    for i in range(count):
        t = i / RATE
        last = last * 0.93 + rng.uniform(-1, 1) * 0.07
        slow = slow * 0.9995 + rng.uniform(-1, 1) * 0.0005
        breath = 0.75 + 0.25 * math.sin(2 * math.pi * 0.35 * t) + 40 * slow
        rise = 1.0 + swell * (i / count)
        out.append(volume * breath * rise * last * 3)
    return out


def seamless(samples: list, seconds: float) -> list:
    """A loop with no seam: its last `seconds` cross-fade into its first, which are then dropped."""
    edge = int(seconds * RATE)
    out = list(samples[edge:])
    for i in range(edge):
        k = i / edge
        out[len(out) - edge + i] = out[len(out) - edge + i] * (1 - k) + samples[i] * k
    return out


SOUNDS = {
    "click": lambda: tone(900, 500, 0.07, "sine", 0.6, decay=40),
    "kick": lambda: mix(tone(160, 60, 0.12, "sine", 0.9, decay=28),
                        noise(0.05, 0.35, decay=80, smooth=0.5, seed=2)),
    "fall": lambda: mix(tone(110, 50, 0.22, "sine", 0.7, decay=14),
                        noise(0.15, 0.3, decay=25, smooth=0.8, seed=3)),
    "whistle": lambda: whistle(0.45),
    "whistle_end": lambda: sequence(whistle(0.18), silence(0.08), whistle(0.18), silence(0.08), whistle(0.6)),
    "cheer": lambda: mix(crowd(1.6, 0.5, seed=21, swell=1.5),
                         tone(note("C5"), note("G5"), 0.5, "triangle", 0.08, decay=3)),
    "groan": lambda: mix(crowd(1.3, 0.35, seed=23),
                         tone(note("E4"), note("A3"), 1.1, "triangle", 0.18, decay=2, vibrato=0.01)),
    "clausulazo": lambda: sequence(
        mix(tone(note("D3"), note("D3"), 0.25, "square", 0.25, decay=6), noise(0.2, 0.25, decay=12, smooth=0.6, seed=5)),
        mix(*[tone(note(n), note(n), 0.6, "square", 0.12, decay=4) for n in ("D3", "F3", "G#3")])),
    "buy": lambda: sequence(tone(note("E6"), note("E6"), 0.06, "square", 0.2, decay=25),
                            tone(note("B6"), note("B6"), 0.18, "square", 0.2, decay=12)),
    "fusion": lambda: sequence(*[tone(note(n), note(n), 0.07, "sine", 0.3, decay=14)
                                 for n in ("C6", "E6", "G6", "C7")]),
}

MUSIC = {
    "crowd": lambda: seamless(crowd(8.6, 0.4, seed=11), 0.6),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, make in {**SOUNDS, **MUSIC}.items():
        write(OUT / f"{name}.wav", make())
        print("wrote", name)


if __name__ == "__main__":
    main()
