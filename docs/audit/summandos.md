# summandos audit

The review's open work for summandos ("Sumandos"); this file is deleted when phase 2 lands.
Paths are under `engine/summandos/` unless given in full.

## Bugs

- **B1, nit, worth it (one line).** `main.gd:200-202`, `:216-217`: `_next_boss()` reads
  `ui.level_map.next_to_play()`, whose page count is whatever the last `show_levels` left (30 at
  start-up, `main.gd:76`). `_open_levels` asks for the boss before `show_levels` sets the new
  rank's count. Probed: with Legend's 10 levels won and Legend the saved rank, start-up counts to
  30, `next_to_play()` is 11 and the menu's corner shows the level-15 look (a Necromancer, colour 3,
  6 m) instead of the dragon of level 10. Going from Legend's map (count 10) to a Captain at level 23
  caps the count at 10 and shows the level-10 boss on Captain's map until the next refresh. Fix: set
  `level_map.count = SummandosLevel.level_count(difficulty)` inside `_next_boss()` (or before it).
