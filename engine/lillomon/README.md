# Lillomon

A creature-collecting RPG in pixel art, set in the Corredor del Henares, the towns east of Madrid.
Pick one of three lillomon at a farm in Coslada and walk the Way of Stamps: nine towns, a stamp to
win in each, and a Last Stage where the story ends. In Spanish and English, with no ads, no
purchases, no account and no connection.

<p align="center">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="Title screen">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="Walking through a town">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="180" alt="A fight against a trainer">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/05.png" width="180" alt="A wild lillomon">
</p>

**Status: a beta in open testing on Google Play.** Anyone can join from the
[store page](https://play.google.com/store/apps/details?id=com.jorgelillo.lillomon); there is no
production release yet.

## What is in it

- **The whole story**, from the first choice to the ending, and things to do after it: a board of
  trials, three legendaries to win over, stronger rematches.
- **147 creatures**, all drawn, that grow and change form, and a bestiary that one game can
  complete: a page never met shows a shape and a clue of where to look.
- **Turn-based fights**: ten elements, techniques that spend breath, a rest that brings it back, and
  a temperament that counts too. Three difficulties.
- **Four masters** along the way: beat one and they teach a creature of yours one technique it would
  never learn alone, to change whenever you like.
- **The Pachanga**, after the ending: eight friends on a beach under construction, one creature each,
  no healing in between, winner stays on.
- **A map that follows the real towns**, with a minimap. Stamps bring a bike, a lantern, a fishing
  rod, a boat and shears, and each opens more road.
- **La Subterránea**, a side trip under San Fernando: a place left half tiled, with creatures of its
  own and something kept in their den.
- Upright or sideways, with on-screen buttons, a controller or a keyboard. Three saved games.

## Run it

From the repo root:

```bash
scripts/godot.sh --path engine/lillomon                          # open in the Godot editor and press play
scripts/engine-test.sh engine/lillomon                           # tests
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk   # an APK for a phone
```

Everything else (screenshots, balance, store graphics, releases) is in [OPERATIONS.md](OPERATIONS.md).
The look is in [DESIGN.md](DESIGN.md), the versions in [release-notes.md](release-notes.md), the
behaviour in [openspec/specs/lillomon/](../../openspec/specs/lillomon/) and the plans in
[docs/README.md](../../docs/README.md#plans).

## Structure

```
game/        the rules, no nodes: creatures, techniques, fights, maps, trials, texts, the saved game
story/       what happens: a chain of scripts, each extending the one before (below)
view/        the drawing: the world, the fight, the dialogue, the menus, the controls
staging.gd   sets a game up from the command line, for screenshots (staging.tscn; not in the package);
             its header lists the options after `--`
main.gd      start, title and input
assets/      sprites, portraits, backdrops, sounds, the font
tools/       generators of the art and the sounds, the balance bots, the bot that plays the game, store captures, smoke test
tests/       GUT tests
play/        the Google Play listing and the release notes
```

The game's one node is scripted by a chain: `story/stage.gd` (state, talk, travel), `fights.gd`,
`dojos.gd`, `road.gd`, `legends.gd`, `deals.gd`, `big_match.gd`, `ways.gd`, `trials.gd`, `jousts.gd`,
`pachanga.gd`, `encounters.gd` (what a word and a step lead to), then `main.gd`. A file calls what is in the files before
it, never after.

## Art

- Every word on screen is set in Jersey 15 by The Soft Type Project Authors (SIL Open Font
  License 1.1, `assets/fonts/OFL.txt`, from the Google Fonts repository); the closing
  screen credits it and the licence ships in the package.
- The ground, the woods, the water and everything standing on a map are our own, on one grain of
  32 pixels a tile: `tools/generate_tiles.py` and the other `tools/generate_*.py` draw the ground, the
  small things and some places by code, and `tools/art/buildings.py` the buildings and furniture with
  Gemini, each from its block-in in `tools/generate_buildings.py`. No bought or downloaded tile pack
  is used.
- The people are our own: `tools/art/people.py` draws each walking sheet with Gemini from the
  person's entry in `tools/generate_actors.py` (build, skin, hair, clothes). A map's `actor` names
  the sheet of whoever stands there (`assets/actors/`).
- Creatures, portraits, trainers' figures, battle backdrops, the title picture and the mascot's
  close-up on the icon are drawn by Gemini with the scripts in `tools/art/` (billed per image) and
  cut to the pixel grid; `tools/art/by_code.py` then corrects a few creatures.
- Sounds and music are synthesised by `tools/generate_sounds.py`; the tunes are our own.
