# Lillomon

A monster-taming RPG set in the Corredor del Henares; the plan is `docs/plans/monster-rpg.md`.
Scope: the whole Way of Stamps, with 122 creatures, all drawn: nine stamps, a fair at night and the Last
Stage at the invented Casa de los Sellos, where the story ends, and after it three legendaries to
win over and the six Antiguos at Luisín's house, fought for a cup; the road east is designed in
`docs/plans/lillomon-stamps-4-9.md` and not built. The road: choose a hero, pick one of three
lillomon at Aunt Tere's farm, fight the rival, catch three wild ones in Coslada, win the rematch at
the station, cross to San Fernando and beat Hilaria for the Cloth Stamp; go down the Vega and the
olive grove to Mejorada and cross the crypt under the scrap cathedral to Sole's Scrap Stamp; cross
the iron bridge to Torrejón and beat Máximo in Parque Europa for the Model Stamp; go north through
El Avalón up to Paracuellos and beat Amparo in the control room for the Cliff Stamp and a bike, then
ride down the cliff and over the Viveros bridge home; ride the lane from Torrejón to Alcalá de
Henares and beat Fulgencio in the cloister of the Old College for the Cloister Stamp and a lantern,
which lights the galleries under the Roman ruins; come out of them on the hills, cross the white
gullies up to Los Santos de la Humosa and beat Casimiro the plasterer for the Gypsum Stamp and a
rod; go down to the hermitage, cross its bridge and walk the drove road, the halt and the long
plain to Meco, and beat Candela the baker for the Loaf Stamp and a boat; take it down the Jarama
from Mejorada to the lagoon of Rivas and beat Reme, who counts its birds, for the Reed Stamp and a
pair of shears; cut the brush west of the cliffs into Vallecas and, in a bar on its avenue, beat the
two who keep the Neighbourhood Stamp between them and have a dartboard to prove it; take the metro
to a lake, cross a fair shut for the night to its watchman, ride the cable car down to a square
fenced off for works and climb the Casa de los Sellos through six fights in a row, the last of
them with Luisín under the clock, for the Lillostela. A closing screen then asks for feedback,
and everything walked stays open. Five special trainers in the first towns and a sixth in Meco
fight at a leader's grade and can wait (`docs/plans/lillomon-gang.md`).

Commands and the demo's checks are in [OPERATIONS.md](OPERATIONS.md), the look in
[DESIGN.md](DESIGN.md), the versions in [release-notes.md](release-notes.md) and the behaviour in
`openspec/specs/lillomon/`. On Google Play in open testing (anyone with the link): its `play/` module holds the whole listing (texts, graphics and
release notes), and `scripts/engine-release.sh engine/lillomon --track beta` uploads a version from the Mac.

```bash
scripts/engine-test.sh engine/lillomon
scripts/engine-shot.sh engine/lillomon /tmp/a.png 2 -- --fresh --lang=es --at=granja,11,9
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk
```

The rules are in `game/`, the screens in `view/`, and the game's one node is scripted by a chain of
files, each extending the one before: `story/stage.gd` (state, talk, travel), `fights.gd`, `road.gd`,
`legends.gd`, `deals.gd`, `big_match.gd`, `ways.gd`, `encounters.gd` (what a word and a step lead
to), then `staging.gd` (the game set up from the command line) and `main.gd` (start, title, input).
A file calls what is in the files before it, never after.

Options after `--` are listed at the top of `main.gd`. Tiles, actors and the icon are drawn by
`tools/generate_*.py`; creatures and portraits come from `tools/art/` (Gemini, billed).

## Art

- Every word on screen is set in Jersey 15 by The Soft Type Project Authors (SIL Open Font
  License 1.1, `assets/fonts/OFL.txt`, from the Google Fonts repository); the demo's closing
  screen credits it and the licence ships in the package.
- The ground, the woods, the water and everything standing on a map are our own, on one grain of
  32 pixels a tile: `tools/generate_tiles.py` draws the ground and the small things by code, and
  `tools/art/buildings.py` the buildings and furniture with Gemini, each from its block-in in
  `tools/generate_buildings.py`. No bought or downloaded tile
  pack is used.
- The people are our own: `tools/art/people.py` draws each walking sheet with Gemini from the
  person's entry in `tools/generate_actors.py` (build, skin, hair, clothes). A map's `actor` names
  the sheet of whoever stands there (`assets/actors/`).
- Creatures, portraits, trainers' figures, battle backdrops, the title picture and the mascot's close-up on the icon are drawn by Gemini with
  the scripts in `tools/art/` (billed per image) and cut to the pixel grid.
- Sounds and music are synthesised by `tools/generate_sounds.py`; the tunes are our own.
