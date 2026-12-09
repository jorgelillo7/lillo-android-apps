"""Creature sprites drawn by Gemini and snapped to a real 64x64 pixel grid, into assets/creatures/.

  .venv/bin/python engine/lillomon/tools/art/creatures.py [name...]   (no names: all; from the repo root)
Billed per image. The first creature (ciguin) is the style reference of the others.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "creatures"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
STYLE = ("Pixel art sprite of an original creature for a 16-bit handheld monster-collecting RPG, battle front "
  "view, three-quarter pose facing left-front, whole body in frame and centred with empty margin around it. "
  "Chunky readable silhouette, large head, big expressive eyes with one white highlight, dark one-pixel outline "
  "in a deep navy (not black), flat colours with two shading steps, light from the upper left, a limited "
  "palette of about 12 colours, crisp square pixels on a 64 by 64 grid, no anti-aliasing, no gradients, no "
  "text, no ground shadow, no background scenery, a single creature. An original design: it must not resemble "
  "any character from an existing game, film or series. ")
CREATURES = {
  "ciguin":   ("A baby white stork chick, round and fluffy, oversized orange-red beak and long thin red legs it has not grown into, a tuft of down on its head, tiny black-tipped wings held out for balance, curious look. Wind element.", "green"),
  "cigona":   ("A young white stork standing on one leg, long red beak, black flight feathers, a scarf of wind-blown twigs round its neck from nest building, proud look. Wind element. Middle stage of the same family as the reference chick.", "green"),
  "campanaria": ("A large majestic white stork with broad black-edged wings half open, a small bronze church bell hanging from its neck on a rope, clearly a bell with a clapper, a nest of twigs on its back, long red beak clacking, calm powerful look. Wind element. Final stage of the same family.", "green"),
  "cangrillo": ("A small river crayfish, olive-brown shell with a pale blue belly, two stubby pincers raised, long whiskers, round friendly eyes on short stalks, a droplet of water on its head. River element.", "green"),
  "pinzarro": ("A sturdy river crayfish standing upright on its tail, olive-brown and river-blue armour plates, one pincer much bigger than the other like a boxing glove, reeds stuck in its shell, cocky look. River element.", "green"),
  "acequion": ("A big armoured crayfish built like an old stone watermill, a dark navy outline all round it: shell of mossy river stones, a small wooden waterwheel turning on its back with water pouring from it, two heavy pincers, steady look. River element.", "green"),
  "chivasco": ("A baby goat kid, warm tan and grey coat with a dark navy outline all round, two tiny horn buds that are bright glowing orange embers with a yellow core, clearly on fire, a wisp of smoke from them, stubby tail lit like a match head, playful jumping pose. Fire element.", "blue"),
  "cabrasa":  ("A young mountain goat, charcoal-grey coat with cream legs, curved horns glowing orange like hot coals at the tips, a short beard of flame, hooves leaving sparks, bold look. Fire element.", "blue"),
  "hornazo":  ("A powerful billy goat built like a brick kiln, a dark navy outline all round it: body of warm red brick and soot, great spiralling horns white-hot at the tips, a fire glowing inside its chest through a small arched kiln door, smoke from its back. Fire element.", "blue"),
  "cardillo": ("A baby hedgehog whose spines are soft green thistle leaves, a single purple thistle flower bud on top of its head, pink nose, tiny feet, shy smile. Plant element.", "blue"),
  "erizal":   ("A hedgehog rolled half open, its back a dense crown of green thistle spines with three purple thistle flowers in bloom, cream belly, cheeky look. Plant element.", "blue"),
  "cardonal": ("A big hedgehog standing on its hind legs, its back a tall thicket of silver-green thistles and dry golden esparto grass, large purple thistle blooms like a mane, strong forearms, a small bee circling it. Plant element.", "blue"),
  "liebarro": ("A young hare made of wet brown river mud with a dark navy outline all round it, long ears that droop and drip like mud, a pale clay belly, big back feet caked in dried cracked earth, a twig stuck behind one ear, alert twitchy look. Mud element.", "green"),
  "chispin":  ("A plump little house sparrow, brown and cream feathers puffed up by static, its tail feathers and crest ending in small bright yellow sparks, tiny lightning-shaped markings on its cheeks, perched pose, cheeky look. Electric element.", "green"),
  "lagarroca": ("A small wall lizard whose back is a row of flat grey river stones like roof slates, sandy belly, long curled tail ending in a round pebble, splayed toes, sunbathing lazy look. Stone element.", "green"),
  "lucerna":  ("A chubby firefly beetle with a dark navy outline all round it, dark teal shell, a round belly that is a warm glowing yellow lantern, two short feelers ending in small lights, tiny clear wings, gentle sleepy look. Light element.", "blue"),
  "nocturcio": ("A small bat hanging the right way up with wings folded like a dark violet cape, large pointed ears, big round amber eyes, one tiny fang, a wisp of grey mist round its feet, shy mischievous look. Shadow element.", "green"),
  "latacol":  ("A snail whose shell is a dented old tin can lying on its side, silver-grey metal with a strip of red paint and a ring pull, soft pale grey body, two eye stalks, slow stubborn look. Metal element.", "green"),
}

def snap(src: Path, dst: Path, grid=64, colours=16, scale=6):
    """Crop to the subject, fit it on a grid x grid canvas, cut the palette, save 1x and a big preview."""
    im = Image.open(src).convert("RGBA")
    box = im.getbbox() or (0, 0, *im.size)
    im = im.crop(box)
    side = max(im.size)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.paste(im, ((side - im.width) // 2, side - im.height))
    small = sq.resize((grid - 4, grid - 4), Image.LANCZOS)
    alpha = small.getchannel("A").point(lambda a: 255 if a > 110 else 0)
    rgb = small.convert("RGB").quantize(colours, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    out = Image.new("RGBA", (grid, grid), (0, 0, 0, 0))
    cut = Image.merge("RGBA", (*rgb.split(), alpha))
    out.paste(cut, (2, 4))
    out.save(dst)

def key_blue(path: Path):
    """Turns a flat pure-blue background into alpha, flood-filled from the corners so blue inside the subject stays."""
    from PIL import ImageDraw
    im = Image.open(path).convert("RGBA")
    px = im.load()
    def is_bg(p): return p[2] > 150 and p[0] < 110 and p[1] < 130
    mask = Image.new("L", im.size, 0)
    mp = mask.load()
    stack = [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]
    while stack:
        x, y = stack.pop()
        if 0 <= x < im.width and 0 <= y < im.height and not mp[x, y] and is_bg(px[x, y]):
            mp[x, y] = 255
            stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for y in range(im.height):
        for x in range(im.width):
            if mp[x, y]:
                px[x, y] = (0, 0, 0, 0)
    im.save(path)

def main(names):
    RAW.mkdir(exist_ok=True)
    ref = RAW / "raw_ciguin.png"
    if not ref.exists() and (OUT / "ciguin.png").exists():
        # The finished chick, enlarged on white, stands in for its lost raw picture.
        chick = Image.open(OUT / "ciguin.png").convert("RGBA").resize((768, 768), Image.NEAREST)
        sheet = Image.new("RGB", chick.size, "white")
        sheet.paste(chick, (0, 0), chick)
        sheet.save(ref)
    for name in names or CREATURES:
        text, key = CREATURES[name]
        raw = RAW / f"raw_{name}.png"
        if key == "blue":
            cmd = [sys.executable, "scripts/gemini_image.py", str(raw), STYLE + text + " The background is one flat solid pure blue (#0000FF), edge to edge, nothing else on it.", "--aspect", "1:1"]
        else:
            cmd = [sys.executable, "scripts/gemini_image.py", str(raw), STYLE + text, "--transparent", "--key", key, "--aspect", "1:1"]
        if name != "ciguin" and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[3] += " Match the reference image's pixel size, outline colour, shading and palette handling exactly; the reference shows the style only, draw the creature described."
        subprocess.run(cmd, check=True)
        if key == "blue":
            key_blue(raw)
        snap(raw, OUT / f"{name}.png")
        print("made", name)

if __name__ == "__main__":
    main(sys.argv[1:])
