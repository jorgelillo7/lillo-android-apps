#!/usr/bin/env python3
"""A card for each child and each friend of the game: their teams, their title and a line of theirs.

  .venv/bin/python engine/lillomon/tools/cards.py [who ...] [--game DIR] [--out DIR] [--shared]

`who` is any id of PEOPLE (none: all of them). Teams, levels, names, elements, inks and the titles of
the Jousts are read from the game's files, so a card is never behind the game; the lines (`says`, a key
of texts.gd, checked to be there still), the notes and the friends' titles are written in PEOPLE.
Writes one PNG a person, 1400 px wide and in Spanish, and two sheets with all of them, only into a new
temporary folder or DIR. --game reads another checkout's `engine/lillomon`. --shared prints no picture:
it lists each line of creatures (a creature and all it grows into) that two of the children and the
friends of the friendlies carry, whatever the set of teams, and exits 1 when there is any.
Needs Pillow.
"""
import argparse
import re
import sys
import tempfile
from collections import defaultdict
from pathlib import Path

GAME = Path(__file__).resolve().parent.parent
WIDE, SIDE, PAPER, INK, GOLD = 1400, 370, "#f3e6c4", "#262a4a", "#ffd45e"
ELEMENTS = {
    "agua": ("Agua", "#3f8fe0"), "fuego": ("Fuego", "#e2602c"), "planta": ("Planta", "#4aa04e"), "rayo": ("Rayo", "#d9a514"),
    "tierra": ("Tierra", "#a8743a"), "roca": ("Roca", "#8a7a6a"), "metal": ("Metal", "#7e88a0"), "viento": ("Viento", "#4fb0a8"),
    "oscuridad": ("Oscuridad", "#5a4680"), "luz": ("Luz", "#e0b840"), "neutral": ("Normal", "#999999"),
}
CHILDREN = ["arturo", "emma", "amaya", "ruben", "bruno", "gabriel", "adela"]
FRIENDS = ["javi", "primos", "luisin", "diego", "manu", "alberto", "pablo", "ruth", "archivero"]
OF_THE_FRIENDLIES = ["diego", "manu", "alberto", "pablo", "ruth", "archivero"]
# Last forms these two may bring although a child comes back or jousts with one of the line, or another friend has it. Never one
# of a child's first fight but for Grafitón, grown, whose first form Gabriel brings small. tests/test_maps.gd keeps the same list.
COME_BACK_TOO = {"ruth": {"miliarin", "alpargaton", "graveron"}, "archivero": {"mangaviento", "siestal", "incunablo", "grafiton"}}
# says: [key of texts.gd, the words taken from it]. rows: [heading, set of teams, id in it, size of a creature].
# art: pictures under assets/ and how many times their size they are drawn (a backdrop: its width in px).
PEOPLE = {
    "arturo": {"name": "Arturo", "says": ["justa_arturo_2", "Un héroe justa el último. Lo pone en mi capa. Por dentro."]},
    "emma": {"name": "Emma", "says": ["justa_emma_2", "Tengo un paso nuevo para cuando gano. Y otro para cuando no."]},
    "amaya": {"name": "Amaya", "says": ["justa_amaya", "He leído cómo acaban las justas. No te lo cuento."]},
    "ruben": {"name": "Rubén", "says": ["justa_ruben", "¡Mi cazuela es la más grande! No veo nada. Es buenísima."]},
    "bruno": {"name": "Bruno", "says": ["justa_bruno_2", "Aquí no se puede pausar. He preguntado."]},
    "gabriel": {"name": "Gabriel", "says": ["justa_gabriel", "El palo ya era una lanza. Solo había que decírselo."]},
    "adela": {"name": "Adela", "says": ["justa_adela", "Soy princesa y soy caballero. Las dos cosas."]},
    "javi": {"name": "Javi", "inks": ["2f8f6a", "f4d94a"], "figure": "trainers/javi", "title": "El Capitán del Partidazo",
             "says": ["javi", "Un segundo… ¡mía! …Perdona. Dime."], "rows": [["El Partidazo · pistas de Meco", "match", "partidazo", 128]],
             "notes": ["Le faltan ocho para el partido más grande", "que se ha jugado en el Corredor."], "art": [["battle/pista", 900]]},
    "primos": {"name": "Rubén\ny Fabio", "inks": ["e07a2c", "2a2630"], "faces": ["primo_ruben", "primo_fabio"], "title": "Los Primos de la Diana",
               "says": ["primo_fabio_first", "Fabio. Yo apunto. Él tiene suerte."], "rows": [["El Sello del Barrio · Vallecas", "maps", "primo_ruben", 192]],
               "notes": ["Juegan los dos contra ti, por turnos. Es la única", "forma de que no discutan a quién le toca."], "art": [["battle/bar", 900]]},
    "luisin": {"name": "Luisín", "inks": ["7a2f8a", "e2b23a"], "figure": "trainers/luisin", "title": "El Campeón de la Lillostela",
               "says": ["luisin_offer", "los míos están al nivel 60 y no saben perder."],
               "rows": [["La Última Etapa", "maps", "luisin_etapa", 128], ["En su casa", "house", "champion", 128],
                        ["En su casa, con la Lillostela ganada", "house", "champion_after", 128]]},
    "diego": {"name": "Diego", "inks": ["c9a21a", "2f5f3a"], "figure": "trainers/diego", "title": "El de los Negocios",
              "says": ["deal_taken_sistema", "No puede fallar. Lo pone en el nombre."],
              "notes": ["Tres oportunidades al día. Las tres, buenísimas.", "El Sistema Infalible, los libros escritos por una",
                        "máquina y las entradas que no quiere nadie.", "También limonada: la primera es de la casa.", "En la trastienda pone cada día un lillomon raro."],
              "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "diego", 192]],
              "art": [["objects/mesa_negocios", 6], ["objects/mesa_limonada", 6]]},
    "ruth": {"name": "Ruth", "inks": ["c8942a", "4a2f2a"], "figure": "trainers/ruth", "title": "La del Museo",
             "says": ["ruth_pide", "Sin papel no es un fósil: es una piedra."],
             "notes": ["Tiene medio fósil. El otro medio lo tiene", "el campo, en tres trozos."],
             "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "ruth", 192]], "art": [["buildings/museo_9", 2]]},
    "archivero": {"name": "Alberto\nel del Archivo", "inks": ["a4583a", "f2e6c4"], "figure": "trainers/archivero", "title": "El Guardián del Legajo",
                  "says": ["archivero", "Aquí se guarda todo. Encontrarlo ya es otro departamento."],
                  "notes": ["Funcionario A1, nivel 24. Lo que buscas", "está en su mesa. Él, de once a once y", "media, en el café."],
                  "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "archivero", 192]], "art": [["objects/mesa_archivo", 6]]},
    "manu": {"name": "Manu", "inks": ["6fb4e0", "ffffff"], "figure": "trainers/manu", "title": "El Mánager del Lillomunio",
             "says": ["manu", "Un juego de mánager entre amigos. Bueno: entre amigos y Fabio."],
             "notes": ["Ficha. Cada día te pide un lillomon, se lo", "enseñas, lo apunta y te paga el mate.",
                       "Su rival de toda la vida es Fabio, y te manda", "a espiarle la alineación a Vallecas."], "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "manu", 192]],
             "art": [["battle/barrio", 900]]},
    "alberto": {"name": "Alberto", "inks": ["2f62b8", "c8a46a"], "figure": "trainers/alberto", "title": "El del Coche Azul",
                "says": ["alberto", "El coche hizo lo que pudo."],
                "notes": ["El navegador dijo: «continúe recto». Continuó.", "Ahí sigue el coche, encima del resalto.", "Va todas las tardes a hacerle compañía."],
                "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "alberto", 192]],
                "art": [["buildings/resalto_coche_10", 2.8]]},
    "pablo": {"name": "Pablo", "inks": ["c8322c", "f2c53a"], "figure": "trainers/pablo", "title": "El Alcalde de Villanueva",
              "says": ["pablo_2", "Si preguntan por el resalto: es de Meco."],
              "notes": ["La casa, azul, blanca y roja. La camiseta, roja.", "Tiene una rotonda con una estatua sin cabeza.", "Están muy orgullosos."],
              "rows": [["El amistoso de cada día · con la Lillostela ganada", "friendly", "pablo", 192]],
              "art": [["buildings/chalet_frances_4", 3], ["buildings/victoria_3", 3]]},
}
PAIR = re.compile(r'\["(\w+)", (\d+)')


class Game:
    """What the cards need of a checkout of the game, read from its GDScript."""

    def __init__(self, home: Path):
        self.home = home
        read = lambda name: (home / name).read_text(encoding="utf-8")
        self.bestiary, self.maps, self.stage = read("game/bestiary.gd"), read("game/maps.gd"), read("story/stage.gd")
        self.texts = read("game/texts.gd").split('\n\t"en": {')[0]
        self.gang, jousts = read("game/gang.gd"), read("game/jousts.gd")
        self.friends = self.gang[self.gang.index("const FRIENDS"):self.gang.index("const STARS")]
        self.stars = self.gang[self.gang.index("const STARS"):self.gang.index("const STAR_LEVEL")]
        self.jousts = jousts[jousts.index("const KNIGHTS"):]

    def _find(self, pattern: str, text: str) -> str:
        found = re.search(pattern, text, re.S)
        if not found:
            sys.exit(f"the game has nothing like {pattern!r} any more: bring cards.py up to date")
        return found.group(1)

    def team(self, kind: str, who: str) -> list:
        """[[species, level]] of `who` in a set: maps, back (after the Lillostela), friendly, jousts, match or house."""
        if kind == "house":
            return [(s, 60) for s in re.findall(r'"(\w+)"', self._find(rf'"{who}": \[([^\]]*)\]', self.maps))]
        where = {
            "maps": (rf'\{{"id": "{who}", "at"[^\n]*?"team": (\[\[[^\n]*)', self.maps),
            "back": (rf'\n\t"{who}": (.*?)\]\]\]', self.gang),
            "friendly": (rf'\n\t"{who}": (.*?)\]\]\]', self.friends),
            "jousts": (rf'\{{"id": "{who}", .*?"team": ([^\n]*)', self.jousts),
            "match": (rf'"id": "{who}".*?"team": ([^\n]*)', self.stage),
        }[kind]
        team = self._find(*where)
        if kind in ("maps", "match"):
            depth = 0
            for i, letter in enumerate(team):
                depth += (letter == "[") - (letter == "]")
                if depth == 0:
                    team = team[:i]
                    break
        return [(species, int(level)) for species, level in PAIR.findall(team)]

    def creature(self, species: str) -> tuple:
        line = self._find(rf'\n\t"{species}": (\{{[^\n]*)', self.bestiary)
        second = re.search(r'"second": "(\w+)"', line)
        return self._find(r'"name": "([^"]+)"', line), [self._find(r'"element": "(\w+)"', line)] + ([second.group(1)] if second else [])

    def first_of(self, species: str) -> str:
        """The first form of the line `species` belongs to."""
        for before, line in re.findall(r'\n\t"(\w+)": (\{"name"[^\n]*(?:\n\t\t[^\n]*)*)', self.bestiary):
            branches = re.search(r'"branches": \{([^}]*)\}', line)
            if species in (re.findall(r': "(\w+)"', branches.group(1)) if branches else re.findall(r'"evolves": "(\w+)"', line)):
                return self.first_of(before)
        return species

    def text(self, key: str) -> str:
        return self._find(rf'"{key}": (\[[^\n]*?"\]|"[^"]*")', self.texts)

    def place(self, who: str) -> str:
        """The name of the map where `who` is first met."""
        before = self.maps[:self.maps.index(f'{{"id": "{who}", "at"')]
        return self.text("map_" + re.findall(r'\n\t"(\w+)": \{', before)[-1]).strip('"').split(" · ")[-1]

    def inks(self, who: str) -> list:
        return re.findall(r'"(\w{6})"', self._find(rf'\{{"id": "{who}".*?"inks": \[([^\]]*)\]', self.jousts))


def shared(game: Game) -> dict:
    """{first form of a line: {who: [what they carry of it, by set of teams]}} for the lines more than one carries,
    among the children and the friends who ask for a friendly."""
    who = defaultdict(lambda: defaultdict(list))
    for person in CHILDREN + OF_THE_FRIENDLIES:
        for kind in ("maps", "back", "jousts") if person in CHILDREN else ("friendly",):
            for species in dict.fromkeys(s for s, _ in game.team(kind, person)):
                if species in COME_BACK_TOO.get(person, ()):
                    continue
                who[game.first_of(species)][person].append(f"{game.creature(species)[0]} in {kind}")
        star = re.search(rf'"{person}": "(\w+)"', game.stars)
        if star:
            who[game.first_of(star.group(1))][person].append(f"{game.creature(star.group(1))[0]} to hand over")
    return {line: dict(names) for line, names in who.items() if len(names) > 1}


def drawer(game: Game):
    from PIL import Image, ImageDraw, ImageFont
    font = lambda size: ImageFont.truetype(str(game.home / "assets/fonts/Jersey15-Regular.ttf"), size)
    picture = lambda name: Image.open(game.home / "assets" / f"{name}.png").convert("RGBA")

    def fitted(d, words, size, room):
        while d.multiline_textbbox((0, 0), words, font=font(size))[2] > room:
            size -= 2
        return font(size)

    def row(im, d, team, y, size):
        left = SIDE + 30
        gap = (WIDE - 20 - left) // len(team)
        if len(team) < 6:
            gap = min(gap, int(size * 1.3))
        x = left + (WIDE - 20 - left - len(team) * gap) // 2
        words, small = (font(32), font(24)) if len(team) < 6 else (font(25), font(20))
        for species, level in team:
            a, middle = picture(f"creatures/{species}").resize((size, size), Image.NEAREST), x + gap // 2
            d.ellipse((middle - size * .36, y + size - 20, middle + size * .36, y + size + 8), fill="#d9c391")
            im.paste(a, (middle - size // 2, y), a)
            name, elements = game.creature(species)
            whole = f"{name}  Nv{level}"
            lines = [whole] if d.textlength(whole, font=words) <= gap - 6 else [name, f"Nv{level}"]
            for i, line in enumerate(lines):
                d.text((middle, y + size + 26 + 24 * i), line, font=words, fill=INK, anchor="mm")
            top = y + size + 22 + 24 * len(lines)
            widths = [d.textlength(ELEMENTS[e][0], font=small) + 14 for e in elements]
            at = middle - (sum(widths) + 5 * (len(widths) - 1)) / 2
            for e, w in zip(elements, widths):
                d.rounded_rectangle((at, top, at + w, top + 26), 7, fill=ELEMENTS[e][1])
                d.text((at + w / 2, top + 13), ELEMENTS[e][0], font=small, fill="white", anchor="mm")
                at += w + 5
            x += gap

    def person(one, high):
        """The picture of the side: a standing figure, or the faces one under the other."""
        if "faces" in one:
            faces = [picture(f"portraits/{f}").resize((320, 320), Image.LANCZOS) for f in one["faces"]]
            out = Image.new("RGBA", (320, 325 * len(faces) - 5))
            for i, f in enumerate(faces):
                out.paste(f, (0, 325 * i), f)
            return out
        a = picture(one["figure"])
        a = a.crop(a.getbbox())
        times = max(1, min(4, 350 // a.width, (high - 270) // a.height))
        return a.resize((a.width * times, a.height * times), Image.NEAREST)

    def art(name, times):
        a = picture(name)
        if name.startswith("battle/"):
            a = a.resize((times, a.height * times // a.width), Image.LANCZOS)
            return a.crop((0, int(a.height * .3), a.width, int(a.height * .3) + 520))
        a = a.crop(a.getbbox())
        return a.resize((int(a.width * times), int(a.height * times)), Image.NEAREST)

    def card(one):
        rows, notes, arts = one["rows"], one.get("notes", []), [art(*a) for a in one.get("art", [])]
        high = 30 + sum(170 + size for _, _, _, size in rows) + (66 * len(notes) + 90 if notes else 0)
        high = max(760, high + (max(a.height for a in arts) + 40 if arts else 0))
        im = Image.new("RGB", (WIDE, high + 200), INK)
        d = ImageDraw.Draw(im)
        first, second = ("#" + ink for ink in one["inks"])
        d.rectangle((0, 0, WIDE, high), fill=PAPER)
        d.rectangle((0, 0, SIDE, high), fill=first)
        d.rectangle((SIDE, 0, SIDE + 12, high), fill=second)
        a = person(one, high)
        if "figure" in one:
            d.ellipse((60, high - 120, 310, high - 70), fill=INK)
        foot = high - 95 if "figure" in one else high - 10 if len(one["faces"]) > 1 else high // 2 + 190
        im.paste(a, (SIDE // 2 - a.width // 2, foot - a.height), a)
        d.multiline_text((SIDE // 2, 125 if "\n" in one["name"] else 95), one["name"], font=fitted(d, one["name"], 96, 335), fill="white",
                         anchor="mm", align="center", stroke_width=5, stroke_fill=INK)
        y = 30
        for i, (heading, kind, who, size) in enumerate(rows):
            if i:
                d.line((SIDE + 50, y - 8, WIDE - 40, y - 8), fill="#c9b27c", width=4)
            d.text((SIDE + 50, y + 24), heading, font=font(42), fill=INK, anchor="lm")
            row(im, d, game.team(kind, who), y + 56, size)
            y += 170 + size
        for i, note in enumerate(notes):
            d.text((SIDE + 50, y + 54 + 66 * i), note, font=fitted(d, note, 42, WIDE - SIDE - 70), fill=INK, anchor="lm")
        x = (SIDE + 12 + WIDE - sum(a.width for a in arts) - 60 * (len(arts) - 1)) // 2
        for a in arts:
            im.paste(a, (x, high - 30 - a.height), a)
            x += a.width + 60
        d.rectangle((0, high, WIDE, high + 8), fill=first)
        d.rectangle((0, high + 8, WIDE, high + 14), fill=second)
        said = one["says"][1]
        for words, size, down, ink in ((one["title"], 84, 72, GOLD), (f"«{said[0].upper()}{said[1:]}»", 50, 147, "#fff6d8")):
            d.text((WIDE // 2, high + down), words, font=fitted(d, words, size, WIDE - 50), fill=ink, anchor="mm")
        return im

    def sheet(cards):
        halves = [c.resize((WIDE // 2, c.height // 2), Image.LANCZOS) for c in cards]
        down, places = [0, 0], []
        for c in halves:
            column = down.index(min(down))
            places.append((column * (WIDE // 2 + 5), down[column]))
            down[column] += c.height + 5
        out = Image.new("RGB", (WIDE + 5, max(down) - 5), INK)
        for c, at in zip(halves, places):
            out.paste(c, at)
        return out

    return card, sheet


def person_of(game: Game, who: str) -> dict:
    """PEOPLE's entry with what the game says of a child, and its line checked against the texts."""
    one = {"rows": [], **PEOPLE[who]}
    key, words = one["says"]
    if words not in game.text(key):
        sys.exit(f"{who} no longer says {words!r} in {key}: choose another line")
    if who in CHILDREN:
        one |= {"inks": game.inks(who), "figure": f"trainers/{who}", "title": game.text("joust_title_" + who).strip('"'),
                "rows": [["La primera vez · " + game.place(who), "maps", who, 192], ["Con la Lillostela ganada", "back", who, 128],
                         ["En las Justas de Hita", "jousts", who, 256]]}
    return one


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("who", nargs="*", help=" ".join(PEOPLE))
    ap.add_argument("--game", type=Path, default=GAME)
    ap.add_argument("--out", type=Path)
    ap.add_argument("--shared", action="store_true")
    args = ap.parse_args()
    unknown = [w for w in args.who if w not in PEOPLE]
    if unknown:
        ap.error(f"not in PEOPLE: {' '.join(unknown)}")
    game = Game(args.game)
    if args.shared:
        found = shared(game)
        for line, names in found.items():
            print(f"the line of {game.creature(line)[0]} · " + " · ".join(f"{PEOPLE[who]['name']}: {', '.join(what)}" for who, what in names.items()))
        return int(bool(found))
    out = args.out or Path(tempfile.mkdtemp(prefix="lillomon-cards-"))
    out.mkdir(parents=True, exist_ok=True)
    card, sheet = drawer(game)
    made = {}
    for who in args.who or PEOPLE:
        made[who] = card(person_of(game, who))
        made[who].save(out / f"{who}.png")
        print(out / f"{who}.png")
    if not args.who:
        for name, group in (("children", CHILDREN), ("friends", FRIENDS)):
            sheet([made[w] for w in group]).save(out / f"{name}.png")
            print(out / f"{name}.png")
    return 0


if __name__ == "__main__":
    sys.exit(main())
