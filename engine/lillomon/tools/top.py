#!/usr/bin/env python3
"""The strongest grown lillomon, as a table and a phone-width picture.

  python3 engine/lillomon/tools/top.py [how many] [--team] [--level 60] [--quick] [--lang es|en] [--out DIR]

Two measures, both played by tools/playthrough.gd under the game's real rules: the share of one-against-one
duels a creature wins against every other a finished game can field (`rank`), and how much a random team
of five gains against the six Old Ones on hard for having it (`teams`). The list is ordered by the sum of
both places. With --team it also climbs to the best five a game can hold (`climb`): one starter's line, one
form of the mascot. Writes only into a new temporary folder, or DIR. The picture needs Pillow.
"""
import argparse
import re
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

GAME = Path(__file__).resolve().parent.parent
REPO = GAME.parent.parent
FIGURES = ["hp", "attack", "defence", "speed"]
WORDS = {
    "es": {"title": "LOS %d MÁS FUERTES", "team": "EL MEJOR EQUIPO", "under": "Nivel %d · duelos ganados de 100 · lo que suma en un equipo",
           "won": "gana %s de 100 visitas a los Antiguos en difícil", "legend": "legendario", "hp": "vida", "attack": "ataque",
           "defence": "defensa", "speed": "velocidad", "in_team": "equipo"},
    "en": {"title": "THE %d STRONGEST", "team": "THE BEST TEAM", "under": "Level %d · duels won of 100 · what it adds to a team",
           "won": "wins %s of 100 visits to the Old Ones on hard", "legend": "legendary", "hp": "health", "attack": "attack",
           "defence": "defence", "speed": "speed", "in_team": "team"},
}


def play(args, limit):
    """Runs the measuring tool and returns the lines it prints."""
    out = subprocess.run([str(REPO / "scripts" / "godot.sh"), "--headless", "--path", str(GAME), "--script", "tools/playthrough.gd", "--"] + [str(a) for a in args],
                         capture_output=True, text=True, timeout=limit, cwd=REPO).stdout
    return [line.split() for line in out.splitlines() if line.split() and line.split()[0] in ("duel", "team", "step", "best")]


def species():
    """id -> name, elements, don, figures and whether it is legendary, read from the bestiary."""
    known = {}
    for line in (GAME / "game" / "bestiary.gd").read_text().splitlines():
        found = re.match(r'\t"(\w+)": \{"name": "([^"]+)"', line)
        if not found:
            continue
        field = lambda key, default="": (re.search(r'"%s": "?([\w.]+)"?' % key, line) or [None, default])[1]
        known[found[1]] = {"name": found[2], "elements": [e for e in (field("element"), field("second")) if e], "don": field("don"),
                           "legend": field("legend") == "true", **{f: int(field(f, "0")) for f in FIGURES}}
    return known


def game_words(lang):
    """The game's own names for elements and dons in `lang`."""
    text = (GAME / "game" / "texts.gd").read_text()
    which = 0 if lang == "es" else 1
    words = {}
    for key in set(re.findall(r'"((?:element|don)_[a-z]+)": "', text)):
        if key.startswith("don_about"):
            continue
        said = re.findall(r'"%s": "([^"]+)"' % key, text)
        words[key] = said[min(which, len(said) - 1)]
    return words


def about(one, lang, words):
    """The line under a creature: what it is by its data."""
    top = max(FIGURES, key=lambda f: one[f])
    parts = ([WORDS[lang]["legend"]] if one["legend"] else []) + ([words.get("don_" + one["don"], one["don"])] if one["don"] else [])
    return " · ".join(parts + ["%s %d" % (WORDS[lang][top], one[top])])


def draw(path, title, under, cards, lang):
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError:
        print("no picture: Pillow is not installed in this Python (the repo's .venv has it)")
        return False
    font = lambda size: ImageFont.truetype(str(GAME / "assets" / "fonts" / "Jersey15-Regular.ttf"), size)
    rows = (len(cards) + 1) // 2
    wide, tall = 1080, 230 + rows * 430
    sheet = Image.new("RGB", (wide, tall), (43, 35, 64))
    pen = ImageDraw.Draw(sheet)
    pen.text((40, 24), title, font=font(96), fill=(255, 214, 92))
    pen.text((40, 126), under, font=font(36), fill=(248, 246, 234))
    for i, card in enumerate(cards):
        x, y = 30 + (i % 2) * 520, 200 + (i // 2) * 430
        pen.rounded_rectangle((x, y, x + 500, y + 410), 18, fill=(248, 246, 234))
        art = Image.open(GAME / "assets" / "creatures" / (card["id"] + ".png")).convert("RGBA")
        art = art.crop(art.getbbox())
        zoom = max(1, int(min(250 / art.width, 230 / art.height)))
        art = art.resize((art.width * zoom, art.height * zoom), Image.NEAREST)
        sheet.paste(art, (x + 250 - art.width // 2, y + 262 - art.height), art)
        pen.text((x + 20, y + 8), str(i + 1), font=font(64), fill=(217, 72, 43))
        pen.text((x + 480, y + 12), card["right"], font=font(52), fill=(46, 125, 90), anchor="ra")
        pen.text((x + 20, y + 272), card["name"], font=font(54), fill=(43, 35, 64))
        pen.text((x + 480, y + 288), card["elements"], font=font(32), fill=(120, 100, 80), anchor="ra")
        pen.text((x + 20, y + 338), card["about"], font=font(32), fill=(90, 80, 110))
    sheet.save(path)
    return True


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("how_many", nargs="?", type=int, default=6)
    ask.add_argument("--team", action="store_true", help="also climb to the best team of five a game can hold")
    ask.add_argument("--level", type=int, default=60)
    ask.add_argument("--quick", action="store_true", help="fewer fights: an answer in about a minute, rougher")
    ask.add_argument("--lang", choices=["es", "en"], default="es")
    ask.add_argument("--out", help="folder for the table and the pictures (a new temporary one when not given)")
    args = ask.parse_args()
    times, teams, visits, climb_visits = (2, 80, 10, 20) if args.quick else (4, 300, 20, 40)
    folder = Path(args.out) if args.out else Path(tempfile.mkdtemp(prefix="lillomon-top-"))
    folder.mkdir(parents=True, exist_ok=True)
    known, words, said = species(), game_words(args.lang), WORDS[args.lang]
    print("Measuring: about %s for the list%s. One Godot process at a time." % ("1 minute" if args.quick else "3 minutes", ", and 2 to 10 more for the team" if args.team else ""), flush=True)
    started = time.time()

    duels = {line[1]: float(line[2]) for line in play(["rank", times, "at=%d" % args.level], 1800) if line[0] == "duel"}
    if not duels:
        sys.exit("the measuring tool printed nothing: run scripts/godot.sh --headless --path engine/lillomon --import once, then again")
    played = [(float(line[1]), line[2:]) for line in play(["teams", teams, visits, "at=%d" % args.level], 1800) if line[0] == "team"]
    mean = statistics.mean(won for won, _ in played)
    adds = {}
    for one in duels:
        with_it = [won for won, team in played if one in team]
        adds[one] = statistics.mean(with_it) - mean if with_it else 0.0
    by_duel = sorted(duels, key=lambda one: -duels[one])
    by_team = sorted(duels, key=lambda one: -adds[one])
    order = sorted(duels, key=lambda one: (by_duel.index(one) + by_team.index(one), -duels[one]))

    lines = ["%-3s %-14s %-20s %6s %7s  %s" % ("#", "", "", "duels", said["in_team"], ""), ""]
    for place, one in enumerate(order[:max(args.how_many, 1)], 1):
        this = known[one]
        elements = " · ".join(words.get("element_" + e, e) for e in this["elements"])
        lines.append("%-3d %-14s %-20s %6.1f %+7.1f  %s" % (place, this["name"], elements, duels[one], adds[one], about(this, args.lang, words)))
    lines.append("")
    lines.append("%d creatures, %d fights each; %d random teams of five, %d visits each (their mean: %.1f of 100)." % (len(duels), (len(duels) - 1) * 2 * times, len(played), visits, mean))
    cards = [{"id": one, "name": known[one]["name"], "elements": " · ".join(words.get("element_" + e, e) for e in known[one]["elements"]),
              "right": "%.0f  %+.0f" % (duels[one], adds[one]), "about": about(known[one], args.lang, words)} for one in order[:args.how_many]]
    if draw(folder / "top.png", said["title"] % len(cards), said["under"] % args.level, cards, args.lang):
        lines.append("picture: %s" % (folder / "top.png"))

    if args.team:
        steps = play(["climb", climb_visits, "at=%d" % args.level] + order[:16], 3600)
        best = next((line for line in steps if line[0] == "best"), None)
        if best:
            lines += ["", "%s: %s" % (said["team"], ", ".join(known[one]["name"] for one in best[2:])), said["won"] % best[1],
                      "climbed in %d steps from the first five of the list a game can hold, trying the first 16" % (len(steps) - 1)]
            team_cards = [{"id": one, "name": known[one]["name"], "elements": " · ".join(words.get("element_" + e, e) for e in known[one]["elements"]),
                           "right": "%.0f" % duels[one], "about": about(known[one], args.lang, words)} for one in best[2:]]
            if draw(folder / "team.png", said["team"], said["won"] % best[1], team_cards, args.lang):
                lines.append("picture: %s" % (folder / "team.png"))
    lines.append("took %d s" % (time.time() - started))
    (folder / "top.txt").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))
    print("table: %s" % (folder / "top.txt"))


if __name__ == "__main__":
    main()
