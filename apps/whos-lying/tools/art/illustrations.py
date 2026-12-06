#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini (scripts/gemini_image.py), in one glossy 3D-cartoon
style anchored on the civilian's portrait: role portraits, scene headers, mode badges, a tile per
built-in word pack and the app icon's two pieces (the head and its speech bubble).

Usage (repo root):
    .venv/bin/python apps/whos-lying/tools/art/illustrations.py [id ...] [--raw DIR] [--jobs N] [--export-only]

Without ids it draws every piece whose output is missing; with ids it redraws those. The driver is
scripts/art_lib.py: each piece is trimmed to its subject and saved as WebP in
app/src/main/res/drawable-nodpi/, except the icon's two pieces, kept as PNG in tools/art/ for
tools/generate_icon.py. The anchor (role_civilian) is the style reference of every other piece; the
icon's pieces are redrawn from the committed head, so the character stays the same. Billed per image.
"""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "scripts"))
from art_lib import SAME_STYLE, Piece, run  # noqa: E402

APP = Path(__file__).resolve().parents[2]
ANCHOR = "role_civilian"
ICON_HEAD = "apps/whos-lying/tools/art/icon.png"
# The icon's pieces redraw the committed head as described, not a new subject in its style.
ICON_SAME_STYLE = SAME_STYLE.replace("but draw the new subject described", "as described")

STYLE = (
    "Polished glossy 3D cartoon illustration for a mobile party game, in the style of modern "
    "memoji-like 3D avatars and top casual mobile game ads: soft rounded shapes, smooth gradients, "
    "a glossy highlight, warm studio lighting, rich bold colours, friendly expressive faces with big "
    "eyes. Made-up characters, not real people; no logos, no brands, no letters, no numbers, no text "
    "anywhere. Exactly one subject unless told otherwise: no second head, face or figure behind or "
    "beside it, five fingers on every hand. No frame, no circle, no badge or card shape behind it, "
    "no background scenery."
)
PORTRAIT = " Half-length portrait from the waist up, facing the viewer, centered, filling the frame."
OBJECT = " A single object or small group of objects, centered and filling the frame, readable at a small size."
# Green, teal and mint subjects are drawn on magenta so keying the background out leaves them whole;
# pink and purple ones stay on green (magenta keying would eat them).
PIECES = {
    "role_civilian": Piece("3:4", "A friendly CIVILIAN: a cheerful young woman with curly brown hair in a teal hoodie, giving a confident thumbs up with one hand, a warm open smile." + PORTRAIT, size=(384, 512), key="magenta"),
    "role_impostor": Piece("3:4", "A sly IMPOSTOR: a man wearing a black domino eye mask over his eyes, a dark charcoal trench coat with the collar turned up, a dark fedora, a mischievous sideways glance and a sneaky grin, one finger raised to his lips." + PORTRAIT, size=(384, 512), ref=ANCHOR),
    "role_journalist": Piece("3:4", "A curious JOURNALIST: a young man with round glasses and a mustard-yellow jacket, a press pass on a lanyard, holding up a small notebook and a pencil, eyebrows raised, eager to find out the secret." + PORTRAIT, size=(384, 512), ref=ANCHOR),
    "role_secret": Piece("3:4", "A sealed secret envelope: a thick cream paper envelope standing upright, closed with a big glossy red wax seal, a few golden sparkles around it." + OBJECT, size=(384, 512), ref=ANCHOR),
    "art_home": Piece("1:1", "A group of four friends huddled together looking suspicious and playful: a woman with curly hair in a teal hoodie, a man with round glasses in a mustard jacket, a woman with a long dark ponytail in a red top, and in the middle a grinning man wearing a black domino eye mask and a dark fedora. Exactly four people, each with one head. Waist up, centered.", size=(640, 640), ref=ANCHOR, key="magenta"),
    "art_debate": Piece("1:1", "Two big glossy chunky speech bubbles overlapping, one orange and one white, with three dots in the white one." + OBJECT, size=(512, 512), ref=ANCHOR),
    "art_timeup": Piece("1:1", "A shiny red twin-bell alarm clock ringing and shaking, with little motion marks around it, its hands pointing straight up." + OBJECT, size=(512, 512), ref=ANCHOR),
    "art_vote": Piece("1:1", "A glossy ballot box with a blank white card being dropped into its slot, the box in deep orange-red with a golden trim." + OBJECT, size=(512, 512), ref=ANCHOR),
    "art_expose": Piece("1:1", "A big shiny golden magnifying glass with a pair of wide cartoon eyes peeking through its lens, dramatic and curious. Nothing else inside the lens." + OBJECT, size=(512, 512), ref=ANCHOR, key="magenta"),
    "art_win_civilians": Piece("1:1", "Three cheering friends jumping with joy, arms up in victory: a woman with curly hair in a teal hoodie, a man in a blue sweater, a woman with a dark bob in a yellow top. Exactly three people. Waist up, centered.", size=(512, 512), ref=ANCHOR, key="magenta"),
    "art_win_impostors": Piece("1:1", "A triumphant sly man wearing a black domino eye mask and a dark fedora and charcoal trench coat, laughing smugly with his arms crossed, a few golden coins tumbling around him." + PORTRAIT, size=(512, 512), ref=ANCHOR),
    "art_win_journalist": Piece("1:1", "A thrilled young man with round glasses and a mustard-yellow jacket holding up a big newspaper front page with a blank headline area and blank columns (no letters), shouting with excitement." + PORTRAIT, size=(512, 512), ref=ANCHOR),
    "art_podium": Piece("1:1", "A shiny golden trophy cup with two big handles on a small three-step podium in orange, red and navy, golden sparkles and a few confetti pieces around it." + OBJECT, size=(512, 512), ref=ANCHOR),
    "art_packs_empty": Piece("1:1", "An open cardboard box with a fan of blank colourful playing cards (orange, turquoise, pink, yellow) popping out of it, a tiny sparkle on top." + OBJECT, size=(512, 512), ref=ANCHOR, key="magenta"),
    "art_rules": Piece("1:1", "An open glossy rule book with blank pages (no writing) and an orange ribbon bookmark, a small golden star above it." + OBJECT, size=(192, 192), ref=ANCHOR),
    "art_hint": Piece("1:1", "A glowing yellow light bulb with a few small light rays around it." + OBJECT, size=(192, 192), ref=ANCHOR),
    "art_drawing": Piece("1:1", "A wooden painter's palette with blobs of orange, red, yellow and blue paint and a paintbrush resting on it." + OBJECT, size=(192, 192), ref=ANCHOR),
    "mode_original": Piece("1:1", "A black domino eye mask lying on a dark fedora hat." + OBJECT, size=(192, 192), ref=ANCHOR),
    "mode_mysterious": Piece("1:1", "A glossy purple question-mark-shaped cloud of smoke curling up from a small closed wooden box." + OBJECT, size=(192, 192), ref=ANCHOR),
    "mode_chaos": Piece("1:1", "A spinning glossy tornado swirl in orange and red with a pair of dice and playing cards caught in it." + OBJECT, size=(192, 192), ref=ANCHOR),
    "pack_food": Piece("1:1", "A slice of pepperoni pizza with stretchy melted cheese next to a juicy burger." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_places": Piece("1:1", "A glossy globe of the Earth on a stand with a small red map pin stuck in it and a paper plane flying around it." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_animals": Piece("1:1", "A cute lion cub's head with a fluffy orange mane and a small leaf beside it." + OBJECT, size=(256, 256), ref=ANCHOR, key="magenta"),
    "pack_home": Piece("1:1", "A steaming coffee mug next to a cosy armchair cushion and a house key on a ring." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_jobs": Piece("1:1", "A red firefighter helmet, a white chef hat and a stethoscope arranged together." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_sports": Piece("1:1", "A basketball, a tennis racket and a gold medal on a ribbon arranged together." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_football": Piece("1:1", "A classic round football (soccer ball, white with black pentagons, not an American football) resting on an orange football boot." + OBJECT, size=(256, 256), ref=ANCHOR, key="magenta"),
    "pack_movies": Piece("1:1", "A film clapperboard (blank, no writing) with a red and white striped popcorn bucket full of popcorn." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_famous": Piece("1:1", "A shiny golden star on a short red carpet with a pair of sunglasses resting on it." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_characters": Piece("1:1", "A purple wizard hat with gold stars, a superhero cape in red and a magic wand, arranged together." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_music": Piece("1:1", "A retro silver microphone next to an orange electric guitar and two floating music notes." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_brands": Piece("1:1", "A plain unbranded sneaker in orange and white next to a plain shopping bag, with no logos at all." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_body": Piece("1:1", "A glossy red heart with a small white medical plaster on it and a stethoscope curled around it." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_school": Piece("1:1", "An orange school backpack with a pencil, a ruler and an apple beside it." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_fantasy": Piece("1:1", "A cute small purple dragon with tiny wings hugging a sparkling crystal." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_tech": Piece("1:1", "A smartphone with a blank glowing screen next to a pair of wireless earbuds and a small game controller." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_transport": Piece("1:1", "A cute red car next to a small yellow bus and a paper-plane-like white airplane above them." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_fashion": Piece("1:1", "A red dress on a hanger with a pair of sunglasses and a high-heeled shoe beside it." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_summer": Piece("1:1", "A beach scene in miniature: a striped beach umbrella over a small sand mound with a beach ball and a starfish." + OBJECT, size=(256, 256), ref=ANCHOR, key="magenta"),
    "pack_games": Piece("1:1", "A pair of red dice, a chess knight and a few blank playing cards arranged together." + OBJECT, size=(256, 256), ref=ANCHOR, key="magenta"),
    "pack_parties": Piece("1:1", "A party popper bursting confetti and streamers next to a bunch of three balloons and a wrapped gift." + OBJECT, size=(256, 256), ref=ANCHOR),
    "pack_christmas": Piece("1:1", "A small decorated Christmas tree with red and gold baubles and a star on top, next to a wrapped present with a red ribbon" + OBJECT, size=(256, 256), ref=ANCHOR),
    "icon": Piece("1:1", "App icon art for a party game about finding the liar. Redraw exactly the character of the reference image: the same sly grinning head with the black domino eye mask, the same dark brown fedora, the same face, eyes glancing sideways, one eyebrow raised. No speech bubble or anything else beside the cheek or the chin, the cheek and jaw drawn whole. The whole head and the whole hat inside the picture with a clear margin all round, nothing cut off; readable at a tiny size.", ref=ICON_HEAD, same_style=ICON_SAME_STYLE),
    "icon_bubble": Piece("1:1", "App icon art: one chunky glossy orange speech bubble, rounded, with a short tail at its lower left, a soft white glossy highlight on its upper left, three small white dots inside it. Only the speech bubble, no character." + OBJECT, ref=ICON_HEAD, same_style=ICON_SAME_STYLE, key="magenta"),
}

if __name__ == "__main__":
    sys.exit(run(APP, PIECES, __doc__, style=STYLE))
