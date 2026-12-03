"""Generates Putt Dash's sound effects and music into assets/sounds/ (committed).

Every sound is synthesised with engine/core/tools/lillo_sfx.py: nothing is sampled from anywhere.
Usage (repo root): .venv/bin/python engine/minigolf/tools/generate_sounds.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "core" / "tools"))
from lillo_sfx import mix, note, noise, sequence, silence, song, tone, write  # noqa: E402

OUT = ROOT / "assets" / "sounds"


def chord(names, length, shape="triangle", volume=0.25, decay=2.5):
    return mix(*[tone(note(n), note(n), length, shape, volume, decay=decay) for n in names])


SOUNDS = {
    "click": lambda: tone(900, 500, 0.07, "sine", 0.6, decay=40),
    # The putter's knock; played higher for a stronger shot.
    "putt": lambda: mix(tone(520, 380, 0.08, "triangle", 0.5, decay=45),
                        noise(0.03, 0.35, decay=140, smooth=0.2, seed=11)),
    "rail": lambda: mix(tone(260, 180, 0.07, "sine", 0.55, decay=50),
                        noise(0.04, 0.25, decay=90, smooth=0.6, seed=12)),
    "bumper": lambda: sequence(tone(note("C5"), note("G5"), 0.09, "square", 0.25, decay=18),
                               tone(note("G5"), note("C6"), 0.06, "square", 0.18, decay=25)),
    "tick": lambda: mix(tone(1800, 1600, 0.03, "sine", 0.45, decay=120), noise(0.02, 0.1, decay=200, seed=4)),
    "count": lambda: tone(note("A5"), note("A5"), 0.12, "sine", 0.45, decay=16),
    "go": lambda: mix(tone(note("E6"), note("E6"), 0.3, "sine", 0.45, decay=8),
                      tone(note("B6"), note("B6"), 0.3, "sine", 0.2, decay=10)),
    # The cup: a rattle, then the drop.
    "cup": lambda: sequence(noise(0.05, 0.3, decay=60, smooth=0.4, seed=13),
                            tone(700, 640, 0.05, "sine", 0.35, decay=50),
                            tone(420, 300, 0.12, "sine", 0.5, decay=25)),
    "lip": lambda: tone(900, 1300, 0.08, "sine", 0.3, decay=30),
    "splash": lambda: mix(noise(0.45, 0.5, decay=7, smooth=0.75, seed=14), tone(300, 120, 0.25, "sine", 0.2, decay=10)),
    "land": lambda: mix(tone(150, 90, 0.08, "sine", 0.55, decay=40), noise(0.05, 0.2, decay=80, smooth=0.7, seed=15)),
    "medal": lambda: sequence(*[tone(note(n), note(n), 0.09, "square", 0.2, decay=12) for n in ("C5", "E5", "G5")],
                              chord(("C5", "E5", "G5", "C6"), 0.7, "triangle", 0.18, decay=3)),
    "fanfare": lambda: sequence(*[tone(note(n), note(n), 0.11, "square", 0.22, decay=10)
                                  for n in ("G4", "C5", "E5", "G5", "E5", "G5")],
                                chord(("C5", "E5", "G5", "C6"), 0.9, "square", 0.12, decay=2.5)),
}


MUSIC = {
    # The menus and Meadow: an easy-going tune in F, like a summer afternoon.
    "music_menu": lambda: song(
        100, 8,
        [("F2", "A3", "C4"), ("D2", "F3", "A3"), ("G2", "A#3", "D4"), ("C3", "E3", "G3")],
        [("C5", 2), ("A4", 1), ("C5", 1), ("F5", 2), ("E5", 2), ("D5", 2), ("C5", 2), ("A4", 4),
         ("A#4", 2), ("D5", 2), ("G5", 2), ("F5", 2), ("E5", 2), ("C5", 2), ("G4", 4),
         ("C5", 2), ("A4", 1), ("C5", 1), ("F5", 2), ("A5", 2), ("G5", 2), ("F5", 2), ("D5", 4),
         ("A#4", 2), ("D5", 2), ("E5", 2), ("G5", 2), ("F5", 4), ("F5", 4)],
        list("k...h...s...h.h."), lead="triangle"),
    # A round: brighter and quicker, the clock is running.
    "music_play": lambda: song(
        128, 8,
        [("C3", "E4", "G4"), ("A2", "C4", "E4"), ("F2", "A3", "C4"), ("G2", "B3", "D4")],
        [("E5", 1), ("G5", 1), ("C6", 2), ("B5", 1), ("G5", 1), ("E5", 2), ("F5", 1), ("A5", 1), ("C6", 2),
         ("B5", 2), ("G5", 2), ("E5", 1), ("G5", 1), ("C6", 2), ("D6", 2), ("C6", 2), ("A5", 2), ("G5", 4),
         ("F5", 2), ("A5", 2), ("G5", 2), ("E5", 2), ("D5", 2), ("F5", 2), ("E5", 2), ("C5", 2)],
        list("k.h.s.h.k.h.s.hh"), lead="square"),
}


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, make in {**SOUNDS, **MUSIC}.items():
        write(OUT / f"{name}.wav", make())
        print(name)
