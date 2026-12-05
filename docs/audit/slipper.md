# slipper audit

The review's open work for slipper ("¿Te pilla la chancla?"); this file is deleted when phase 2 lands.
Paths are under `apps/slipper/app/src/main/kotlin/com/jorgelillo/slipper/` (app) or
`apps/slipper/domain/src/main/kotlin/com/jorgelillo/slipper/domain/` (domain) unless given in full.

## Bugs

- **B1 — should-fix, worth yes.** `ui/SlipperApp.kt:88`: `LaunchedEffect(challenge) { if (challenge != null)
  nav.popBackStack(Home, inclusive = false) }` is meant for a link that arrives during a run, but it
  also runs again whenever the activity is recreated, because the challenge stays in the ViewModel.
  Rotation and a change of the phone's own dark mode or language recreate the activity, and the
  app supports landscape. So turning the phone during a friend's challenge run, on that run's result, or in the
  Recetario while a challenge is set sends the user back to Home. Mid-run, the run is thrown away:
  it is not counted, not saved and gets no verdict. On its result, the run is already recorded, but
  the result and verdict are gone. Reproduced once on Robolectric through the real
  `MainActivity` (see "Probes" below). Fix: pop only when a new link is imported, for example with a
  one-shot event from `importText` or a saveable "last challenge handled". Add a flow test that
  recreates the activity in the middle of a challenge run.
- **B2 — nit, worth low.** `ui/SlipperApp.kt:127-128` and `ui/SlipperViewModel.kt:83,92-93`: a run of the
  day started before midnight and caught after it is recorded under the new day. `dailyDay` becomes
  the new day and `dailyBest` takes yesterday's seed's score, so the new day reads as played, and
  `previousBest` compares the run with the wrong day. The share card (`SlipperApp.kt:161`, `day =
  vm.today()`) prints the new date over a link to yesterday's run. This adds to the crosscut nit
  about `SlipperViewModel.kt:36` (the home reads the day during composition). Fix: carry the day in
  the `Run` route (`Run(seed, daily, day)`) and pass it to `finish` and to the card. Its test
  side: `SlipperFlowTest.kt:81` reads `LocalDate.now()` after the run, so it can fail when it runs
  across midnight (the same class as christmas-countdown's Christmas Day fix); pass a clock.
- **B3 — nit, worth no.** `ui/game/GameScreen.kt:80-90`: `RunState` is a plain `ViewModel`. After
  process death the restored `Run` route starts its seed again from zero, and a challenge being
  played is gone, because a challenge is never stored (`Challenge.kt:39-41`). The run then has no
  target and its result no verdict. Rotation is covered; process death is rare in a game this short.
  Fix, if wanted: keep the world's seed, time and inputs, or accept a restart.
- **B4 — nit, worth no (debug only).** `ui/SlipperApp.kt:166-168`: Retry in the demo (`--ez demo true`)
  plays `vm.nextSeed()` / `vm.dailySeed()` instead of `Demo.SEED` / `Demo.DAILY_DAY`, with the
  autopilot still on. The capture script never taps Retry. Fix: send Retry through the same demo
  branch as Play.

## Reuse / moves

From `docs/audit/crosscut.md` (D numbers where it has them):

- **D11 — should-fix (low), worth yes.** `about_version`, `about_rate`, `about_open_privacy`
  (`apps/slipper/app/src/main/res/values/strings.xml:24-26` and `values-es`), with `AboutTexts`
  rebuilt at `ui/home/HomeScreen.kt:432-445`. Fix: core `lillo_about_*` defaults.
- **D13 — nit, worth yes.** `shown()` in `SlipperFlowTest.kt:35`, `DemoFlowTest.kt:36`,
  `RunInterruptionTest.kt:32`, `RecetarioFlowTest.kt:31` and the new `LessonFlowTest`, and
  `advanceUntilShown()` in the first three (`SlipperFlowTest.kt:38-43`, `DemoFlowTest.kt:38-43`,
  `RunInterruptionTest.kt:36-41`). Fix: `advanceUntilShown` and `tapTag` in `core/screenshot-testing`.
- **D14 — nit, worth yes.** `shot(name, dark)` at `SlipperScreensScreenshotTest.kt:60-63`. Fix: core
  `captureLightDark`.
- **D15 — nit, worth yes.** `@Config(sdk = [36])` in seven test classes here. Fix:
  `robolectric.properties` from the convention plugin.
- **`docs/plans/slipper-art/` (crosscut, Moves and duplicates) — nit, worth low.** `tools/art/build_sprites.py`
  and `tools/art/snap_all.sh:7` read and write `docs/plans/slipper-art`. Fix: move it under
  `apps/slipper/tools/art/drafts/`.
- **Sound synth (crosscut, `chord()` entry) — nit, worth no.** `apps/slipper/tools/generate_sounds.py`
  has its own synth instead of `lillo_sfx.py`. Rewriting it would change the sounds already shipped.
- **Stale day on the home (crosscut, Smaller nits) — nit, worth low.** See B2. The fix is the same: one
  day per run, carried in the route.
- **Worth no** (D23, D24 and three app-only nits): the link intake in `MainActivity.kt:25,31-33,42` (the same as tournaments), the
  `ShareLink` wrapper at `Challenge.kt:27-44`, the `SoundPool` builder at `ui/game/Sounds.kt:15-23`,
  the build file (D23) and `generate_icon.py` (D24).

Specific to this app:

- **R1 — nit, worth yes.** `apps/slipper/app/build.gradle.kts:33` depends on
  `libs.androidx.dataStore.preferences`, which the app never uses directly. `:core:platform`
  already exports it as `api` for `JsonStore`. Fix: drop the line (as whos-lying R1).
- **R2 — nit, worth yes.** `ui/home/HomeScreen.kt:321-368` (`SkinPicker`) and `:370-415`
  (`OutfitPicker`) are the same selectable-group picker: a title, a row of tiles with border,
  `selectable` and alpha for locked tiles, a sprite and a locked plural. Only the sprite, the
  unlock rule and the strings differ. `ui/over/GameOverScreen.kt:210-235` and `:236-266` repeat the
  "unlocked, wear it" block for the outfit and the slipper. Fix: one `CosmeticPicker` and one
  `UnlockedRow` inside the app, each taking the sprite, the label and the callback.
- **R3 — nit, worth low.** `Demo.input` (`Demo.kt:26-39`) and the `decent` bot in
  `apps/slipper/domain/src/test/kotlin/com/jorgelillo/slipper/domain/BalanceTest.kt:27-47` read
  the world in the same way (arrival times, obstacles ahead, tall furniture). They differ on
  purpose (the bot is sloppy), so a shared "what's coming" helper is the most worth extracting.
- **App code a second app would want:** slipper's baseline profile is the only one that declares
  `journeys()` (`apps/slipper/baselineprofile/.../Profiles.kt:9-16`; whos-lying B8). Also
  `formatScore` (`ui/Common.kt:6`), a one-line locale-aware integer format: it moves to core the
  day a second app shows a score.

## Specs and tests

Changed by this audit:

- `challenges-and-progress`: the sprites scenario said the first kid frame is 12 × 16. The art pass
  made it 34 × 40, and `theSpritesFileParses` checks 34 × 40. The spec now says 34 × 40.
- `challenges-and-progress`: link validation (a score below 0 or above `MAX_SCORE`, version 0) is
  now a scenario naming `aChallengeNoRunCouldScoreIsRefused`, which was tested but had no spec.
- `challenges-and-progress`: "a locked skin is ignored" was claimed, but no test checked it: the
  test chose the locked skin and never looked at the result. The new
  `aLockedSlipperOrOutfitChosenIsIgnored` checks the slipper and the outfit.
- `run`: the remote's "from a closer gap she falls behind faster" was not proved.
  `whileTheRemoteIsOnSheFallsBehindFasterAndFurther`
  (`apps/slipper/domain/src/test/kotlin/com/jorgelillo/slipper/domain/FeaturesTest.kt:271`) uses
  the threshold `kidSpeed * (1 - REMOTE_PACE - 0.93) * 0.8`, which is negative, so it always
  passes. The new `fromACloserGapTheRemoteOpensItAtHerSlowerPace` checks
  `(GRANDMA_PACE - REMOTE_PACE)`, and the scenario names it.
- `run`: "A lesson run SHALL offer no Challenge a friend" had no test. The new `LessonFlowTest`
  plays the first run through `MainActivity` (no challenge button), then the next run (the
  button is there).
- `run`: "the HUD SHALL show its picture, its name and an outlined bar" for a timed power-up was
  only screenshotted. The new `aTimedPowerUpShowsItsNameAndABarThatDrains` checks the name and the
  bar's value at half time.
- `run`: a new requirement, "A run waits while the app is away and survives turning the phone",
  names `aRunWaitsWhileTheAppIsAwayAndSurvivesARotation` (tested, no spec until now). "A run can be
  played from start to being caught" had a scenario but no SHALL text; it has one now.
- `run`: the anger scenario said "20 croquetas eaten over 5 s". The test starts from 20
  croquetas' worth of anger and eats none, and the scenario now says so. The lesson scenario
  said both lesson throws are slower than a usual one, but the test checks only the first. The
  scenario now says only the first.
- Both `Verified by` headers now list every test class the scenarios name.

For phase 2:

- **S1 — should-fix, worth yes.** B1 needs a flow test: a challenge imported, a run started, the
  activity recreated, the same run still on screen.
- **S2 — nit, worth yes.** `FeaturesTest.kt:271`: fix the always-true threshold to
  `(C.GRANDMA_PACE - C.REMOTE_PACE)`, or drop that half now that the new test covers it.
- **S3 — nit, worth yes.** No spec or test for the challenge verdicts beyond the tie (won, lost,
  new record; `GameOverScreen.kt:183-189`, screenshots only), for the home's "made with another
  version" note (`HomeScreen.kt:279-287`, screenshot only) or for a link arriving during a run
  (`SlipperApp.kt:88`). Fix: scenarios with `HudAndVerdictTest`-style tests and a flow test.
- **S4 — nit, worth low.** "Each power-up is explained once": the HUD tip (`GameScreen.kt:210-215`,
  `power_tip`) and the lesson's "Jump it!" / "Stay down!" labels have only screenshots; only
  `powersSeen` is unit-tested. Fix: a `Hud(tip = …)` test.
- **S5 — nit, worth low.** "Wear it" from the result (`GameOverScreen.kt:227,253`) and the "skins
  next" count have no spec. The demo requirement's "a release build ignores the extra"
  (`MainActivity.kt:27`, `BuildConfig.DEBUG`) cannot be unit-tested. Leave it as a reading, or
  check it in the smoke test.
- **S6 — nit, worth low.** `HudAndVerdictTest.theChallengeBannerShowsAtTheStartAndHidesAfterTheHint`
  only checks the start; the hiding is the other test. Rename it to `…ShowsAtTheStart`.
- **S7 — nit, worth low.** The pause on losing window focus (the notification shade,
  `GameScreen.kt:161-166`) and the resuming tap that does not jump (`GameScreen.kt:236-239`) have
  no test, so the spec does not claim them. Fix: a test with `isWindowFocused` false, and a check
  that the resuming tap leaves `kid.vy` at 0.

## Docs left

Corrected here: in the README, the challenge payload (`{seed, score, version}`), the routes (the
Recetario), what the store keeps, the run of the day, the lesson and pause features, and the test
list. In OPERATIONS, the test tags (15 in the code were missing) and rows for the store graphics
and the sprite rebuild.

Left:

- Store listings (`app/src/main/play/listings/*/full-description.txt`) say nothing of the first-run
  lesson or of sharing the run of the day as a picture, both shipped in 1.7. Add them with the
  next listing upload.
- `apps/slipper/tools/smoke_test.sh:14` jumps with `input tap 540 1500`, a coordinate, against the
  repo's "by test tag, never coordinates". It works on any phone-sized emulator, because the whole
  screen is the jump area. Fix: tap the centre of the `game` element (`ui_lib.sh` `bounds`).
- `ui/SlipperApp.kt:87`'s comment ("A challenge opened while playing waits on the home screen")
  hides B1. Rewrite it with the fix.

## Factory evidence

From core and the factory:

- **Window and theme:** `installLilloWindow`, `startsDark`, `setLilloContent(light, dark)`,
  `LilloStyle` (the app's `KitchenLight` / `KitchenDark`).
- **Design-system parts:** `LilloPage` (with `sideActionsWhenShort`, `readable`), `LilloBigButton`,
  `LilloSecondaryButton`, `LilloAboutSheet` and `AboutTexts`, `isShortScreen` and `isWideScreen`
  (two panes on tablets).
- **Platform:** `JsonStore` (with `decodeStored` for `StoredStateTest`), `sharedText`, `shareText`,
  `shareImage` (the run of the day's picture), `LilloLinks`.
- **Share links:** `core/sharelink` `ShareLink` for `/c/` challenges.
- **Backup rules:** `lillo_backup_rules`, `lillo_data_extraction_rules`.
- **Convention plugins:** SDK levels, signing, R8, Play Publisher, screenshots with the
  accessibility checks.
- **Shared test helpers:** `captureScreenshot`, `MainDispatcherRule`, `awaitMatching`.
- **Baseline profiles:** `AppBaselineProfile` with the app's own `journeys()`, and `AppStartupBenchmark`.
- **Shared scripts:** `smoke_lib.sh`, `capture_lib.sh` (demo extra through `CAPTURE_START_ARGS`),
  `store_assets.py`, `icon_lib.py`.

Hand-written here that a factory should provide:

- **Tests:** the About strings (D11), the light/dark wrapper (D14), the per-test SDK config (D15),
  the flow-test `shown` and `advanceUntilShown` (D13). Every flow test also repeats "the game asks
  for a frame every frame, so move the clock by hand"; core has no helper for a screen that never
  goes idle.
- **One-shot UI events:** the app turns state (`challenge`, `invalidLink`) into one-off navigation
  and toasts with `LaunchedEffect`, and B1 comes from exactly that. Core offers no event pattern,
  and tournaments and whos-lying take links in by hand too.
- **A screen's state that survives recreation:** `RunState` (`GameScreen.kt:80-90`) is the app's own
  way to keep a running game across rotation, separate from the screen-level `ViewModel`.
- **Art pipeline:** `tools/art/` (snap and build sprites from drafts) is slipper's own and reads its
  input from `docs/plans/` (crosscut Moves).
- **Sound:** its own synth (`generate_sounds.py`), separate from the engine games' `lillo_sfx.py`.

## Not read in detail

Read only where a finding or a spec led: `ui/game/GameScene.kt` (843 lines of drawing),
`ui/game/PixelArt.kt`, `ui/game/ChaseMeter.kt`, `ui/book/RecetarioScreen.kt`,
`ui/theme/Kitchen.kt` (colours checked against DESIGN.md), `SlipperScreensScreenshotTest` beyond
its helpers, and `tools/` beyond the test tags and paths they use (all exist). Every test a
scenario names was read.

## Probes

Run once on Robolectric (Pixel 7, through the real `MainActivity`), not committed:

- B1: launched with `ACTION_SEND` carrying a challenge link; the challenge banner showed, Play, ten
  frames of the run; `scenario.recreate()`. Before: `score` shown, `play` not. After: `score` gone,
  `play` and the challenge banner shown, so the app was back on Home.
