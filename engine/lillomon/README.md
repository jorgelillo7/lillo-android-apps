# Lillomon (prototype)

A monster-taming RPG set in the Corredor del Henares; the plan is `docs/plans/monster-rpg.md`
(on the `docs/lillomon-plan-route` branch until its PR is merged). Scope: the demo closes at the
first stamp; the first full release is three stamps and 50 to 60 creatures, finished well, before
anything larger. The demo: choose a hero, pick one of three lillomon at Aunt Tere's
farm, fight the rival, catch three wild ones in Coslada, win the rematch at the station, cross to
San Fernando and beat the leader Hilaria for the Cloth Stamp. A closing screen then asks for
feedback, and both towns stay open.

Commands and the demo's checks are in [OPERATIONS.md](OPERATIONS.md), the look in
[DESIGN.md](DESIGN.md), the versions in [release-notes.md](release-notes.md) and the behaviour in
`openspec/specs/lillomon/`. On Google Play in open testing (anyone with the link): its `play/` module holds the whole listing (texts, graphics and
release notes), and `scripts/engine-release.sh engine/lillomon --track beta` uploads a version from the Mac.

```bash
scripts/engine-test.sh engine/lillomon
scripts/engine-shot.sh engine/lillomon /tmp/a.png 2 -- --fresh --lang=es --at=granja,11,9
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk
```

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
