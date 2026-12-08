# Lillomon (prototype)

A monster-taming RPG set in the Corredor del Henares; the plan is `docs/plans/monster-rpg.md`.
This beta covers the opening: choose a hero, pick one of four lillomon at Aunt Charo's farm, fight
the rival, then walk four areas of Coslada with wild fights in the tall grass.

Not registered for release: no `play/` module, smoke test, engine profile or specs yet.

```bash
scripts/engine-test.sh engine/lillomon
scripts/engine-shot.sh engine/lillomon /tmp/a.png 2 -- --fresh --lang=es --at=granja,11,9
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk
```

Options after `--` are listed at the top of `main.gd`. Tiles, actors and the icon are drawn by
`tools/generate_*.py`; creatures and portraits come from `tools/art/` (Gemini, billed).

## Art

- The meadow, woods, water and the walking figure are cut from "Zelda-like tilesets and sprites" by
  ArMM1998 (CC0; source and checksum in `tools/art/pack/README.md`). `tools/generate_tiles.py`
  adds the town's ground, fences and street furniture in the same palette, and
  `tools/generate_actors.py` recolours the figure into each person.
- Creatures, portraits, buildings, battle backdrops and the title picture are drawn by Gemini with
  the scripts in `tools/art/` (billed per image) and cut to the pixel grid.
- Sounds and music are synthesised by `tools/generate_sounds.py`; the tunes are our own.
