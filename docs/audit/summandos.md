# summandos audit

The review's open work for summandos ("Sumandos"); this file is deleted when phase 2 lands.
Paths are under `engine/summandos/` unless given in full.

## Bugs

No blocker or should-fix. Checked and clean: the best choices still win all 100 levels with three
stars and above the floor when the run is stepped at 1/30, 1/60 and 1/120 s (the game steps it by
the frame's delta, the generator at 1/30); progress, the endless record and the daily record keep
what their specs say.

- **B1, nit, worth it (one line).** `main.gd:200-202`, `:216-217`: `_next_boss()` reads
  `ui.level_map.next_to_play()`, whose level count is whatever the last `show_levels` left (30 at
  start-up, `main.gd:76`), and `_open_levels` asks for the boss before `show_levels` sets the new
  rank's count. Probed: with Legend's 10 levels won and Legend the saved rank, start-up counts to
  30, `next_to_play()` is 11 and the menu's corner shows the level-15 look (a Necromancer, colour 3,
  6 m) instead of level 10's dragon. Going from Legend's map (count 10) to a Captain at level 23
  caps the count at 10, so Captain's map shows the level-10 boss until the menu is shown again. Fix:
  set `level_map.count = SummandosLevel.level_count(difficulty)` in `_next_boss()`.
- **B2, nit, worth it.** `view/ui.gd:53-54`, `:175`: How to play has 10 sections
  (`game/texts.gd:17-28`, `:72-82`) and `HELP_ICONS` 9, so the Daily level section is the only one
  without an icon. Fix: draw an `icon-daily` piece with `tools/art/illustrations.py` (billed) or
  reuse an existing one.
- **B3, nit, owner decision.** `main.gd:93-95`: in an endless run, the pause card's "Again"
  (`view/ui.gd:960`) restarts the run at level 1, while the run spec says the card starts "the
  level again"; the record is already saved, so nothing is lost but the run. The same card's
  "Levels" button goes to the menu in endless and daily runs (`main.gd:192-194`). Fix: decide
  whether Again in endless retries the level or the run, say it in the run spec, and label the
  second button "Menu" when it leads there.
- **B4, nit, worth low.** `main.gd:330-335` moves `target_x` on `InputEventScreenDrag` and on
  `InputEventMouseMotion` while dragging. `project.godot` keeps Godot's default
  `emulate_mouse_from_touch`, so a phone drag arrives as both (`view/ui.gd:465` relies on that for
  taps) and steers about twice the 1.4 factor, while a mouse on the desktop steers half as fast as
  a phone. Not measured on a phone; the steering was tuned there, so a fix must keep its feel.
  Fix: ignore emulated motion (`event.device == InputEvent.DEVICE_ID_EMULATION`) and double the
  factor.
- **B5, nit, worth it.** Dead code: `SummandosLevel.first()` (`game/level.gd:92-112`) is called
  only by tests (`tests/test_run.gd:73`, `tests/test_levels.gd:197`); the texts `stress` and
  `progress` (`game/texts.gd:9`, `:57`, `:64`, `:112`) are never shown. Fix: delete the texts; keep
  `first()` as a test fixture under `tests/` or delete it with its requirement.
- **B6, nit, worth low.** `main.gd:153-155` fills the menu's daily button once, so a menu left open
  past midnight still shows yesterday's stars while its tap starts today's level (`main.gd:257-260`).
  Fix: refresh the daily line on `NOTIFICATION_APPLICATION_RESUMED` and when the day changes.
- **B7, nit, owner decision.** `game/level.gd:37`, `:165`: endless depth stops growing at level 30
  (`1.0 + 30 × 0.05 = 2.5`) and boss size at level 45 (`:268`), while the How to play card
  (`game/texts.gd:26`, `:81`) and both store descriptions say every endless level is harder. README
  and specs now say "up to the 30th". Fix: either raise `ENDLESS_MAX_D` (and re-check the winnable
  test past 60) or reword the help card and listing with the next release.

## Reuse/moves

From `docs/audit/crosscut.md`, the items that touch summandos:

- **D1, should-fix (low), worth it before a fourth game.** `play/build.gradle.kts` is one of three
  near-identical engine Play modules. Fix: the `jorgelillo.engine.play` convention plugin.
- **Engine smoke-test start block, nit, worth it with the next game.** `tools/smoke_test.sh:21-35`
  and `:65-68` repeat the export, boot wait, `wm size`, `at()`, clean install, rotation lock,
  logcat and Godot-error count of the other two games. Fix: `engine_smoke_start` and
  `godot_errors` in `scripts/smoke_lib.sh`.
- **Engine `generate_icon.py`, nit, worth it with the next game.** `tools/generate_icon.py`
  differs from minigolf's in the docstring and five constants. Fix: `write_engine_icon(...)` in
  `scripts/icon_lib.py`.
- **`chord()`, nit, worth it.** `tools/generate_sounds.py:16` is identical to minigolf's. Fix: move
  it into `engine/core/tools/lillo_sfx.py`.
- **Engine script bugs that reach summandos's releases** (crosscut "Bugs"): `engine-release.sh`
  does not check `engine/core` for uncommitted edits nor `HEAD == origin/master`; a missing slim
  template silently exports the full engine; a failed tag push reads as a warning;
  `LilloSettings.write` overwrites an unreadable `settings.cfg`. The last one matters most here:
  that one file holds every rank's stars, the endless and daily records and the tutorial flag
  (`game/progress.gd`, `game/tutorial.gd`), so a save cut short by a kill can cost a player all
  their progress.

Not in crosscut, found here (all nit):

- **Command-line options and sounds.** `main.gd:53-69` (the `--key=` loop) and `:134-142`
  (`_sounds`, `_music`) follow the same pattern as minigolf's `main.gd`. Worth it with the next
  game: `LilloArgs.value(name)` and `LilloAudio.load_effects(names)` in core.
- **Settings texts.** The 13 sound, music, vibration, night, About, privacy and close strings in
  `game/texts.gd` repeat minigolf's in both languages. Worth it: `LilloTexts.common(language)` in
  core, merged into each game's dictionary.
- **Sky and fog.** The `WorldEnvironment` with a procedural sky, fog and sun in `view/world.gd`
  `_build()` is close to minigolf's `_sky()`. Worth low.
- **Store capture frame.** `tools/capture_store_screenshots.sh:11-30` (the device and locale loops)
  matches minigolf's. Worth low: a shared `engine_capture_lib.sh`.
- **Blender fetches.** `tools/blender/boss.py:54-66` and `props.py` each download a pinned archive
  and check its SHA-256, as league-cards' `football_pack.py` does. Worth low: one fetch helper.
- **2D art driver.** `tools/art/illustrations.py:113-162` keeps its own `draw()` and `main()`
  instead of `scripts/art_lib.py`'s runner. Worth low (crosscut asks it only of whos-lying).
- **What summandos has that core could take when a second game needs it:**
  `SummandosLevelsAhead` (`game/levels_ahead.gd`, a worker-thread cache of generated levels),
  `SummandosModels.present()` (`view/models.gd:62-71`, a model whose committed `.import` file is
  there without the bought model counts as missing) and `SummandosPortraits` (`view/portraits.gd`,
  a model rendered once into a cached picture). No other game needs them today, so they stay.

## Specs and tests

Already corrected in the specs: the run spec says how the run is stepped and calls
`SummandosLevel.first()` what it is (a hand-made level only the tests play); every capability's
"Verified by" lists all the test files its scenarios name; the bosses spec caps "each bigger" at the
ninth boss and "none alike" at the endless run's first 36; the boss-extent scenario says what its
test compares (top and half-width within 6 %); the endless scenarios name the levels the test
plays and say the run stops getting harder at level 30. New tests, pure pins:
`test_endless_bosses_grow_to_a_cap_and_do_not_repeat_for_36_bosses`,
`test_a_lost_level_does_not_open_the_next`, `test_english_and_spanish_carry_the_same_words` and
`test_another_language_gets_english` (with a new "Every word is in English and Spanish"
requirement).

For phase 2:

- **S1, nit, worth it.** The endless record on the result card ("levels cleared · record", "New
  record") is worked out in `main.gd:301-313`; `test_an_endless_run_saves_its_record_at_every_level_won`
  tests only `SummandosProgress`. Fix: move the card's line into a static helper and test it.
- **S2, nit, worth it.** Seen by users with no test: the Endless button dimmed with its hint and
  the toast on tap (`main.gd:162-167`, `view/ui.gd:672-674`), the daily button's "new today" and
  "today n/3 · n days" line (`view/ui.gd:667-668`), the gate buzz (short for a gain, longer for a
  loss, `main.gd:413`). Fix: small pure helpers for the texts, tested; the buzz lengths as
  constants pinned by a test.
- **S3, nit, worth it.** "Taking a gate is felt" says the count runs "in under half a second";
  `test_the_count_runs_up_to_the_new_number_and_flashes_gain_or_loss` never reads
  `COUNT_UP_SECONDS`. Fix: assert it is below 0.5.
- **S4, nit, worth it.** The Legend scenario says "a two-step sum on both sides of every row";
  `test_expert_is_ten_levels_of_two_step_sums_with_a_pause_at_every_gate` checks only that the
  operand is written as a puzzle. Fix: check the puzzle has two operations, or evaluate core's
  `check` expression.
- **S5, nit, worth it.** "Every gate text fits its gate" covers the 100 rank levels only, not the
  daily and endless levels. Fix: add a sample of each to `test_every_gate_text_fits_its_gate`.
- **S6, nit, worth it (one line).** `tests/test_tutorial.gd:21` compares an int with a float
  (`mini(...) * 1.5`) and GUT warns on every run. Fix: `float(mini(left, right)) * 1.5`.
- **S7, should-fix (low), worth it with B3.** Pausing has no GUT test (the spec's GAP note) and the
  smoke test checks only that a paused run stands still; Again and Levels from the pause card are
  not checked anywhere. Fix: a test of `main.gd`'s routing with the tree's pause left alone
  (signals on a `SummandosUi` stub), or extend the smoke test.

## Docs left

Already corrected: README (the tools list now has `art/`, `blender/` and `engine-profile.py`; the
endless run's difficulty; the test list), OPERATIONS (which options `main.gd`'s header lists),
DESIGN (Settings, not the menu, holds night mode, squad colour and About; three corner icons, not
two; far signs grow 1.9 times upright; the hit and crunch throttles; the Expert example's numbers
were the wrong way round; the bosses' size cap).

Left for phase 2, because they are comments in code or store texts that ride a release:

- `tools/smoke_test.sh:41` says the swipe takes level 1's "+17 beats ÷2". Recruit level 1 now opens
  on `+19 | ×2` with 8 soldiers, and the swipe to the right takes ×2, the worse gate; the test does
  not depend on winning. Fix the comment (or swipe left to take +19).
- `main.gd:2-8` header omits `--settings` and `--help-card`.
- `game/run.gd:5` names only the mage and the Necromancer as ranged; the dragon throws fireballs too.
- `view/portraits.gd:2` says the game draws the monster's face without models; it draws nothing
  (`_render` returns at `:38` and the picture stays empty).
- How to play (`game/texts.gd:26`, `:81`) and both store descriptions say each endless level is
  harder (B7).

## Factory evidence

Summandos was the first engine game, so its `project.godot` and `export_presets.cfg` are the ones
the engine-game skill tells a new game to copy. From the factory: `engine/core/addons/lillo_core` (gates and puzzles, crowds and the pose
baker, the level map, About, info card, swatch picker, secret taps, audio with vibration, settings,
safe area, theme, model stage, backdrop, capture); the slim engine (`scripts/engine-template.sh`
with `engine-profile.py`); `scripts/engine-export.sh`, `engine-release.sh`, `engine-shot.sh`,
`engine-test.sh`, `engine-assets.sh`, `engine_icon_preview.py`, `glb_add_animations.py`; the store
graphics (`scripts/store_assets.py`), the icon canvas (`scripts/icon_lib.py`) and the synth
(`engine/core/tools/lillo_sfx.py`); the Release workflow for promotion and listing.

Hand-made that a factory should provide: the `play/` Gradle module (D1); the smoke test's start
and error-count blocks; the command-line option loop and the effect loading in `main.gd`; the
settings texts; the store capture loop; the Blender archive fetch; the 2D art driver. The game's
own rules, drawing and balance (the level generator, the run, the world and its camera) are
rightly the game's.
