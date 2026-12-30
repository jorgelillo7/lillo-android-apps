# Lillomon

A creature-collecting RPG in pixel art, set in the Corredor del Henares, the towns east of Madrid. Pick one
of three lillomon at a farm in Coslada and walk the Way of Stamps: nine towns, a stamp to win in each, and
a Last Stage where the story ends. In Spanish and English, with no ads, no purchases, no account and no
connection.

<p align="center">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="240" alt="Walking through a town">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="240" alt="A fight against a trainer">
</p>

**In open testing on Google Play**: anyone can join from the
[store page](https://play.google.com/store/apps/details?id=com.jorgelillo.lillomon). No production release yet.

- 147 creatures that grow and change form, and a bestiary one game can complete.
- Turn-based fights: ten elements, breath, temperaments, three difficulties.
- Maps that follow the real towns; each stamp opens more road.
- After the ending: trials, three legendaries, jousts, a beach tournament.
- Upright or sideways, by touch, controller or keyboard. Three saved games.

## Run it

From the repo root:

```bash
scripts/godot.sh --path engine/lillomon                          # open in the Godot editor and press play
scripts/engine-test.sh engine/lillomon                           # tests
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk   # an APK for a phone
```

## How it is laid out

`game/` holds the rules and the data, with no nodes; `view/` draws; `story/` makes things happen with both.

```mermaid
flowchart TD
  story["story/ + main.gd: what happens"] --> view["view/: world, fight, menus"]
  story --> game["game/: creatures, fights, maps, texts, save"]
  view --> game
  view --> core["lillo_core"]
  game --> core
  story --> core
```

The game's one node is a chain of scripts, each extending the one before, so a file calls only what is in
the files above it:

```mermaid
flowchart TD
  a["stage.gd: state, talk, travel"] --> b["fights.gd, dojos.gd"]
  b --> c["road.gd, legends.gd, deals.gd, big_match.gd, ways.gd"]
  c --> d["trials.gd, jousts.gd, pachanga.gd"]
  d --> e["encounters.gd: what a word and a step lead to"]
  e --> f["main.gd: start, title, input"]
  f --> g["staging.gd: any place from the command line, not in the package"]
```

`assets/` is what it loads, `tools/` what makes the art and the sounds and measures the balance, `tests/` the
GUT tests, `play/` the store listing.

## Art

Everything is our own. The ground and the small things are drawn by code (`tools/generate_*.py`);
people, creatures, buildings and backdrops by Gemini with the scripts in `tools/art/`, cut to one pixel grid;
the music and sounds are synthesised. The one borrowed piece is the typeface, Jersey 15 (SIL Open Font
License 1.1, `assets/fonts/OFL.txt`), credited on the closing screen.

## Where next

- Screenshots, balance, maps, releases: [OPERATIONS.md](OPERATIONS.md)
- The look: [DESIGN.md](DESIGN.md) · the versions: [release-notes.md](release-notes.md)
- The behaviour: [openspec/specs/lillomon/](../../openspec/specs/lillomon/) · the plans: [docs/README.md](../../docs/README.md#plans)
