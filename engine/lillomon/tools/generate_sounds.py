"""Generates Lillomon's sound effects and music into assets/sounds/ (committed).

Every sound is synthesised with engine/core/tools/lillo_sfx.py and every tune is our own: nothing
is sampled or transcribed from anywhere.
Usage (repo root): .venv/bin/python engine/lillomon/tools/generate_sounds.py [name ...]
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "core" / "tools"))
import struct  # noqa: E402
import wave  # noqa: E402

from lillo_sfx import RATE, chord, mix, note, noise, sequence, silence, song, tone, write  # noqa: E402

OUT = ROOT / "assets" / "sounds"


def run(names, length=0.08, shape="square", volume=0.2, decay=12):
    return sequence(*[tone(note(n), note(n), length, shape, volume, decay=decay) for n in names])


SOUNDS = {
    "click": lambda: tone(880, 660, 0.06, "square", 0.25, decay=40),
    # One letter of speech.
    "blip": lambda: tone(620, 600, 0.03, "square", 0.16, decay=60),
    "bump": lambda: tone(140, 90, 0.09, "triangle", 0.5, decay=35),
    "rustle": lambda: noise(0.12, 0.22, decay=28, smooth=0.35, seed=21),
    "door": lambda: mix(noise(0.25, 0.25, decay=10, smooth=0.8, seed=22), tone(300, 520, 0.2, "sine", 0.15, decay=8)),
    # Something jumps out of the grass.
    "encounter": lambda: sequence(*[tone(note(a), note(b), 0.07, "square", 0.22, decay=6)
                                    for a, b in (("C5", "G5"), ("D5", "A5"), ("E5", "B5"), ("G5", "D6"), ("C6", "G6"))]),
    "hit": lambda: mix(noise(0.09, 0.5, decay=40, smooth=0.3, seed=23), tone(220, 110, 0.1, "square", 0.3, decay=30)),
    "strong": lambda: mix(noise(0.16, 0.6, decay=22, smooth=0.2, seed=24), tone(330, 80, 0.2, "square", 0.35, decay=16)),
    "weak": lambda: mix(noise(0.05, 0.25, decay=70, smooth=0.6, seed=25), tone(180, 150, 0.06, "triangle", 0.3, decay=50)),
    "faint": lambda: tone(520, 70, 0.55, "square", 0.25, decay=4),
    "neutral": lambda: tone(260, 180, 0.12, "triangle", 0.5, decay=25),
    "fuego": lambda: mix(noise(0.4, 0.45, decay=8, smooth=0.25, seed=26), tone(180, 420, 0.3, "saw", 0.12, decay=6)),
    "agua": lambda: mix(noise(0.4, 0.4, decay=8, smooth=0.8, seed=27), tone(700, 250, 0.3, "sine", 0.2, decay=8)),
    "planta": lambda: sequence(noise(0.06, 0.4, decay=50, smooth=0.5, seed=28), noise(0.06, 0.4, decay=50, smooth=0.5, seed=29),
                              tone(200, 120, 0.12, "triangle", 0.4, decay=20)),
    "viento": lambda: mix(noise(0.45, 0.35, decay=6, smooth=0.92, seed=30), tone(500, 1100, 0.35, "sine", 0.1, decay=5)),
    "roca": lambda: mix(noise(0.12, 0.6, decay=30, smooth=0.5, seed=31), tone(120, 60, 0.2, "triangle", 0.5, decay=14)),
    "rayo": lambda: sequence(*[mix(noise(0.03, 0.4, decay=90, seed=32 + i), tone(1400 - i * 200, 900, 0.04, "square", 0.2, decay=40)) for i in range(4)]),
    "metal": lambda: mix(tone(880, 860, 0.3, "square", 0.18, decay=9), tone(1320, 1300, 0.25, "sine", 0.2, decay=10), noise(0.04, 0.4, decay=80, seed=36)),
    "tierra": lambda: mix(noise(0.25, 0.5, decay=14, smooth=0.9, seed=37), tone(160, 80, 0.2, "sine", 0.4, decay=12)),
    "luz": lambda: run(("E6", "G6", "B6", "E7"), 0.05, "sine", 0.3, 14),
    "oscuridad": lambda: mix(tone(200, 90, 0.4, "saw", 0.2, decay=6), tone(206, 94, 0.4, "saw", 0.2, decay=6)),
    # A basket: the throw, a wobble, the lid.
    "impact_neutral": lambda: mix(noise(0.08, 0.55, decay=45, smooth=0.2, seed=41), tone(200, 90, 0.12, "square", 0.35, decay=26)),
    "impact_fuego": lambda: mix(noise(0.35, 0.55, decay=9, smooth=0.15, seed=42), tone(140, 60, 0.3, "saw", 0.25, decay=8)),
    "impact_agua": lambda: sequence(mix(noise(0.1, 0.5, decay=30, smooth=0.7, seed=43), tone(500, 180, 0.1, "sine", 0.3, decay=20)),
        noise(0.22, 0.3, decay=12, smooth=0.9, seed=44)),
    "impact_planta": lambda: sequence(*[mix(noise(0.04, 0.45, decay=60, smooth=0.4, seed=45 + i), tone(700 - i * 90, 500, 0.04, "triangle", 0.2, decay=40))
        for i in range(4)]),
    "impact_viento": lambda: mix(noise(0.3, 0.5, decay=10, smooth=0.85, seed=50), tone(1200, 400, 0.25, "sine", 0.12, decay=9)),
    "impact_roca": lambda: sequence(mix(noise(0.1, 0.7, decay=32, smooth=0.4, seed=51), tone(110, 50, 0.16, "triangle", 0.6, decay=16)),
        noise(0.18, 0.3, decay=16, smooth=0.6, seed=52)),
    "impact_rayo": lambda: sequence(mix(noise(0.05, 0.75, decay=50, seed=53), tone(2200, 300, 0.07, "square", 0.3, decay=30)),
        mix(noise(0.3, 0.45, decay=9, smooth=0.5, seed=54), tone(90, 50, 0.3, "saw", 0.3, decay=8))),
    "impact_metal": lambda: mix(tone(1760, 1740, 0.35, "square", 0.16, decay=8), tone(2640, 2600, 0.3, "sine", 0.2, decay=9),
        noise(0.05, 0.5, decay=60, seed=55)),
    "impact_tierra": lambda: mix(noise(0.4, 0.6, decay=8, smooth=0.92, seed=56), tone(90, 40, 0.35, "sine", 0.6, decay=7)),
    "impact_luz": lambda: mix(chord(("E6", "B6", "E7"), 0.45, "sine", 0.16, decay=5), noise(0.04, 0.3, decay=70, seed=57)),
    "impact_oscuridad": lambda: mix(tone(120, 40, 0.45, "saw", 0.3, decay=5), tone(126, 43, 0.45, "saw", 0.25, decay=5),
        noise(0.2, 0.25, decay=10, smooth=0.9, seed=58)),
    "throw": lambda: tone(400, 900, 0.18, "sine", 0.3, decay=8),
    "wobble": lambda: sequence(tone(300, 260, 0.06, "triangle", 0.4, decay=30), silence(0.05), tone(260, 300, 0.06, "triangle", 0.4, decay=30)),
    "caught": lambda: sequence(run(("C5", "E5", "G5"), 0.07), chord(("C5", "E5", "G5", "C6"), 0.6, "square", 0.12, decay=3)),
    "up": lambda: tone(500, 900, 0.18, "square", 0.18, decay=8),
    "down": lambda: tone(700, 300, 0.2, "square", 0.18, decay=8),
    "rest": lambda: run(("E5", "G5"), 0.12, "sine", 0.3, 10),
    "run": lambda: sequence(*[tone(f, f * 0.8, 0.05, "square", 0.2, decay=30) for f in (700, 600, 500, 400)]),
    "heal": lambda: sequence(run(("C5", "E5", "G5", "C6"), 0.1, "sine", 0.3, 8), chord(("C5", "E5", "G5", "C6"), 0.6, "sine", 0.15, decay=3)),
    "levelup": lambda: sequence(run(("G4", "C5", "E5", "G5"), 0.08), chord(("C5", "E5", "G5"), 0.5, "square", 0.12, decay=4)),
    "evolve": lambda: sequence(run(("C5", "D5", "E5", "G5", "A5", "C6", "D6", "E6"), 0.07, "triangle", 0.3, 8),
                               chord(("C5", "G5", "C6", "E6"), 1.0, "square", 0.12, decay=2)),
    "victory": lambda: sequence(run(("G4", "C5", "E5", "G5", "E5", "G5"), 0.1, "square", 0.22, 10),
                                chord(("C5", "E5", "G5", "C6"), 0.9, "square", 0.12, decay=2.5)),
    "defeat": lambda: sequence(run(("E5", "D5", "C5", "A4"), 0.16, "triangle", 0.3, 6), chord(("A3", "C4", "E4"), 0.8, "triangle", 0.2, decay=3)),
}


def shifted(name: str, octaves: int) -> str:
    """The note `name` moved by whole octaves; a rest stays a rest."""
    return name if name == "-" else "%s%d" % (name[:-1], int(name[-1]) + octaves)


def arpeggio(chords: list, bars: int, falling: bool) -> list:
    """A melody made of each bar's chord, a note per beat, so a section can rest from the tune."""
    out = []
    for b in range(bars):
        names = [n[:-1] for n in chords[b % len(chords)]]
        steps = [names[2] + "5", names[1] + "5", names[0] + "5", names[1] + "5"] if falling \
            else [names[0] + "5", names[1] + "5", names[2] + "5", names[1] + "5"]
        out += [(step, 2) for step in steps]
    return out


def tune(form: list, bpm: int, bars: int, chords: list, melody: list, beat: list, lead="square") -> list:
    """A long loop out of one tune: `form` lists its sections. "A" is the tune as written, "low" the
    tune an octave down on a soft lead over a bare beat, "arp" and "fall" the chords alone, rising
    or falling. Every section is `bars` long, so the joins fall on a bar line."""
    bare = ["k" if hit == "k" else "h" if hit == "s" else "." for hit in beat]
    out = []
    for section in form:
        if section == "A":
            out += song(bpm, bars, chords, melody, beat, lead=lead)
        elif section == "low":
            out += song(bpm, bars, chords, [(shifted(n, -1), length) for n, length in melody], bare, lead="triangle")
        else:
            out += song(bpm, bars, chords, arpeggio(chords, bars, section == "fall"), bare, lead="sine")
    return out


TUNE_RATE = 16000


def write_tune(path, samples: list, peak=0.85, loudness=0.09) -> None:
    """Writes a tune at TUNE_RATE, each sample the mean of those it replaces: a minute of music
    stays small, and these square and triangle voices lose little a phone's speaker would play."""
    step = RATE / TUNE_RATE
    slow = []
    for i in range(int(len(samples) / step)):
        chunk = samples[int(i * step):max(int(i * step) + 1, int((i + 1) * step))]
        slow.append(sum(chunk) / len(chunk))
    # Every tune at the same loudness, so one does not jump out after another.
    rms = (sum(v * v for v in slow) / len(slow)) ** 0.5
    scale = min(peak / max(1e-9, max(abs(v) for v in slow)), loudness / max(1e-9, rms))
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(TUNE_RATE)
        out.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * scale)) * 32767)) for v in slow))


MUSIC = {
    # The title: warm and unhurried, in F.
    "music_title": lambda: tune(
        ["A", "arp", "low", "A"],
        88, 8, [("F2", "A3", "C4"), ("C3", "E3", "G3"), ("D2", "F3", "A3"), ("A#2", "D3", "F3")],
        [("C5", 2), ("F5", 2), ("A5", 4), ("G5", 2), ("E5", 2), ("C5", 4),
         ("D5", 2), ("F5", 2), ("A5", 2), ("D6", 2), ("C6", 4), ("A#5", 2), ("A5", 2),
         ("A5", 2), ("C6", 2), ("F6", 4), ("E6", 2), ("C6", 2), ("G5", 4),
         ("F5", 2), ("A5", 2), ("D6", 2), ("C6", 2), ("A#5", 2), ("A5", 2), ("F5", 4)],
        list("k.......h...h..."), lead="triangle"),
    # The farm and the park: a walk in the country, in G.
    "music_campo": lambda: tune(
        ["A", "arp", "low", "A"],
        96, 8, [("G2", "B3", "D4"), ("E2", "G3", "B3"), ("C3", "E3", "G3"), ("D3", "F#3", "A3")],
        [("D5", 2), ("G5", 2), ("B5", 2), ("A5", 2), ("G5", 2), ("E5", 2), ("G5", 4),
         ("E5", 2), ("G5", 2), ("C6", 2), ("B5", 2), ("A5", 4), ("D5", 2), ("F#5", 2),
         ("G5", 2), ("B5", 2), ("D6", 2), ("B5", 2), ("G5", 3), ("E5", 1), ("B5", 4),
         ("C6", 2), ("B5", 2), ("A5", 2), ("G5", 2), ("A5", 2), ("F#5", 2), ("G5", 4)],
        list("k...h...s...h.h."), lead="triangle"),
    # The town: busier, in C.
    "music_barrio": lambda: tune(
        ["A", "arp", "low", "A"],
        112, 8, [("C3", "E3", "G3"), ("A2", "C4", "E4"), ("F2", "A3", "C4"), ("G2", "B3", "D4")],
        [("E5", 1), ("G5", 1), ("C6", 2), ("G5", 2), ("E5", 2), ("A5", 2), ("C6", 2), ("E5", 2), ("A5", 2),
         ("F5", 1), ("A5", 1), ("C6", 2), ("A5", 2), ("F5", 2), ("G5", 2), ("B5", 2), ("D6", 4),
         ("E6", 2), ("C6", 2), ("G5", 2), ("E5", 2), ("A5", 3), ("G5", 1), ("E5", 4),
         ("F5", 2), ("A5", 2), ("G5", 2), ("F5", 2), ("E5", 2), ("D5", 2), ("C5", 4)],
        list("k.h.s.h.k.h.s.hh"), lead="square"),
    # A wild fight: quick, in A minor.
    "music_combate": lambda: tune(
        ["A", "arp", "low", "fall", "A"],
        152, 8, [("A2", "C4", "E4"), ("F2", "A3", "C4"), ("G2", "B3", "D4"), ("E2", "G#3", "B3")],
        [("A5", 1), ("A5", 1), ("E5", 1), ("A5", 1), ("C6", 2), ("B5", 1), ("A5", 1),
         ("F5", 1), ("A5", 1), ("C6", 2), ("A5", 1), ("F5", 1), ("A5", 2),
         ("G5", 1), ("B5", 1), ("D6", 2), ("B5", 1), ("G5", 1), ("B5", 2),
         ("E5", 1), ("G#5", 1), ("B5", 2), ("E6", 2), ("D6", 1), ("B5", 1),
         ("A5", 1), ("C6", 1), ("E6", 2), ("D6", 1), ("C6", 1), ("A5", 2),
         ("F5", 1), ("A5", 1), ("C6", 1), ("F6", 1), ("E6", 2), ("C6", 2),
         ("G5", 1), ("B5", 1), ("D6", 1), ("G6", 1), ("F6", 2), ("D6", 2),
         ("E6", 2), ("D6", 1), ("C6", 1), ("B5", 2), ("G#5", 2)],
        list("k.h.s.hhk.k.s.h."), lead="square"),
    # The rival: faster and darker, in D minor.
    "music_rival": lambda: tune(
        ["A", "arp", "low", "fall", "A", "A"],
        164, 8, [("D2", "F3", "A3"), ("A#2", "D3", "F3"), ("C3", "E3", "G3"), ("A2", "C#4", "E4")],
        [("D5", 1), ("D5", 1), ("A5", 1), ("D5", 1), ("F5", 1), ("E5", 1), ("D5", 2),
         ("A#4", 1), ("D5", 1), ("F5", 1), ("A#5", 1), ("A5", 2), ("F5", 2),
         ("C5", 1), ("E5", 1), ("G5", 1), ("C6", 1), ("A#5", 2), ("G5", 2),
         ("A5", 1), ("C#6", 1), ("E6", 2), ("C#6", 1), ("A5", 1), ("E5", 2),
         ("D6", 2), ("A5", 1), ("D6", 1), ("F6", 2), ("E6", 1), ("D6", 1),
         ("A#5", 2), ("D6", 2), ("F6", 2), ("D6", 2),
         ("C6", 1), ("E6", 1), ("G6", 2), ("E6", 1), ("C6", 1), ("G5", 2),
         ("A5", 2), ("C#6", 2), ("E6", 2), ("A5", 2)],
        list("k.hhs.h.k.khs.hr"), lead="saw"),
    # A leader: a march with weight, in E minor.
    "music_lider": lambda: tune(
        ["A", "low", "arp", "A", "fall", "A"],
        144, 8, [("E2", "G3", "B3"), ("C3", "E3", "G3"), ("D3", "F#3", "A3"), ("B2", "D#4", "F#4")],
        [("E5", 2), ("B5", 2), ("G5", 1), ("A5", 1), ("B5", 2),
         ("C6", 3), ("B5", 1), ("G5", 2), ("E5", 2),
         ("D5", 1), ("F#5", 1), ("A5", 2), ("D6", 2), ("C6", 1), ("A5", 1),
         ("B5", 2), ("D#6", 2), ("F#6", 2), ("B5", 2),
         ("E6", 2), ("B5", 1), ("E6", 1), ("G6", 2), ("F#6", 1), ("E6", 1),
         ("C6", 2), ("E6", 2), ("G6", 3), ("E6", 1),
         ("D6", 1), ("F#6", 1), ("A6", 2), ("F#6", 1), ("D6", 1), ("A5", 2),
         ("B5", 2), ("D#6", 2), ("F#6", 1), ("D#6", 1), ("B5", 2)],
        list("k.khs.h.k.khs.sr"), lead="square"),
    # A fight won: bright and short, in C.
    "music_victoria": lambda: tune(
        ["A", "arp"],
        126, 8, [("C3", "E3", "G3"), ("F2", "A3", "C4"), ("G2", "B3", "D4"), ("C3", "E3", "G3")],
        [("G5", 1), ("G5", 1), ("G5", 1), ("C6", 3), ("E6", 2),
         ("F6", 2), ("E6", 1), ("F6", 1), ("A6", 4),
         ("G6", 2), ("D6", 2), ("B5", 2), ("D6", 2),
         ("C6", 2), ("E6", 2), ("G6", 4),
         ("E6", 1), ("E6", 1), ("E6", 1), ("G6", 3), ("C6", 2),
         ("A5", 2), ("C6", 2), ("F6", 4),
         ("D6", 2), ("G6", 2), ("B6", 2), ("G6", 2),
         ("C6", 4), ("G5", 2), ("C6", 2)],
        list("k...s...k.k.s.h."), lead="square"),
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    only = sys.argv[1:]
    for name, make in SOUNDS.items():
        if not only or name in only:
            write(OUT / f"{name}.wav", make())
    for name, make in MUSIC.items():
        if not only or name in only:
            write_tune(OUT / f"{name}.wav", make())
    print(OUT, len(SOUNDS), "effects,", len(MUSIC), "tunes")


if __name__ == "__main__":
    main()
