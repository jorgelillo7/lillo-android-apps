# league-cards audit

The review's open work for league-cards ("¿Quién llora esta jornada?", El Gran Llorón 3.0); this
file is deleted when phase 2 lands. Paths are under `engine/league-cards/` unless given in full.

## Bugs

- **B1 — should-fix, worth yes.** The Android back gesture does nothing on any screen.
  `project.godot:7` sets `config/quit_on_go_back=false` and `penalties.gd` has no
  `NOTIFICATION_WM_GO_BACK_REQUEST` handler, unlike Summandos (`engine/summandos/main.gd:359`) and
  minigolf (`engine/minigolf/main.gd:788`). Back on the home does not leave the app. There is no way
  out of a shootout or a pack except finishing it or killing the app. Fix: a `_notification` that
  steps back one screen (the home quits; a shootout asks before it is abandoned).
- **B2 — should-fix (low), worth yes.** Each screen reads `_wide()` once, when it is built
  (`penalties.gd:171`, `:263`, `:318`, `:368`, `:392`). Only the shootout's hand follows `resized`
  (`:103`), and the orientation is sensor (`project.godot`, `orientation=6`). If the phone turns on the
  home, picker, bracket, team or pack, the screen keeps the other orientation's layout until the
  next screen is built. Not reproduced on a device. Fix: rebuild the current screen on `resized`.
- **B3 — nit, worth yes.** The look spec promises that the two teams of a match look apart for every
  kind of colour vision. Its test (`tests/test_palette.gd:29`) checks `Palette.kits()`, which 3.0
  never calls. On the pitch, `penalties.gd:150` dresses the shooter in the home kit (ManuPodcast in
  the away tone), and the keeper wears `_kit_colours(kit, true)` (`view/arena_view.gd:626`). A probe
  over every pair found shooter and keeper shirts below `MIN_DIFFERENCE` (19): LlorosFabio against
  ManuPodcast's keeper 3.7, pabloChanchus against ManuPodcast 7.2, ManuPodcast against excelLucen
  7.7, ManuPodcast against LlorosFabio 9.7. They stand at opposite ends of the frame, so it rarely
  matters in play, but the test is green over code that is not drawn. Fix: test the pair actually
  drawn, tune the keeper tone, and drop `Palette.kits()` (B9).
- **B4 — nit, worth low.** When a shootout is still level after `SUDDEN_MAX` sudden-death rounds,
  `over()` ends it with `winner() == -1` (`game/shootout.gd:90`). In two-player mode `_finish`
  (`penalties.gd:947-948`) then crowns player 2 with confetti; in the tournament the draw counts as
  a loss. A probe of 3000 random shootouts ended one this way. Fix: keep sudden death going, or
  call the draw on screen.
- **B5 — nit, worth low.** `penalties.gd:500-503` tags any pack card the player already owns "SUBE A
  NIVEL n", with n capped at 3. The tag shows even when the card is already at level 3, or boosted
  to 4 or 5 by training (`game/cup.gd:24`). Keeping it then says "ya estaba al máximo" and the pick is
  wasted. `Cup.offer` does not leave out maxed cards (once in 2700 offers in a probe). Fix: tag it
  "AL MÁXIMO", or leave maxed cards out of the pack.
- **B6 — nit, worth low.** "Cambiar mánager" during a tournament changes `p.seat` but not `run.seat`
  (`penalties.gd:201`). The home then says "Juegas con X" (`:208`) while CONTINUAR TORNEO plays as
  the old manager. Fix: offer the change only with no run, or say the run keeps its manager.
- **B7 — nit, worth low.** In two-player mode the audio trick (`game/shootout.gd:158`, AI keeper only)
  and the pillo trick (`penalties.gd:783`, `mode == CUP` only) do nothing. Both are printed on the
  cards, and the store listing names the audio. Fix: in two-player mode show the pillo's lean to the
  shooter and tell the keeper about the audio, or say on the card that these are against the AI.
- **B8 — nit, worth yes.** 3.0 has no sound switch, no version and no About screen. `LilloAudio` keeps a
  switch in `LilloSettings` that nothing toggles. 2.0.1 had a sound switch on the home and 2.0.2
  showed the version (`release-notes.md`). Summandos and minigolf use the core `LilloAbout`. Fix: a
  small row on the home with sound and About (`LilloAbout`, crediting Kenney and Quaternius).
- **B9 — nit, worth yes.** Dead 2.x code is still in the tree; README now says so. Fix: delete it,
  with the tests that cover only it.
  - `game/catalog.gd`: all but `MANAGERS`, `GUEST` and `GUEST_INFO`, read by `pen_progress.gd:73`
    and `tests/test_palette.gd:17`. The only other reads are the type constants (`C.DEF` and the
    rest) and `C.RALLY_HEAL`, all from the dead arena code below and `Palette.TYPE`.
  - `view/arena_view.gd`: the arena half has no caller outside the file. That is `show_squads` (:510),
    `replay` (:772) and `portrait` (:1022), and what only they reach: `_row_x`, `_drop_in`, `_unit`,
    `_figure`, `_type_tag`, `_crown`, `_head_top`, `cheer`, `_damage_number`, `_shake`,
    `_slow_motion`, `_rally`, `_ability_text`, `_team_share`, `_set_bar`, `_hit`, `_shoot`, `_fall`,
    `_get_up`, `UI_SHORT`, `squad_root`, `nodes` and `shares`, and the `momentum` and `callout`
    signals.
  - Keep `_kit` (:617), `_kit_colours` (:626) and `_play` (:738): `view/penalty_view.gd` and
    `penalties.gd` use them, and they sit inside the same line range.
  - `Palette.TYPE`, `kits()` and `star_cap()`, with their tests
    `test_type_colours_stay_apart_for_everyone`, `test_a_stars_cap_stands_out_on_every_kit` and
    `test_both_teams_of_any_duel_look_apart_for_everyone`.
  - `view/ui.gd`'s `badge()`, called only by `_type_tag`.
  - `pen_texts.gd`: `WIN_LINES` and `share()`. `shootout.gd`: `summary()`. No caller.
  - The `"cheer"` sound emitted by `view/penalty_view.gd:230`, which no loaded effect matches
    (`penalties.gd:130`), so nothing plays.
  - The `clausulazo` (the post), `buy` and `fusion` (the pack) sounds are still used. Only the 2.x
    words in `tools/generate_sounds.py`'s docstring are stale.
  - The art `assets/art/coin.png`, `heart.png`, `heart-lost.png`, `trophy.png` and `keyart.png`:
    nothing in the game loads them. `badge-*.png` goes too once `badge()` goes, but
    `tools/art/ui_art.py:110` uses `badge-fwd.png` as the style reference for the stat icons, so
    move that one into `tools/art/` first.
- **B10 — nit, worth low.** Card faces draw reading text under the documented floor of 21 units
  (`view/ui.gd:15-16`). `_card_face` uses 15-17 (`penalties.gd:1008`, `:1017`, `:1019`),
  `_hand_card` 14-16 (`:1055`, `:1060`), and `_option_face` 16 (`:493`, `:496`). DESIGN's type
  table lists none of these sizes. OPERATIONS asks for a look at the cards at full size before each
  upload. Fix: either raise them or add a "card faces" row to the table as a deliberate exception.

## Reuse / moves

From `docs/audit/crosscut.md`:

- **D1 — should-fix (low), worth yes before the fourth game.** `play/build.gradle.kts` is the same
  36 lines as Summandos' and minigolf's. Fix: the `jorgelillo.engine.play` convention plugin.
- **Engine smoke-test start block — nit, worth yes with the next game.** `tools/smoke_test.sh:22-46`
  and `:87-90` repeat the export, boot wait, `wm size`, `px`/`py`/`at`, clean install, rotation lock
  and Godot-error count. Fix: `engine_smoke_start` and `godot_errors` in `scripts/smoke_lib.sh`.
- **Engine icon generators — nit, worth yes with the next game.** `tools/art/icon_from_art.py`
  re-implements part of `scripts/icon_lib.py`. Fix: `write_engine_icon(...)`.
- **Crosscut B1, B2, B3, B4, B8 and the silent full-engine export all touch this game.**
  - B1: the untracked `apps/league-cards/` leftover wins over this folder in `project_dir.sh`.
  - B2 and B3: `engine-release.sh` misses uncommitted `engine/core` edits and swallows a failed tag
    push.
  - B4: `keyPassword` is never read.
  - B8: an unreadable `settings.cfg` loses the saved run and cups (`penalties.gd:60`, `:137`).
  - The silent full-engine export: this game has an `engine-profile.py`.

App-specific, not in crosscut:

- **Back handling — nit, worth yes with B1.** Each of the three games now writes its own
  `NOTIFICATION_WM_GO_BACK_REQUEST` ladder, or none. Fix: a small core helper (a stack of "back"
  callables) that all three use.
- **`_sounds()` loader — nit, worth low.** `penalties.gd:128-132` is the same five lines as
  Summandos' and minigolf's `main.gd`. Fix: `LilloAudio.load_effects(names)` in core.
- **Core fonts preloaded by path — nit, worth low.** `view/ui.gd:7-8` and `view/arena_view.gd:10`
  name `res://addons/lillo_core/fonts/...` directly. Fix: constants on a core class, so a font
  change stays inside core.
- **Core pieces used only by this game** (`LilloSkin` with `ui/skins`, `LilloStatChart`,
  `LilloFx.squishy`, `LilloPoseBaker.bake_node`): they stay in core, as `engine/README.md` asks of
  anything a second game would want. No action.

## Specs and tests

Already corrected: the cards spec gains "A trick does what its card says", with five new tests in
`tests/test_penalties.gd`. They cover todo o nada, the gafe, the audio, lo ve clarísimo and the
adivino; before, no trick but the reglamento and info had a scenario.

For phase 2:

- **`tests/test_core_link.gd` tests the wrong class.** It is a copy of Summandos' and calls
  `LilloGate`, which league-cards never uses. The link check passes, but it says nothing about the
  core pieces this game needs. Fix: assert on `LilloStatChart` or `LilloSkin`, which only this game
  uses, or drop the file, since every other test already loads core classes through the link.
- **`test_a_dive_to_the_wrong_side_lets_any_shot_on_target_in` (`tests/test_penalties.gd:21`) proves
  one kick.** It loops 20 times over the same seed (7), so all 20 kicks are the same, and it asserts
  nothing when that kick misses. Fix: vary the seed and both sides, and count goals.
- **The look spec's "any two seats meet" scenario** names a test of dead code (B3). It goes with B3's
  fix. Its other two names, `test_type_colours_stay_apart_for_everyone` and
  `test_a_stars_cap_stands_out_on_every_kit`, pin 2.x features 3.0 does not draw (B9).
- **The footballer scenario says "the rest play once".** The test checks only `fall`. Fix: assert
  `LOOP_NONE` for every clip outside `Models.LOOPS`.
- **Behaviour users see, with no spec or test:**
  - Restoring the saved run turns JSON floats back into ints (`penalties.gd:71-75`). A probe showed
    a float round trip changes the pack drawn. Fix: move it into `Cup.restore(dict)`, with a test.
  - The 2.x manager carries over (`penalties.gd:63-67`).
  - The cups won counter.
  - Giving up ends the run.
  - The two-player curtain flow. Only the smoke test covers it.
- **The cup spec's "nothing SHALL carry over to the next tournament"** has no assertion. Fix: a test
  that a run started after a champion has only the youth team and the legend.

## Docs left

Already corrected:
- **README:** the 2.x code is not all in git history; `game/catalog.gd` and half of
  `view/arena_view.gd` are still in the tree.
- **DESIGN:**
  - The rival no longer switches to an away kit through `Palette.kits()`. What is drawn is the home
    kit, ManuPodcast in the away tone, and the keeper in the other tone.
  - The dark tone's use is now stated: the fill behind white text.
  - The kick clip is keyed in `tools/blender/clips.py`, not in `view/models.gd`.
  - The quiet buttons are not one tone: the pairs use `UI.PANEL` lightened, the lone back and out
    buttons `Palette.SECONDARY`, and the team screen's VOLVER the brand orange.
- **OPERATIONS:** the store capture also writes `store/raw-tablet/`.

Left: DESIGN's type table, see B10. Checked and true:
- **README:** 24 cards in four rarities, 7 legends, the pack of three, and the layout.
- **OPERATIONS:**
  - Every script and flag exists. `engine-shot.sh` also takes `--tablet-portrait`, which its usage
    line omits.
  - `pen_balance.gd` gives 50 % at the first try in the quarter-finals, as stated.
  - The profile is identical to Summandos'.
- **The smoke test's steps**, as OPERATIONS describes them.
- **release-notes.md:** row 19 matches `export_presets.cfg` (code 19, 3.0).
- **Both store listings:**
  - Every feature they name exists.
  - "No connection" matches `permissions/internet=false`.
  - The English listing says the game is in Spanish.

## Factory evidence

From the factory:
- **Core (`engine/core/addons/lillo_core`, linked):**
  - Theme and type: `LilloTheme`, `LilloSkin`, the fonts.
  - Pieces: `LilloStatChart`, `LilloFx` (pop-in, squishy, toast, confetti), `LilloSafeArea`,
    `LilloCapture` (off-screen store shots), `LilloAudio`, `LilloSettings` (the save),
    `LilloColours` (the colour-vision and contrast checks), `LilloMaterials`,
    `LilloAnimatedCrowd`, `LilloPoseBaker`, `LilloFigure`.
- **Shared scripts:** `godot.sh`, `engine-test.sh` (GUT), `engine-shot.sh`, `engine-export.sh` with
  the slim template, `engine_profile_check.py`, `engine-release.sh`, `smoke_lib.sh`,
  `store_assets.py`, `gemini_image.py`, `lillo_sfx.py`.
- **Play listing and promotion:** the Release workflow and Gradle Play Publisher.

Hand-written that a factory should provide:
- The Play module's build file (D1).
- The smoke test's start and end.
- The icon pipeline.
- The back-button ladder.
- The sound loader.
- An About/sound row: the other two games have one, this one forgot it (B8).
- The JSON save restore with float-to-int fixes: a typed save helper in core (`LilloSettings.read_json`
  with a schema of int keys) would remove it from every game.
- The Blender pipeline (`tools/blender/`, nine scripts) is this game's own. `football_pack.py`
  fetches a pinned archive of free models, as Summandos' Blender scripts do. A shared fetch helper
  in `scripts/` is worth it only if a third game needs one.

## Probes

Run once as a throwaway GUT test in the worktree, not committed:

- **B3.** For every ordered pair of seats, the shooter's shirt (`penalties.gd` `_kit`) was compared
  with the keeper's (`_kit_colours(_kit(b), true)[0]`) by `LilloColours.worst_difference`. Pairs
  under 19: LlorosFabio against ManuPodcast 3.7, pabloChanchus against ManuPodcast 7.2, ManuPodcast
  against excelLucen 7.7, ManuPodcast against LlorosFabio 9.7, ManuPodcast against lillogafe 9.9,
  ManuPodcast against rubenTodoONada 10.3, excelLucen against ManuPodcast 10.7, ManuPodcast against
  pabloChanchus 14.2, LlorosFabio against El Invitado 16.3.
- **B4.** 3000 shootouts were played to the end, with El Ariete against El Candado on both sides,
  random aims and random dives. 1556 went to sudden death, and one ended level at the limit
  (`winner() == -1`).
- **B5.** 300 runs as Nostrajavi, keeping the first option of each pack. One of 2700 options
  offered was a card the player already held at level 3 or more.
- **Save restore.** For `Cup.start("ruben", 12345)`, `Cup.offer` gave `ariete, cohete, tanque`.
  After a `JSON.stringify` / `JSON.parse_string` round trip without the int fix it gave `ariete,
  pulpo, entreno_tiro`.
- **The wrong-side test.** Seed 7's kick at (0.7, 0.4) against a dive left is a goal, so the 20
  identical iterations each assert once.
- **Balance.** `tools/pen_balance.gd` printed a first-try win rate of 50 % in the quarter-finals,
  35 % in the semi-final and 31 % in the final, and 8.7 matches per cup.
