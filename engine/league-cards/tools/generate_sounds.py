"""Generates El Gran Llorón's sounds into assets/sounds/ (committed), all soft: the kick, the
whistle at the start and the end of a shootout (whistle, whistle_end), the post's falling note
(clausulazo), a coin as each pack card deals (buy), the sparkle of a level up or a training
(fusion) and the button click.

Every sound is synthesised with engine/core/tools/lillo_sfx.py: nothing is sampled from anywhere.
Usage (repo root): .venv/bin/python engine/league-cards/tools/generate_sounds.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "core" / "tools"))
from lillo_sfx import note, sequence, silence, tone, write  # noqa: E402

OUT = ROOT / "assets" / "sounds"


# Soft by design (the league found the first mix harsh): sine and triangle only, gentle attacks,
# low volumes, no noise beds.
SOUNDS = {
    "click": lambda: tone(700, 560, 0.05, "sine", 0.25, attack=0.004, decay=45),
    "kick": lambda: tone(140, 70, 0.11, "sine", 0.45, attack=0.003, decay=30),
    "whistle": lambda: tone(note("A5"), note("A5"), 0.22, "sine", 0.22, attack=0.02, decay=7, vibrato=0.01),
    "whistle_end": lambda: sequence(tone(note("A5"), note("A5"), 0.12, "sine", 0.2, attack=0.015, decay=12),
                                    silence(0.06),
                                    tone(note("A5"), note("A5"), 0.12, "sine", 0.2, attack=0.015, decay=12),
                                    silence(0.06),
                                    tone(note("E5"), note("E5"), 0.4, "sine", 0.2, attack=0.02, decay=5)),
    "clausulazo": lambda: sequence(tone(note("E4"), note("E4"), 0.14, "triangle", 0.25, attack=0.01, decay=10),
                                   tone(note("C4"), note("C4"), 0.4, "triangle", 0.25, attack=0.01, decay=5)),
    "buy": lambda: sequence(tone(note("E6"), note("E6"), 0.05, "sine", 0.18, decay=30),
                            tone(note("B6"), note("B6"), 0.14, "sine", 0.18, decay=14)),
    "fusion": lambda: sequence(*[tone(note(n), note(n), 0.07, "sine", 0.18, decay=16)
                                 for n in ("C6", "E6", "G6", "C7")]),
}

def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, make in SOUNDS.items():
        write(OUT / f"{name}.wav", make())
        print("wrote", name)


if __name__ == "__main__":
    main()
