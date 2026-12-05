# whos-lying audit

The review's open work for whos-lying ("¿Quién miente?"); this file is deleted when phase 2 lands.
Paths are under `apps/whos-lying/app/src/main/kotlin/com/jorgelillo/whoslying/` (app) or
`apps/whos-lying/domain/src/main/kotlin/com/jorgelillo/whoslying/domain/` (domain) unless given in full.

## Bugs

- **B1 — should-fix, worth yes.** `apps/whos-lying/app/src/main/AndroidManifest.xml:32` declares the
  verified App Link with `android:pathPrefix="/p"`. That is a plain string prefix, so it also matches
  `https://jorgelillo7.github.io/privacy/…`: the site has a `privacy/` folder, and
  `/.well-known/assetlinks.json` lists `com.jorgelillo.whoslying` with the Play signing key and the
  upload key. On a phone with a verified install of ¿Quién miente?, Android 7 and later (App Links
  are verified since Android 6) open every privacy link of every app
  straight in ¿Quién miente?, without a chooser. That includes the "Privacy policy" button of this
  app's own settings sheet (`ui/screens/Sheets.kt:69`) and of the other apps' About sheets. Instead of
  the policy, the user gets the "not a valid pack" toast and the Packs screen (`MainActivity.kt:36`,
  `ui/WhosLyingApp.kt:142-147`). Not reproduced here. `assetlinks.json` also lists the upload key, so a
  release build signed with it (as `apps/whos-lying/tools/smoke_test.sh` builds on the Mac) should
  verify too, on an emulator that can reach the site: install it, open Settings and tap Privacy
  policy. Fix: `android:pathPrefix="/p/"`, safe because the app has only ever written `/p/#…` links.
  PR #328 (open, expected to merge first) makes that change, so phase 2 only needs the release.
  The same check is worth doing on tournaments (`/t`) and slipper (`/c`), although the site has no
  other folder starting with those letters today.
- **B2 — should-fix, worth yes.** `ui/WhosLyingApp.kt:154`: "Continue match" on the home opens Reveal
  straight over Home, with no Setup in the back stack. Every later step pops back to Setup
  (`popUpTo<Setup>()` at lines 214, 218, 222, 273, 296, 303 and 316), and Navigation ignores a `popUpTo`
  whose destination is not on the stack. So in a match continued from the home: the back stack grows
  by six screens per round; back on a result does not reach setup: the result stays on screen,
  which is consistent with the finished game's expose or debate screen sending the user straight back
  (`backFromAResultIsSetup` covers only the normal path); and at the end
  of the match the podium's "New match" (`popBackStack<Setup>` at line 327) leaves the podium on
  screen; by reading line 326, it has already reset the scores. The podium staying and the result
  staying were seen in a probe; the reset was not checked (see "Probes" below). Fix: put Setup under Reveal
  (`nav.navigate(Setup); nav.navigate(Reveal)`), with a flow test that plays a continued match to the
  podium and taps New match.
- **B3 — should-fix, worth yes.** `ui/GameViewModel.kt:155-164` and `:213`: adding or removing a
  player sets `rounds` to `Match.recommendedRounds(players)`, and `startGame` silently wipes the scores
  when `roundsPlayed >= rounds`. Five players who have played 7 of 10 rounds add a sixth: rounds become 7, the
  match counts as over, and the next Start clears every score with no podium; the home stops offering
  "Continue match". Lowering the rounds in setup to or below the rounds already played does the same. Fix:
  during a match never set rounds below `roundsPlayed + 1`, or send the group to the podium first;
  with a ViewModel test.
- **B4 — should-fix, worth yes.** `ui/GameViewModel.kt:228-236` passes every vote and guess to `Game`, which
  throws when it cannot take the move (`Game.kt:112`, `:121`). A second tap on "Confirm vote" or
  "Guess" that lands before the screen leaves calls the ViewModel again; once the first vote ended
  the game, or the guess was already taken, the app crashes with `IllegalStateException`. Reproduced
  on Robolectric with the clock paused (see "Probes" below); on a phone it needs two taps within a
  frame or two. Fix:
  ignore a move when `game.isOver` or the guess is not pending, in the ViewModel.
- **B5 — nit, worth yes (one line).** `ui/screens/PackScreens.kt:91` starts the picker from the stored
  ids without dropping those that are no longer offered. A group that picked only the Christmas pack
  in December opens the picker on 7 January and reads "1 pack chosen" with no tile ticked (the game
  itself correctly plays every pack, `GameViewModel.kt:117-120`). Fix: `selected.intersect(ids).ifEmpty { ids }`.
- **B6 — nit, worth low.** `domain/PackShare.kt:40-47` checks the size of an imported pack but not its
  similar words: a hand-made link can carry a blank similar word, or the word itself as its own
  similar word. In Mysterious that impostor gets an empty word, or the civilians' word. The app never
  writes such a link (`WordPacks.parseEntries` drops both). Fix: run imported entries through
  `parseEntries`' rules.
- **B7 — nit, worth low.** `ui/WhosLyingApp.kt:414-416` fills the report's "similar word" from the
  cards. In Original or Chaos without the hint, and in Mysterious drawing games, no card carries one, so the form reaches
  the owner without the similar word that is often the thing reported. Fix: keep the dealt similar
  word on `Game`.
- **B8 — nit, worth yes.** `apps/whos-lying/baselineprofile/src/main/kotlin/com/jorgelillo/whoslying/baselineprofile/Profiles.kt:6`
  declares no `journeys()`, so the committed profile covers startup only, not the main journeys the root
  CLAUDE.md asks for. Only slipper declares `journeys()` today, so this belongs in `crosscut.md` too. Fix: add the setup and round journeys by test tag.

## Reuse / moves

From `docs/audit/crosscut.md` (D11–D15, D23, D24 and the unnumbered entries named below):

- **D11 — should-fix (low), worth yes.** The About strings `about_version`, `about_privacy`,
  `about_rate` (`res/values/strings.xml:132,134,135` and `values-es`). Fix: core `lillo_about_*`
  defaults; the settings sheet takes them too.
- **D12 — nit, worth yes.** `cancel` and `vote_cancel` (`strings.xml:301,64`) repeat core's
  `lillo_cancel`. Fix: use `CoreR.string.lillo_cancel`.
- **D13 — nit, worth yes.** `GameFlowTest.kt:42-51` has the best `tap(tag)` of the repo (it dumps
  the screen on a timeout). Fix: move it to `core/screenshot-testing` as `ComposeTestRule.tapTag`.
- **D14 — nit, worth yes.** The light/dark wrappers `shot(name, dark)` at `RoundScreensScreenshotTest.kt:81-89`
  and `sheet(name, dark)` at `SheetsScreenshotTest.kt:29-37`. Fix: core `captureLightDark`.
- **D15 — nit, worth yes.** `@Config(sdk = [36])` in four test classes here (`GameFlowTest`, `RoundScreensScreenshotTest`, `SheetsScreenshotTest`, `WordReportTest`). Fix:
  `robolectric.properties` from the convention plugin.
- **`illustrations.py` drivers (crosscut, Moves and duplicates) — nit, worth yes.** `tools/art/illustrations.py` re-implements draw, export, target and
  main instead of `scripts/art_lib.run`. Fix: switch to `art_lib.run`.
- **`LilloAvatar` (crosscut, Owner decisions) — owner decision.** `ui/screens/Art.kt:86-118` `InitialAvatar` is core's unused
  `LilloAvatar` with a gradient. Either give `LilloAvatar` a brush and use it here, or delete it.
- **D23, D24 and three app-only nits — worth no.** The build file (D23), `generate_icon.py` (D24),
  the link intake in `MainActivity.kt:23,30-37`, the `ShareLink` wrapper in `PackShare.kt:22,30`, and
  the settings sheet built from core parts (`Sheets.kt:253-340`, deliberate).
- Single-user core APIs, whos-lying only: `ConfettiRain`, `LilloSettingRow`, `captureScreenWithSheet`.
  A fact for the single-user list, not a move.

Specific to this app:

- **R1 — nit, worth yes.** `app/build.gradle.kts` depends on `libs.androidx.dataStore.preferences`,
  which the app never uses directly; `:core:platform` already exports it as `api` for `JsonStore`.
  Fix: drop the line (part of D23).
- **R2 — nit, worth yes.** `ui/screens/PackScreens.kt:464` hard-codes the 3-word minimum that
  `PackShare.MIN_WORDS` already names. Fix: use the constant, so the editor and the link agree.
- **R3 — nit, worth yes.** The discussion countdown is written twice in the app:
  `ui/screens/DebateScreens.kt:162-175` (`CircularTimer`) and `ui/screens/DrawingScreens.kt:265-278`
  (`TimerBar`) hold the same seconds, pause, beep and time-up logic around different drawings. A fix
  to one (for example, the timer only moves while the screen is composed) would miss the other. Fix:
  one `rememberDiscussionTimer(seconds, onTimeUp)` state holder in the app, used by both.
- `Season` (`domain/SeasonalPacks.kt:7-13`), `CircularTimer` and `beep()` (`ui/screens/DebateScreens.kt:162,229`),
  `ColorWheel` and the report form have no second user: they stay in the app.

## Specs and tests

Changed by this audit:

- `game`: a new requirement, "A round in progress survives Android stopping the app", naming the six
  tests that already prove it (`GameViewModelTest`: back after process death, not scored twice, nothing
  kept before the first game; `GameSerializationTest`: a journalist waiting to guess, survivors
  mid-vote, every outcome).
- `game`: the Mysterious promise ("the impostor cannot tell from the screen") was proved only by a
  screenshot. The new `aMysteriousImpostorsCardReadsLikeACiviliansCard` checks that the two cards
  show the same texts apart from the word, and no role line.
- `game`: the sample-round scenario said the home's button is on screen upright and sideways, but named
  only the vote and result tests. `homeOffersASampleRound` now checks the button, and it is named, with
  its landscape twin.
- `game`: the settings requirement now names `theSettingsOfferTheLook`. A new requirement, "A word can
  be reported from the result", with the new `WordReportTest`, pins the form's field ids, the values
  sent and the empty similar word.
- `game`: the new `theSettingsTheCurrentAppWritesStillRead` pins the stored shape of today's settings
  (`impostorLastGuess`, `journalists`, `drawing`, `rounds` by name). The earlier tests only pinned the
  pre-1.10 shape or a round trip, which survives a renamed field.
- `packs`: "60 seeded classic games" read "Mysterious" (the test deals Mysterious); the sharing
  scenario names the three tests it left out (own id on import, oversized links refused, every
  built-in pack fits); the Christmas scenario names `homeFirstLaunchInDecemberLandscape`.
- Both `Verified by` headers now list every test class the scenarios name.
- Docs corrected here: the README now lists the impostor's last guess, seasonal packs, the sample
  round, the colour wheel, the report and the full settings sheet, and its architecture table names
  `JsonStore` and the domain's newer parts. In OPERATIONS, the minSdk reason is fixed and the app
  tests command added. 24 test tags in the code were not documented; they are listed
  now.

For phase 2:

- **S1 — nit, worth yes.** `apps/whos-lying/app/src/test/kotlin/com/jorgelillo/whoslying/data/StoredStateTest.kt:135`
  checks `"\"chaos\": true" !in json`, but compact JSON has no space after the colon, so the check
  can never fail. Fix: test `"\"chaos\":"`, or decode the JSON and check the key.
- **S2 — should-fix, worth yes.** B2 and B3 need flow or ViewModel tests: a match continued from the
  home and played to the podium, and a group change in the middle of a match.
- **S3 — nit, worth yes.** No requirement covers the discussion timer (pause, beep, "Time's up", the
  forced vote with no way back, `VoteScreens.kt:77`), and no test covers it besides the restored
  `voteForced` flag. Fix: a scenario with a flow test using the main clock.
- **S4 — nit, worth yes.** Custom packs (new, edit, copy a built-in one, delete, import from Packs, a
  link opened from a chat) have no requirement, and only the domain side is tested. Fix: a requirement
  with a ViewModel test for save, copy and delete (deleting a chosen pack drops it from the choice,
  `GameViewModel.kt:198-206`) and a flow test for an incoming link.
- **S5 — nit, worth low.** Drawing mode (strokes kept across rounds, cleared on a new game, undo,
  clear, share) has only screenshots. The welcome note ("don't show again") has no spec. Fix:
  scenarios with a ViewModel test for the strokes.
- **S6 — nit, worth low.** The picker's `RECENT_MEMORY = 3000` is claimed by the packs spec but no
  test reaches it. Fix: a ViewModel test, or drop the number from the spec.

## Docs left

- `domain/Model.kt:22` still says similar words are "for CLASSIC/DRIFTER", the modes' names before
  1.10; `domain/Game.kt:119` documents `wordGuessed` in the KDoc of `guess`. Main-source comments:
  phase 2.
- Store listings (`app/src/main/play/listings/*/full-description.txt`) do not mention the Christmas
  pack, the sample round or the impostor's last guess, all shipped in 1.14. Add them with the next
  listing upload.

## Factory evidence

From core and the factory:

- **Theme and window:** `installLilloWindow`, `startsDark`, `setLilloContent(light, dark)`, `LilloStyle`.
- **Design-system parts:** `LilloPage` (with `sideActionsWhenShort`), `LilloBigButton`, `LilloSheet`,
  `LilloIllustration`, `LilloSectionTitle`, `LilloSettingRow`, `LilloSummaryHero`, `LilloQrCode`,
  `ConfettiRain`, `accentEdge`, `entrance`/`animationsEnabled`, `isShortScreen`/`isWideScreen`,
  `TestTagsAsResourceIds`, the language and look pickers.
- **Platform:** `JsonStore` (with set-aside of unreadable state and `decodeStored` for the
  stored-format test), `sharedText`, `shareText`, `shareImage`, `LilloLinks`.
- **Share links:** `core/sharelink` `ShareLink` for `/p/` packs and their QR limit.
- **Backup rules:** `lillo_backup_rules`, `lillo_data_extraction_rules`.
- **Convention plugins:** SDK levels, signing, R8, Play Publisher, screenshots with the accessibility
  checks; the build file holds only the id, the version and the dependencies.
- **Shared test helpers:** `captureScreenshot`, `captureScreenWithSheet`, `MainDispatcherRule`,
  `awaitMatching`.
- **Baseline profiles:** `AppBaselineProfile`, `AppStartupBenchmark`.
- **Shared scripts:** `smoke_lib.sh`, `capture_lib.sh`, `ui_lib.py` (the battery), `store_assets.py`,
  `icon_lib.py`.

Hand-written here that a factory should provide:

- **Tests:** the About strings (D11), the light/dark wrapper (D14), the per-test SDK config (D15), the
  flow-test `tap` (D13).
- **Navigation:** every screen that ends a round pops back to a fixed destination by hand; the
  factory has no pattern for "a flow entered from two places" (B2).
- **App Links:** each app writes its own intent filter by hand, with nothing checking the path
  against the site's folders (B1). A convention (`pathPrefix` with the trailing slash, or one
  manifest snippet from core) would catch it.
- **Baseline profile:** no journeys; the factory gives the hook but no default round.
- **Art:** `illustrations.py` predates `art_lib` (crosscut, `illustrations.py` drivers).

## Not read in detail

Read only where a finding or a spec led: `ui/screens/DrawingScreens.kt`, `ResultScreen.kt`,
`SetupScreens.kt`, `Sheets.kt` and `ColorWheel.kt` beyond the parts cited above; the tools
(`battery_test.py`, `capture_store_screenshots.sh`, `generate_*`, `illustrations.py`) were checked only
for the test tags they use, which all exist. Every test a scenario names was read.

## Probes

Run once on Robolectric (Pixel 7, through the real `MainActivity`), not committed:

- B2: one game, rounds set to 2, Home, Continue match, the impostor voted out. Back on that result
  leaves the result on screen (consistent with the finished game's debate or expose screen
  navigating back to it). Then See winner, podium, New match: after five seconds the podium is still
  on screen. Whether the scores were reset was not checked: the probe read the store without
  waiting for it.
- B4: with the main clock paused, two clicks on Confirm vote for the only impostor throw
  `IllegalStateException: Game is not waiting for a vote`.
