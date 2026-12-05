# minigolf audit

The review's open work for minigolf ("¿Hoyo en uno?" / "Putt Dash"); this file is deleted when phase 2 lands.
Paths are under `engine/minigolf/` unless given in full. Line numbers refer to master at `ada2a0ef` (1.2 merged,
not yet released). Every finding was read from the code and, where it says so, probed headless on the Mac;
none was run on a phone.

## Bugs

No blocker. Checked and clean:
- **The share-code decoder** (`game/share_code.gd:72-149`). It checks every field after the checksum. Tests
  check that a code with any one bad field, or cut at any byte, is refused even with a checksum recomputed to
  pass; the empty-name, name-length, hole-count and ghost-count cases are also caught by later checks, so they do
  not pin their own check.
- **Ghost bounds.** 3,456 full-power flights were played: from each tee and three cells of every hole, 16
  directions, plain, mirrored and icy. Every ghost stays inside the 20 m margin.
- **Twist schedule.** Its 256-try fallback (`game/twist.gd:71`) is never reached: across 3,000 blocks no draw
  needed more than try 22.
- **Untrusted days never reach the twist schedule.** A code's day is checked against today and yesterday
  (`game/progress.gd:215`) before `of_day` is called (`:221`). A code dated far in the future therefore cannot
  make `_block` draw millions of blocks.
- **App Link filter.** It matches `/g/` with its slash (`addons/minigolf_android/android_export.gd:35`).
- **The `/g/` page** writes names with `textContent`.
- **Unlock counts never fall:** `tidy()` erases only `table_` and `daily_` keys.

- **B1, should-fix, worth yes.** `main.gd:591-593` keeps the official code without reading it back. `encode`
  clamps a hole's ticks to 65535 and strokes to 255 (`game/share_code.gd:48-49`), but `decode` refuses more
  than ten minutes or 99 strokes (`:135`). The clock keeps running while the player is idle on a hole,
  and Godot keeps the screen on. So a daily hole left for ten minutes gives an official code the game
  cannot read (the probe's `read()` returned `{}`). After that:
  - "Send to the group" does nothing (`main.gd:644-646`).
  - The player's own row is missing from the table (`game/progress.gd:244-245`).
  - The menu shows no time (`main.gd:269-271`).
  - Every later round that day is practice, so the day cannot be shared at all.
  - A course hole over ten minutes sent as a challenge (`main.gd:678`) is refused by every friend's game.

  Fix: clamp to `MAX_TICKS` and `MAX_STROKES` in `encode`, so the game's own codes (rounds and challenges)
  always read back, and add a test that a run over ten minutes reads back.
- **B2, should-fix (low), worth yes.** A link opened while a hole is being played throws the round away. The
  sequence is `main.gd:894-896` → `_check_link` → `_take_codes` (`:696-714`) → `_show_table()` or
  `_start_challenge()`, and both call `_stop()`. A player in the middle of today's round who switches to the
  chat and taps a friend's challenge, or a result that joins the table, comes back to the challenge card or the
  table: the round is abandoned and cannot be resumed, so the holes already played are lost. A refused day code
  only shows a toast (`:712-713`). Fix: while
  `playing` or `counting`, keep the link's codes and act on them when the hole or round ends; or, for day
  codes, receive them and only toast.
- **B3, should-fix (low), worth yes.** `today` and `twist` are fixed when the game starts (`main.gd:53-55`;
  gamer review item 19). A game kept in the background overnight:
  - offers yesterday's round and twist;
  - codes a round finished after midnight under yesterday;
  - refuses a friend's code of the real day as "from another day" (`game/progress.gd:215`, compared with the
    stale `today`).

  `stats()` meanwhile reads the live day (`game/progress.gd:158`). Fix: recompute both in `_show_menu` and on
  `NOTIFICATION_APPLICATION_RESUMED` when no hole is being played (a game left in the foreground past midnight
  with the screen on never resumes), and redraw the menu if it is showing.
- **B4, nit, worth yes.** An unlock earned in a daily round that is never finished is never announced.
  - The stats are taken at the start (`main.gd:343`). Bests are recorded hole by hole on plain and night days
    (`:558-559`), but the unlocks are compared only in `_finish_round` (`:600-601`).
  - After backing out of the round, the item is unlocked without a card and without `locker_news`.
  - The next round takes a fresh "before", so the item is never announced.

  Fix: compare after each daily hole, or keep the round's "before" until the next menu and compare there.
- **B5, nit, worth low.** Only the first item unlocked gets a card (`main.gd:788`). The others only light the
  dot. One hole can cross two goals, for example the 12th medal (dots) and the 9th gold (comet). Fix: queue
  the cards.
- **B6, nit, worth low.** `decode` accepts a challenge that carries a twist (`game/share_code.gd:118-120`). Its
  ghost is checked on the twisted hole (`:131`), but the challenge is played on the plain hole (`main.gd:244`,
  `:721`). A mirrored challenge was accepted in the probe. Only a hand-made code does this. Fix: refuse
  `kind == KIND_CHALLENGE and twist != NONE`.
- **B7, nit, worth low.** A ghost of 0 samples decodes (`game/ghost.gd:62-85`; probe). It is drawn at the
  world origin for two seconds (`view/ball_view.gd:406-407` with `game/ghost.gd:22-25`). The game always
  records at least one sample, so only a hand-made code has none. Fix: refuse `count == 0`.
- **B8, nit, worth yes.** `clean_name` (`game/share_code.gd:176-184`) keeps U+202E (right-to-left override),
  U+200B and C1 controls such as U+0085 (probe); the slim engine keeps `text_server_adv`, so bidi controls apply.
  On the table row and over the ghost the name has a label of its own, so an override reverses only the name.
  Where the name sits inside a longer string, it can flip the text after it: `challenge_vs` ("You %s · %s %s",
  the friend's time follows), the `received` toast, `challenge_intro` and the challenge headings. Nothing was
  seen rendered. Fix: also drop U+0080-U+009F, U+200B-U+200F, U+202A-U+202E, U+2066-U+2069
  and U+FEFF.
- **B9, nit, worth low.** A ghost keeps at most 1,200 samples, which is two minutes (`game/ghost.gd:11-19`).
  On a longer hole the friend's ghost stops part-way, then disappears, and the sample at the cup
  (`main.gd:457`) is dropped. Fix: thin the samples when the limit is reached, or accept it and say so in
  the race spec.
- **B10, nit, worth yes.** Text under 24 px on three cards:
  - The hole result's medal times are 20 px (`view/ui.gd:518-519`).
  - How to play's body is 22 px (`engine/core/addons/lillo_core/ui/info_card.gd:37`, shared with
    summandos).
  - The About card (core `LilloAbout`, opened at `view/ui.gd:1159`): version, story and note 22 px, credit
    headings 22 px, licence 20 px (`engine/core/addons/lillo_core/ui/about.gd:36`, `:39`, `:47`, `:51`, `:56`),
    privacy link 21 px (`:100`); shared by every engine game.

  DESIGN.md and the 1.2 release-notes row state where the 24 px floor holds. Fix: 24 px for all three; the
  core changes also reach the other engine games.
- **B11, nit, decided by the owner: a tie keeps "Reply".** The challenge card offers "Reply" on a tie
  (`view/ui.gd:581`, `mine <= theirs`), while the race spec says "only after a win". Fix in phase 2: the spec
  says "after a win or a tie", with a scenario and a test of the tie card; the code stays.
- **B12, nit, worth low.** `LilloSettings.read` loads and parses the whole `settings.cfg` on every call
  (`engine/core/addons/lillo_core/save/settings.gd:9-13`).
  - **Hot spots:** `_show_aim_line` reads `aim` on every frame of a drag (`main.gd:857-858`), and `stats()` makes
    about 22 reads; `profile()` calls it, and so does `_world_rules()` on every hole.
  - **Measured on the Mac:** with an 8-friend table for two days (7.6 KB), one read takes 0.14 ms and one
    `stats()` 3 ms. With 200 rows (189 KB), 2.6 ms and 54 ms.
  - The table has no row cap (`game/progress.gd:224`), but rows are per friend, so a group's table stays
    small.

  Fix: read `aim` once per drag.
- **B13, nit, decided by the owner: only bronze or better counts.** The cosmetics' "Medals on n holes" and "A medal on every hole of …" count
  every finished hole: `stats()` counts `stars > 0` (`game/progress.gd:146-147`), and a finish slower than
  bronze earns one star (`game/score.gd:33-36`). The hole result shows no medal for such a finish
  (`view/ui.gd:544`, `named and medal != NONE`). So the locker can read "Medals on 3 holes (3/3)" after three results that showed no
  medal. `tests/test_cosmetics.gd` earns its medals at the bronze time, so no test covers a slower finish.
  Fix in phase 2: count only holes with a medal (`MinigolfScore.medal(...) != NONE`) for the "medals" and
  "cup" rules and their progress, with a test of a finish slower than bronze; course unlocking keeps counting
  finished holes, as its spec says.
- **Shared bug from crosscut that matters here:** `LilloSettings.write` overwrites an unreadable
  `settings.cfg`. That one file holds the bests, the official run, both days' tables, the streak and every
  cosmetic.

**Nice to have, from the expert-gamer review of 1.2 (phase 2).** Each item was checked against the tree:
- **Open:**
  - The "New!" card opens in the same frame as the round result and covers the time (`main.gd:597-601`). Show
    it after a beat or the first tap.
  - The menu's twist chip is drawn with a button's box: lip and shadow (`view/ui.gd:673`, `LilloTheme.box`).
    So it reads as tappable. Make a tap open the round card, or give the chip a flat box.
  - Pass and play's "Today's round" plays today's holes plain on a twist day, and the card does not say so
    (`main.gd:361-369`, `view/ui.gd:1062`).
  - `--round-result` (`main.gd:622-630`) builds a plain day world behind a night result. This matters only
    for store captures.
  - Play-test ice by hand on sierra-1 ("Pista de hielo") and the rail-less coast-2 ("La pasarela") before the
    first icy day, 16 Dec (day 20803, pinned).
  - Check with the friends that every gold time is humanly reachable, since the "Gold" flag needs 18 golds.
  - How to play's body at 22 px comes from the core `LilloInfoCard`, shared with summandos (B10).
- **Not re-checked (needs a shot):**
  - In the locker held sideways, the hint line touches "Back". The column's separation is 8
    (`view/ui.gd:874`, `:908-909`).
  - The small-cup card's tag nearly fills its chip upright.
- **Done or not reproducible:**
  - The locker row in Settings carries the dot (`view/ui.gd:1132-1133`).
  - The menu's "7.8 s" decimal point: every time is formatted with `texts.language` (`view/ui.gd:226`, and
    every other `MinigolfScore.time` call). Not reproducible from the code. Close it unless a Spanish shot
    shows it again.
  - The 1.1 refusal: the Play notes tell the group to update.
  - Days played starting at 0: noted in `release-notes.md`.
  - Today fixed at start: B3.

## Reuse / moves

From `docs/audit/crosscut.md`, the items that touch minigolf:

- **D1, should-fix (low), worth it before a fourth game.** `play/build.gradle.kts` is one of three near-identical
  engine Play modules. Fix: the `jorgelillo.engine.play` convention plugin.
- **Engine smoke-test start block, nit, worth it with the next game.** `tools/smoke_test.sh:20-39` and
  `:66-68` (export, boot wait, `wm size`, `px`/`at`, clean install, rotation lock, logcat, launch, Godot-error
  count). Fix: `engine_smoke_start` and `godot_errors` in `scripts/smoke_lib.sh`.
- **Engine `generate_icon.py`, nit, worth it with the next game.** It differs from summandos's only in
  constants. Fix: `write_engine_icon(...)` in `scripts/icon_lib.py`.
- **`chord()`, nit, worth it.** It is identical in `tools/generate_sounds.py` and summandos's. Fix: move it
  into `engine/core/tools/lillo_sfx.py`.
- **Dead core API.** `LilloAndroid.share_image` (`engine/core/addons/lillo_core/platform/android.gd:54-69`) has
  no caller. Minigolf is the only user of `LilloAndroid`, and it uses `new_link` and `share_text` only. Fix:
  delete it and its test line.
- **Engine script bugs that reach minigolf's releases** (crosscut "Bugs"):
  - `engine-release.sh` checks neither `engine/core` for uncommitted edits nor that HEAD is `origin/master`.
  - A missing slim template silently exports the full engine.
  - A failed tag push reads as a warning.
  - `LilloSettings.write` overwrites an unreadable save. This one matters most here, since that file holds
    everything the player has.

Not in crosscut (all nit):

- **Same as summandos's audit**, with its ratings:
  - worth it with the next game: the `--key=` option loop (`main.gd:73-82`); `_sounds` and `_music`
    (`:218-226`), for `LilloArgs` and `LilloAudio.load_effects` in core;
  - worth it: the 13 settings strings in both languages in `game/texts.gd`, for `LilloTexts.common`;
  - worth low: the sky, fog and sun in `view/world.gd` (`_sky`); the store capture loop in
    `tools/capture_store_screenshots.sh`; the 2D art driver in `tools/art/illustrations.py`.
- **`MinigolfDaily.today()`** (`game/daily.gd:23-24`) only wraps `LilloDaily.today()`, and `game/progress.gd:158`
  already calls the core directly. Worth low: call `LilloDaily.today()` everywhere.
- **What minigolf has that core should take when a second game shares results by link.** `PENDING.md` already
  names the first two.
  - The code envelope: prefix, inflated size, FNV-1a, deflate and URL-safe base64, plus `find_codes` and
    `clean_name`, in `game/share_code.gd:30-56`, `:73-87`, `:161-215`. Target: `LilloShareCode`.
  - The App Link export plugin, `addons/minigolf_android/android_export.gd`, with the scheme and hosts as
    parameters.
  - `MinigolfGhost`, a delta-coded path.

  No other game needs them today, so they stay.
- `engine-profile.py` is per game by design (crosscut "Left as they are").

## Specs and tests

For phase 2:

- **S1, should-fix (low), worth yes.** No test checks two spec rules, because both live in `main.gd`
  `_hole_done` (`:543-569`):
  - "a twisted round sets no course best": `test_a_twisted_time_never_stands_as_a_course_best` checks only
    `counts_for_bests`, and the gate itself is at `:558`;
  - "a challenge never changes the courses' progress" (`:550-553`).

  Fix: move what each mode records into a static helper on `MinigolfProgress` and test it.
- **S2, nit, worth yes.** "A challenge is sent on a twisted day **THEN** it carries no twist": the test
  builds the code by hand (`tests/test_twist.gd:216-227`), while the game's `_send_challenge`
  (`main.gd:678-679`) is untested. Fix: a static `challenge_run(last_run, profile, day)` and a test.
- **S3, nit, worth yes (one line).** `tests/test_hud.gd:25` never frees its `LilloAudio`, which leaves 4 orphans
  on every run. Fix: `autofree` it, as `tests/test_screens.gd` does.
- **S4, nit, worth yes.** Links: the scenario checks only the off-Android path, and "acted on once, again when tapped
  again" (`engine/core/addons/lillo_core/platform/android.gd:28-35`) is checked by hand. The comment at
  `engine/core/tests/test_android.gd:2` says `tools/smoke_test.sh` covers it, but minigolf's smoke test opens
  no link. Fix: an `am start -d https://jorgelillo7.github.io/g/#<code>` step in the smoke test, cold and warm.
- **S5, nit, worth low.** The twisted-holes scenario lists bumpers, movers and props as flipped.
  `test_a_mirrored_hole_is_the_same_hole_flipped` checks only cells, wall count, tee and cup. Fix: assert the
  mirrored positions of bumpers, movers and props too.
- **S6, nit, worth low.** Pass and play "ties in turn order" has no assertion (`tests/test_party.gd`).
- **S7, nit, worth yes with B10.** No test holds the 24 px floor that DESIGN.md states (B10). Fix: walk every card's labels in
  `test_screens.gd`.
- **S8, should-fix with B1, worth yes.** A run over ten minutes reads back once `encode` clamps.
- **S9, nit, worth low.** Building the same screen twice in one frame logs a script error: `_set_screen` frees
  the old card (`view/ui.gd:121-126`) while its deferred `fit` (`:160-167`) is still queued ("Cannot call
  method 'get_combined_minimum_size' on a null value"). Two `show_table` calls in one frame trigger it; no path
  in the game does that. A test that builds
  screens back to back must wait a frame, or `fit` could check that `child` is still valid.
- **S10, nit, worth yes (with B11).** The tie card: a test that it offers "Reply", and the race spec's
  sentence and scenario say "after a win or a tie".
- **S11, nit, worth yes (with B13).** A test that a finish slower than bronze counts towards no "medals" or
  "cup" rule.

## Docs left

- **Store listing, en-US and es-ES `full-description.txt`.** The "Send to the group" line says it "copies a message …
  paste it in the chat". Since 1.1 it opens the share sheet. The listing also names no challenge, twist or
  cosmetic. Fix: rewrite these lines with the 1.2 listing, published with the release.
- **`main.gd:3-11` header** lists the options but omits `--twist`, `--round-intro`, `--locker`, `--unlocked`,
  `--challenge`, `--challenge-play`, `--challenge-result`, `--lost`, `--menu` and `--no-name`. OPERATIONS
  lists most of them.
- **`engine/core/tests/test_android.gd:2`**: S4.
- **`docs/plans/minigolf.md:420-421`** names `tools/hole_board.py` and `tools/medals.gd`. Neither was written:
  `tools/solve.gd` finds the reference runs and medal times. Line 513 puts `LilloShareCode` in the core, but it
  is still `MinigolfShareCode` (`PENDING.md`).

## Factory evidence

**From the factory:**
- `engine/core/addons/lillo_core`:
  - daily clock and settings;
  - `LilloAndroid` for links and the share sheet;
  - theme, icon buttons, info card, About, safe area, audio with vibration, Fx and confetti, burst;
  - `LilloUnlockRow` and `LilloRibbonTrail`, both added for 1.2;
  - `LilloColours` for the palette tests;
  - `LilloCapture`.
- The slim engine: `scripts/engine-template.sh` with `engine-profile.py`.
- `scripts/engine-export.sh`, `engine-release.sh`, `engine-shot.sh` (with `--progress`), `engine-test.sh`,
  `godot.sh` and `engine_icon_preview.py`.
- The store graphics (`scripts/store_assets.py`), the icon canvas (`scripts/icon_lib.py`) and the synth
  (`engine/core/tools/lillo_sfx.py`).
- The Release workflow for promotion and listing.
- The `/g/` page and `assetlinks.json` in the site repo.

**Hand-made that a factory should provide:**
- the `play/` Gradle module (D1);
- the smoke test's start and error-count blocks;
- the option loop and effect loading in `main.gd`;
- the settings texts;
- the store capture loop;
- the App Link manifest plugin (a second linked game would copy `addons/minigolf_android`);
- the share-code envelope.

**Rightly the game's own:** the hole format, the ball simulation and its solver, the twists, the cosmetics'
rules, the world, the camera and the race rules.

## Not read in detail

Read in full: `game/` (all but `hole.gd`, `palette.gd`, `demo.gd`, `shot.gd`), `main.gd`, the parts of `view/ui.gd`
cited above, `view/ball_view.gd`'s ghosts, `sim/ball_sim.gd`'s step, cup and fall, the Android addon and core
`android.gd`, and the tests of the race spec (`test_share_code`, `test_progress`, `test_twist`, `test_texts`,
`test_party`, the start of `test_cosmetics`, `test_hud`, the names in `test_sim`). Not read in detail:
`game/hole.gd` (data parsing and walls), `game/palette.gd` against DESIGN's hex table, `view/world.gd`,
`view/camera_rig.gd`, most of `view/ui.gd`, and `test_camera`, `test_holes`, `test_shot`, `test_score`,
`test_palette`, `test_world` beyond their names (check_specs resolves every one). The two layout
nice-to-haves need a shot.

## Probes

A scratch script was run headless on the Mac and not kept. It found:
- an own code with a hole over 36,000 ticks, or with 100 strokes, reads as `{}` (B1);
- a 0-sample ghost decodes (B7);
- a mirrored challenge decodes (B6);
- `clean_name` keeps U+202E, U+200B and U+0085 (B8);
- the twist draw needs at most try 22 in 3,000 blocks;
- `LilloSettings.read` and `stats()` timings, with 8 and 200 table rows (B12);
- 3,456 full-power flights, none outside the ghost bounds; `test_full_power_shots_from_every_tee_still_decode`
  pins the tee flights.
