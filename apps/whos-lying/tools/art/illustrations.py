#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini (scripts/gemini_image.py), in one glossy 3D-cartoon
style anchored on the civilian's portrait: role portraits, scene headers, mode badges, a tile per
built-in word pack and the app icon's two pieces (the head and its speech bubble).

Usage (repo root):
    .venv/bin/python apps/whos-lying/tools/art/illustrations.py [id ...] [--raw DIR] [--jobs N]

Without ids it draws every piece whose drawable is missing; with ids it redraws those. Raw images
and their prompts go to --raw; the app gets each one trimmed to its subject, fitted to its size and
saved as WebP in app/src/main/res/drawable-nodpi/ (the icon's art stays raw, for
tools/generate_icon.py). The anchor (role_civilian) is drawn first and passed as the style
reference for the rest. Billed per image.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

APP = Path(__file__).resolve().parents[2]
ROOT = APP.parents[1]
DRAWABLES = APP / "app/src/main/res/drawable-nodpi"
ICON_ART = APP / "tools/art/icon.png"

STYLE = (
    "Polished glossy 3D cartoon illustration for a mobile party game, in the style of modern "
    "memoji-like 3D avatars and top casual mobile game ads: soft rounded shapes, smooth gradients, "
    "a glossy highlight, warm studio lighting, rich bold colours, friendly expressive faces with big "
    "eyes. Made-up characters, not real people; no logos, no brands, no letters, no numbers, no text "
    "anywhere. Exactly one subject unless told otherwise: no second head, face or figure behind or "
    "beside it, five fingers on every hand. No frame, no circle, no badge or card shape behind it, "
    "no background scenery."
)
SAME_STYLE = (
    " Match the rendering style, lighting, proportions and finish of the reference image exactly, "
    "but draw the new subject described."
)
PORTRAIT = " Half-length portrait from the waist up, facing the viewer, centered, filling the frame."
OBJECT = " A single object or small group of objects, centered and filling the frame, readable at a small size."
PIECES: dict[str, tuple[str, str, tuple[int, int]]] = {
    # id: (aspect, description, size)
    "role_civilian": ("3:4", "A friendly CIVILIAN: a cheerful young woman with curly brown hair in a teal hoodie, giving a confident thumbs up with one hand, a warm open smile." + PORTRAIT, (384, 512)),
    "role_impostor": ("3:4", "A sly IMPOSTOR: a man wearing a black domino eye mask over his eyes, a dark charcoal trench coat with the collar turned up, a dark fedora, a mischievous sideways glance and a sneaky grin, one finger raised to his lips." + PORTRAIT, (384, 512)),
    "role_journalist": ("3:4", "A curious JOURNALIST: a young man with round glasses and a mustard-yellow jacket, a press pass on a lanyard, holding up a small notebook and a pencil, eyebrows raised, eager to find out the secret." + PORTRAIT, (384, 512)),
    "role_secret": ("3:4", "A sealed secret envelope: a thick cream paper envelope standing upright, closed with a big glossy red wax seal, a few golden sparkles around it." + OBJECT, (384, 512)),
    "art_home": ("1:1", "A group of four friends huddled together looking suspicious and playful: a woman with curly hair in a teal hoodie, a man with round glasses in a mustard jacket, a woman with a long dark ponytail in a red top, and in the middle a grinning man wearing a black domino eye mask and a dark fedora. Exactly four people, each with one head. Waist up, centered.", (640, 640)),
    "art_debate": ("1:1", "Two big glossy chunky speech bubbles overlapping, one orange and one white, with three dots in the white one." + OBJECT, (512, 512)),
    "art_timeup": ("1:1", "A shiny red twin-bell alarm clock ringing and shaking, with little motion marks around it, its hands pointing straight up." + OBJECT, (512, 512)),
    "art_vote": ("1:1", "A glossy ballot box with a blank white card being dropped into its slot, the box in deep orange-red with a golden trim." + OBJECT, (512, 512)),
    "art_expose": ("1:1", "A big shiny golden magnifying glass with a pair of wide cartoon eyes peeking through its lens, dramatic and curious. Nothing else inside the lens." + OBJECT, (512, 512)),
    "art_win_civilians": ("1:1", "Three cheering friends jumping with joy, arms up in victory: a woman with curly hair in a teal hoodie, a man in a blue sweater, a woman with a dark bob in a yellow top. Exactly three people. Waist up, centered.", (512, 512)),
    "art_win_impostors": ("1:1", "A triumphant sly man wearing a black domino eye mask and a dark fedora and charcoal trench coat, laughing smugly with his arms crossed, a few golden coins tumbling around him." + PORTRAIT, (512, 512)),
    "art_win_journalist": ("1:1", "A thrilled young man with round glasses and a mustard-yellow jacket holding up a big newspaper front page with a blank headline area and blank columns (no letters), shouting with excitement." + PORTRAIT, (512, 512)),
    "art_podium": ("1:1", "A shiny golden trophy cup with two big handles on a small three-step podium in orange, red and navy, golden sparkles and a few confetti pieces around it." + OBJECT, (512, 512)),
    "art_packs_empty": ("1:1", "An open cardboard box with a fan of blank colourful playing cards (orange, turquoise, pink, yellow) popping out of it, a tiny sparkle on top." + OBJECT, (512, 512)),
    "art_rules": ("1:1", "An open glossy rule book with blank pages (no writing) and an orange ribbon bookmark, a small golden star above it." + OBJECT, (192, 192)),
    "art_hint": ("1:1", "A glowing yellow light bulb with a few small light rays around it." + OBJECT, (192, 192)),
    "art_drawing": ("1:1", "A wooden painter's palette with blobs of orange, red, yellow and blue paint and a paintbrush resting on it." + OBJECT, (192, 192)),
    "mode_original": ("1:1", "A black domino eye mask lying on a dark fedora hat." + OBJECT, (192, 192)),
    "mode_mysterious": ("1:1", "A glossy purple question-mark-shaped cloud of smoke curling up from a small closed wooden box." + OBJECT, (192, 192)),
    "mode_chaos": ("1:1", "A spinning glossy tornado swirl in orange and red with a pair of dice and playing cards caught in it." + OBJECT, (192, 192)),
    "pack_food": ("1:1", "A slice of pepperoni pizza with stretchy melted cheese next to a juicy burger." + OBJECT, (256, 256)),
    "pack_places": ("1:1", "A glossy globe of the Earth on a stand with a small red map pin stuck in it and a paper plane flying around it." + OBJECT, (256, 256)),
    "pack_animals": ("1:1", "A cute lion cub's head with a fluffy orange mane and a small leaf beside it." + OBJECT, (256, 256)),
    "pack_home": ("1:1", "A steaming coffee mug next to a cosy armchair cushion and a house key on a ring." + OBJECT, (256, 256)),
    "pack_jobs": ("1:1", "A red firefighter helmet, a white chef hat and a stethoscope arranged together." + OBJECT, (256, 256)),
    "pack_sports": ("1:1", "A basketball, a tennis racket and a gold medal on a ribbon arranged together." + OBJECT, (256, 256)),
    "pack_football": ("1:1", "A classic round football (soccer ball, white with black pentagons, not an American football) resting on an orange football boot." + OBJECT, (256, 256)),
    "pack_movies": ("1:1", "A film clapperboard (blank, no writing) with a red and white striped popcorn bucket full of popcorn." + OBJECT, (256, 256)),
    "pack_famous": ("1:1", "A shiny golden star on a short red carpet with a pair of sunglasses resting on it." + OBJECT, (256, 256)),
    "pack_characters": ("1:1", "A purple wizard hat with gold stars, a superhero cape in red and a magic wand, arranged together." + OBJECT, (256, 256)),
    "pack_music": ("1:1", "A retro silver microphone next to an orange electric guitar and two floating music notes." + OBJECT, (256, 256)),
    "pack_brands": ("1:1", "A plain unbranded sneaker in orange and white next to a plain shopping bag, with no logos at all." + OBJECT, (256, 256)),
    "pack_body": ("1:1", "A glossy red heart with a small white medical plaster on it and a stethoscope curled around it." + OBJECT, (256, 256)),
    "pack_school": ("1:1", "An orange school backpack with a pencil, a ruler and an apple beside it." + OBJECT, (256, 256)),
    "pack_fantasy": ("1:1", "A cute small purple dragon with tiny wings hugging a sparkling crystal." + OBJECT, (256, 256)),
    "pack_tech": ("1:1", "A smartphone with a blank glowing screen next to a pair of wireless earbuds and a small game controller." + OBJECT, (256, 256)),
    "pack_transport": ("1:1", "A cute red car next to a small yellow bus and a paper-plane-like white airplane above them." + OBJECT, (256, 256)),
    "pack_fashion": ("1:1", "A red dress on a hanger with a pair of sunglasses and a high-heeled shoe beside it." + OBJECT, (256, 256)),
    "pack_summer": ("1:1", "A beach scene in miniature: a striped beach umbrella over a small sand mound with a beach ball and a starfish." + OBJECT, (256, 256)),
    "pack_games": ("1:1", "A pair of red dice, a chess knight and a few blank playing cards arranged together." + OBJECT, (256, 256)),
    "pack_parties": ("1:1", "A party popper bursting confetti and streamers next to a bunch of three balloons and a wrapped gift." + OBJECT, (256, 256)),
    "pack_christmas": ("1:1", "A small decorated Christmas tree with red and gold baubles and a star on top, next to a wrapped present with a red ribbon" + OBJECT, (256, 256)),
    "icon": ("1:1", "App icon art for a party game about finding the liar. Redraw exactly the character of the reference image: the same sly grinning head with the black domino eye mask, the same dark brown fedora, the same face, eyes glancing sideways, one eyebrow raised. No speech bubble or anything else beside the cheek or the chin, the cheek and jaw drawn whole. The whole head and the whole hat inside the picture with a clear margin all round, nothing cut off; readable at a tiny size.", (1024, 1024)),
    "icon_bubble": ("1:1", "App icon art: one chunky glossy orange speech bubble, rounded, with a short tail at its lower left, a soft white glossy highlight on its upper left, three small white dots inside it. Only the speech bubble, no character." + OBJECT, (1024, 1024)),
}
ANCHOR = "role_civilian"
# Green, teal and mint subjects are drawn on magenta so keying the background out leaves them whole;
# pink and purple ones stay on green (magenta keying would eat them).
MAGENTA_KEY = {
    "role_civilian", "art_home", "art_win_civilians", "pack_animals", "pack_football", "pack_summer",
    "pack_games", "art_packs_empty", "art_expose", "icon_bubble",
}
# The launcher icon's pieces stay raw in tools/art/ for tools/generate_icon.py, which places them apart
# inside the adaptive safe zone. The head is redrawn from the committed head (its reference), so the
# character stays the same; the bubble takes the head's finish.
ICON_PIECES = {"icon": ICON_ART, "icon_bubble": APP / "tools/art/icon_bubble.png"}
ICON_REFS = {"icon": ICON_ART, "icon_bubble": ICON_ART}


def draw(piece: str, raw: Path) -> None:
    """Draws `piece` raw into `raw` and its app copy into drawable-nodpi (or tools/art/ for the icon)."""
    aspect, description, size = PIECES[piece]
    prompt = STYLE + " " + description
    refs: list[str] = []
    if piece in ICON_REFS:
        prompt += SAME_STYLE.replace("but draw the new subject described", "as described")
        refs = ["--ref", str(ICON_REFS[piece])]
    elif piece != ANCHOR:
        prompt += SAME_STYLE
        refs = ["--ref", str(raw / f"{ANCHOR}.png")]
    out = raw / f"{piece}.png"
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(out), prompt, "--transparent", "--aspect", aspect]
    if piece in MAGENTA_KEY:
        command += ["--key", "magenta"]
    subprocess.run(command + refs, check=True, stdout=subprocess.DEVNULL)
    export(piece, raw)


def export(piece: str, raw: Path) -> None:
    """Trims the raw image to its subject and writes the app's copy."""
    size = PIECES[piece][2]
    image = Image.open(raw / f"{piece}.png").convert("RGBA")
    corners = [image.getpixel((x, y))[3] for x in (0, image.width - 1) for y in (0, image.height - 1)]
    if max(corners) > 0:
        print(f"WARNING {piece}: the background was not keyed out (the model drew its own); redraw it", flush=True)
    box = image.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    if box:
        image = image.crop(box)
    image.thumbnail(size, Image.Resampling.LANCZOS)
    if piece in ICON_PIECES:
        image.save(ICON_PIECES[piece], optimize=True)
    else:
        DRAWABLES.mkdir(parents=True, exist_ok=True)
        image.save(DRAWABLES / f"{piece}.webp", "WEBP", quality=88, method=6)
    print(f"{piece}: {image.size}", flush=True)


def target(piece: str) -> Path:
    return ICON_PIECES.get(piece, DRAWABLES / f"{piece}.webp")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / "whos-lying-art")
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--export-only", action="store_true", help="re-export from the raw images, no drawing")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    unknown = [piece for piece in args.ids if piece not in PIECES]
    if unknown:
        raise SystemExit(f"Unknown pieces: {', '.join(unknown)}")
    todo = args.ids or [piece for piece in PIECES if not target(piece).exists()]
    if args.export_only:
        for piece in todo:
            export(piece, args.raw)
        return 0
    needs_anchor = any(piece not in ICON_REFS for piece in todo)
    if ANCHOR in todo or (needs_anchor and not (args.raw / f"{ANCHOR}.png").exists()):
        draw(ANCHOR, args.raw)
        todo = [piece for piece in todo if piece != ANCHOR]
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for future in [pool.submit(draw, piece, args.raw) for piece in todo]:
            future.result()
    return 0


if __name__ == "__main__":
    sys.exit(main())
