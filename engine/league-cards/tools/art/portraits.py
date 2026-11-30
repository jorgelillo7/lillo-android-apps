#!/usr/bin/env python3
"""Draws the game's illustrations with Gemini (scripts/gemini_image.py), in one cartoon style
anchored on the defender's card portrait: the shop cards (one per basic type and one per star, in
assets/cards/, fitting 360x480) and the managers' avatars (head and shoulders, in assets/avatars/,
fitting 256x256).

Usage:
    .venv/bin/python engine/league-cards/tools/art/portraits.py [id ...] [--raw DIR]

Without ids it draws every illustration that is missing; with ids it redraws those. The raw images
and their prompts go to --raw (default: a folder in the system temp dir); the game gets each one
trimmed to its figure and scaled down. The anchor (def) is drawn first and passed as the style
reference for all the others. Billed per image.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
CARDS = ROOT / "engine/league-cards/assets/cards"
AVATARS = ROOT / "engine/league-cards/assets/avatars"
SIZE = (360, 480)
AVATAR_SIZE = (256, 256)
ART = ROOT / "engine/league-cards/assets/art"
ART_SIZE = (640, 640)
# Bigger pieces: the title screen's key art, the type badges and the app icon's art.
BADGE = (
    "A single game UI badge icon for a mobile football card game, in the polished cartoon style of top "
    "casual mobile game ads: chunky, thick dark outline, bold flat colours with soft cel shading and a "
    "glossy highlight, readable at a tiny size. Centered, filling the frame, no text, no background. "
)
SCENES = {
    "badge-def": BADGE + "A sturdy blue (#2f6fdb) heater shield with a gold rim and, in its middle, a round soccer ball (white with black pentagons, not an American football).",
    "badge-fwd": BADGE + "An orange (#f2a516) football boot kicking, trailing bright flames, with a small white football.",
    "badge-wng": BADGE + "A green (#1f9e6e) football boot with two small white wings on its heel, motion streaks behind it.",
    "badge-gk": BADGE + "A big pink (#f06aa8) goalkeeper glove, palm out, with a white cuff and a gold star on the palm.",
    "trophy": BADGE + "A big shiny golden football trophy cup with two large handles on a dark wooden plinth with a gold plate, sparkles around it, triumphant.",
    "heart": BADGE + "A plump glossy red heart, a life in the game.",
    "heart-lost": BADGE + "A cracked, broken heart in dull dark grey-purple, with a small sad crack down the middle, a life lost in the game.",
    "coin": BADGE + "A thick shiny gold coin seen slightly from the side, with a big embossed letter M on its face.",
    "icon": "App icon art for a mobile football card game called El Gran Llorón, in the polished cartoon style of top casual mobile game ads: thick dark outlines, bold flat colours, soft cel shading, glossy highlights. A tight close-up of a chibi footballer's big head with a blue headband, bawling with two fountains of cartoon tears, hugging the top of a shiny golden trophy cup that also sheds one big blue tear. Match the drawing style of the reference character exactly. The face and the cup fill the frame, readable at a tiny size. No text, no background.",
    "keyart": "Key art for the title screen of a mobile football card game called El Gran Llorón (the big cry-baby), in the polished cartoon style of top casual mobile game ads: thick dark outlines, bold flat colours with soft cel shading and glossy highlights. A chibi footballer in a white kit hugging an oversized shiny golden trophy cup with two big handles, comically bawling with fountains of cartoon tears, while the cup itself also sheds one big glossy blue tear; gold confetti and a few small footballs flying around him. Match the drawing style of the reference character exactly. Centered, full figure, no text, no background scenery.",
}
AVATAR_STYLE = (
    "A round-friendly head-and-shoulders avatar for a mobile game's player badge, in the polished "
    "cartoon style of top casual mobile game ads: big expressive head, thick dark outlines, bold flat "
    "colours with soft cel shading and a glossy highlight. A made-up cartoon person, not a real one. "
    "Exactly one person with exactly one head: no second head, face or figure behind or beside him. "
    "Facing the viewer, centered, head and shoulders filling the frame. No text, no background "
    "scenery, no circle or frame behind him."
)
# The league's managers, the guest and the reporter, drawn from their nickname and their habit in
# the game (never from what anyone looks like).
MANAGERS = {
    "manu": "ManuPodcast, a podcaster: big headphones round his neck, a studio microphone in front of him, mid-sentence with a raised finger, a farmer's straw hat (he farms stars).",
    "fabio": "LlorosFabio, a man who always ends up crying: comic big tears welling up but a hopeful smile, holding binoculars (he hunts the leader's stars), a red scarf.",
    "lucen": "excelLucen, a spreadsheet wizard: rectangular glasses, a sly calculating smile, a pencil behind his ear. Beside his face he holds up exactly one small laptop, turned towards the viewer so its open screen faces us, glowing bright white with a colourful spreadsheet (yellow and blue cells, a red bar chart). No other laptop or screen anywhere.",
    "pablo": "pabloChanchus, a laid-back wheeler-dealer: sunglasses on his forehead, a little pink piggy-bank badge on his jacket, a patient knowing grin.",
    "ruben": "rubenTodoONada, an all-or-nothing gambler: sweating, gritted grin, a stopwatch in his hand at the last second, a poker chip behind his ear.",
    "javi": "Nostrajavi, a fortune teller: a purple robe with stars, a glowing crystal ball in his hands, mysterious raised eyebrow, a tiny pointed hat.",
    "gafe": "lillogafe, a jinx: a little rain cloud with a lightning bolt over his head, a black cat on his shoulder, holding a small paper lantern, awkward smile.",
    "guest": "El Invitado, the guest who sits on the sofa: comfy hoodie, a bowl of popcorn, a cushion under his arm, curious friendly face.",
    "reporter": "the league's reporter: a press badge on a lanyard, a big microphone held up, a notebook and pen behind his ear, an excited scoop face.",
}

STYLE = (
    "Character art for a mobile football card game, in the polished cartoon style of top casual "
    "mobile game ads: a chibi footballer with a big head and a small body, thick dark outlines, "
    "bold flat colours with soft cel shading and a glossy highlight, an expressive face. "
    "Plain football kit with no logos, no numbers, no text. Full body, centered, filling the frame. "
    "No text and no background scenery."
)
SAME_STYLE = " Match the drawing style, line weight, proportions and colouring of the reference image exactly, but draw a new character."

# id -> what makes the character; the kit colour is part of the look.
CHARACTERS = {
    "def": "A tough DEFENDER: stocky, arms crossed, determined frown, blue headband, white shirt and white shorts, dark boots. Three-quarter view, standing.",
    "fwd": "A powerful STRIKER: muscular, charging forward with one foot drawn back to smash the ball, fierce grin, short spiky hair, orange shirt and white shorts, a football at his feet.",
    "wng": "A lightning-fast WINGER: slim, sprinting with motion lines behind him, cheeky smirk, wind-swept fringe, green shirt and white shorts.",
    "gk": "A GOALKEEPER: wide ready stance, huge padded gloves raised, focused look, bright pink long-sleeved keeper jersey, black shorts, a cap turned backwards.",
    "el-muro": "EL MURO, a star defender as wide as a brick wall: huge square shoulders, granite jaw, arms spread to block everything, a faint brick pattern on his blue shirt, white shorts. A small gold star pin on his chest.",
    "el-candado": "EL CANDADO, a star defender who locks out every striker: a big golden padlock pendant, arms folded, one eyebrow raised, sly grin, blue shirt with a chain trim, white shorts. A small gold star pin on his chest.",
    "la-roca": "LA ROCA, a star female defender as solid as stone: strong build, stone-grey hair in a tight bun, unshakeable calm look, fists on hips, blue shirt, white shorts. A small gold star pin on her chest.",
    "el-tanque": "EL TANQUE, a massive star striker who flattens defences: barrel chest, charging head-first with dust clouds at his boots, gritted teeth, orange shirt, white shorts. A small gold star pin on his chest.",
    "el-ariete": "EL ARIETE, a star striker built like a battering ram: head down, thick neck, curled ram-horn hairstyle, bursting through, orange shirt, white shorts. A small gold star pin on his chest.",
    "el-bisonte": "EL BISONTE, a hulking star striker like a bison: shaggy dark beard and mane, huge hunched shoulders, snorting with a puff of steam from his nose, orange shirt, white shorts. A small gold star pin on his chest.",
    "la-flecha": "LA FLECHA, a star female winger fast as an arrow: leaning into a sprint, long ponytail streaming, arrow-shaped motion streaks behind her, confident smile, green shirt, white shorts. A small gold star pin on her chest.",
    "el-cohete": "EL COHETE, a star winger fast as a rocket: blasting off with little flames and smoke from his boots, goggles pushed up on his forehead, huge grin, green shirt, white shorts. A small gold star pin on his chest.",
    "la-gacela": "LA GACELA, an elegant star female winger: leaping gracefully mid-stride like a gazelle, long legs, braided hair, serene smile, green shirt, white shorts. A small gold star pin on her chest.",
    "el-pulpo": "EL PULPO, a star goalkeeper who seems to have eight arms: diving sideways with his arms drawn as a blur of many gloved hands, wide eyes, bright pink keeper jersey, black shorts. A small gold star pin on his chest.",
    "la-arana": "LA ARAÑA, a star female goalkeeper: crouched low and ready, spider-web pattern on her big gloves and jersey sleeves, sharp focused eyes, dark purple keeper jersey, black shorts. A small gold star pin on her chest.",
    "el-gato": "EL GATO, a star goalkeeper as agile as a cat: pouncing mid-air, hair styled into two little cat-ear tufts, cat-like grin, bright yellow keeper jersey, black shorts. A small gold star pin on his chest.",
}
ANCHOR = "def"
# Green subjects are drawn on magenta, so keying the background out leaves them whole.
MAGENTA_KEY = {"badge-wng", "wng", "la-flecha", "el-cohete", "la-gacela"}


def draw(card: str, raw: Path) -> None:
    """Draws `card` raw into `raw` and its game copy into assets/cards/ or assets/avatars/."""
    avatar = card in MANAGERS
    scene = card in SCENES
    out = raw / f"{card}.png"
    if scene:
        prompt = SCENES[card]
    else:
        prompt = (AVATAR_STYLE + " " + MANAGERS[card]) if avatar else (STYLE + " " + CHARACTERS[card])
    refs: list[str] = []
    if card != ANCHOR:
        prompt += "" if scene else SAME_STYLE
        anchor = raw / f"{ANCHOR}.png"
        refs = ["--ref", str(anchor if anchor.exists() else CARDS / f"{ANCHOR}.png")]
    aspect = "1:1" if avatar or scene else "3:4"
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(out), prompt, "--transparent", "--aspect", aspect]
    if card in MAGENTA_KEY:
        command += ["--key", "magenta"]
    subprocess.run(command + refs, check=True)
    image = Image.open(out).convert("RGBA")
    box = image.getchannel("A").getbbox()
    if box:
        image = image.crop(box)
    image.thumbnail((128, 128) if card.startswith("badge-") or card in ("heart", "heart-lost", "coin") else ART_SIZE if scene else AVATAR_SIZE if avatar else SIZE, Image.Resampling.LANCZOS)
    folder = ART if scene else AVATARS if avatar else CARDS
    folder.mkdir(parents=True, exist_ok=True)
    image.save(folder / f"{card}.png", optimize=True)
    print(f"{card}: {image.size}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / "league-cards-portraits")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    every = {**CHARACTERS, **MANAGERS, **SCENES}
    unknown = [card for card in args.ids if card not in every]
    if unknown:
        raise SystemExit(f"Unknown portraits: {', '.join(unknown)}")
    todo = args.ids or [card for card in CHARACTERS if not (CARDS / f"{card}.png").exists()] + [
        card for card in MANAGERS if not (AVATARS / f"{card}.png").exists()
    ] + [card for card in SCENES if not (ART / f"{card}.png").exists()]
    if ANCHOR in todo:
        todo.remove(ANCHOR)
        draw(ANCHOR, args.raw)
    for card in todo:
        draw(card, args.raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
