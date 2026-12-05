# decision-wheel audit: open work

This file is the review's open work for decision-wheel ("¿Qué hacemos?"); it is deleted when
phase 2 lands. Paths are relative to `apps/decision-wheel/` unless they start at the repo root.
Each entry: where, the failing scenario, severity (blocker / should-fix / nit), worth it, the fix.

## Bugs

No blocker. The result card and the pointer can disagree in four ways (B1 to B3, B10); the rest are
small.

- **B1** `app/.../ui/wheel/WheelScreen.kt:247-265`. A spin lands on "Pizza" and the result card
  shows it; the user then drags the wheel slowly (below the 400 px/s fling threshold). The drag
  turns the wheel, because `pointerInput` is live whenever the wheel is not spinning, but `winner`
  is not cleared. The pointer now sits on another slice while the card still says "Pizza", and
  "Let's go!" records "Pizza". A fling clears it (via `spin()`); a slow drag does not.
  should-fix; worth yes (one line). Fix: set `winner = null` when a drag starts.
- **B2** `app/.../ui/wheel/WheelScreen.kt:345-347`. With a result showing, "Reset vetoes" brings
  the vetoed slices back, so every slice moves under the fixed pointer while the card keeps the old
  winner. A chip tap clears `winner` (line 338); the reset button does not. should-fix; worth yes.
  Fix: `winner = null` in the reset button too.
- **B3** `app/.../ui/wheel/WheelScreen.kt:126-127, 226`. Edit is enabled while a result is
  showing, and `winner` and `vetoed` are saved per wheel id, so they outlive a trip to Edit. If the
  user removes or renames the winning option and comes back, the card still shows the old name,
  and "Let's go!" stores a decision for an option the wheel no longer has. A removed vetoed option
  also leaves "Reset vetoes" visible (line 344) with no chip struck through. nit; worth yes. Fix:
  drop `winner` and `vetoed` entries that are not in `wheel.options` (or clear both when the options
  change).
- **B4** `app/.../ui/edit/EditScreen.kt:86`. If the user types an option into "Add option" and
  taps Save without pressing Add or Done, that option is silently dropped: Save uses `options`
  only, and `draft` is discarded. With one option plus the draft, Save stays disabled while "Add at
  least two options" shows, though a second option is typed. should-fix; worth yes. Fix: include a non-blank `draft` in `cleanOptions` (and in `valid`).
- **B10** `app/.../ui/wheel/WheelScreen.kt:223, 389-397`. With avoid-repeats on (the default) and a
  result showing, History, then Clear, empties the wheel's history: the recent penalties go, the
  slices resize under the fixed pointer, and the card keeps the old winner. History is also enabled
  mid-spin; a clear then redraws the slices while the running spin still lands on the ones it
  started with. should-fix; worth yes. Fix: one rule for B2, B3 and B10: clear `winner` whenever
  `segments` change outside a spin, and disable History while spinning.
- **B5** `app/.../sound/TickPlayer.kt:22-25` with `DecisionWheelApplication.kt:11` and
  `ui/DecisionWheelApp.kt:93`. `TickPlayer` is created lazily on the first tick of the first spin.
  That first tick writes `tick.wav` on the main thread mid-animation when the cache has no copy, then calls `play()` before
  SoundPool's asynchronous `load()` has finished, so the first ticks of each process's first spin
  are silent. nit; worth low. Fix: touch `tickPlayer` when the wheel screen opens (or in
  `onCreate` off the main thread), or wait for `setOnLoadCompleteListener`.
- **B6** `app/.../data/Shortcuts.kt:23`. `wheel.name.take(25)` counts UTF-16 units, so a name
  with an emoji across position 25 gets a broken surrogate in the launcher's short label. nit;
  worth low. Fix: cut on a code-point or grapheme boundary.
- **B7** `domain/.../DecisionEngine.kt:29-34`. The three penalty ranks come from the wheel's
  history before vetoes and removed options are filtered out, so a vetoed or deleted option still
  takes the 0.25 slot and the next option gets only 0.5. This matches the spec's wording ("the most
  recent distinct accepted results of the wheel"). nit; worth no unless the owner wants penalties
  to skip options that are out.
- **B8** `app/.../ui/wheel/WheelScreen.kt:258-262`. The fling speed is |vx|+|vy| in px/s, doubled,
  then passed to `Spin.plan` as degrees per second. A flick of the same physical speed therefore
  spins harder on a denser screen, and the 400 threshold is in px. nit; worth no (only the spin's
  length changes; the landing stays uniform).
- **B9** `app/.../ui/home/HomeScreen.kt:220`. "Most picked" counts option text across all wheels,
  so "Pasta" from two wheels adds up into one line. nit; worth no (arguably what the user means).

## Reuse and moves

From `docs/audit/crosscut.md` (items D11 to D24):

- **D11** about strings `app/src/main/res/values/strings.xml:55,57,58` (+es) and
  `ui/about/AboutSheet.kt:22-28` rebuilding `AboutTexts`. should-fix low; worth yes, with every app.
  Fix: core `lillo_about_*` defaults in `AboutTexts`.
- **D12** `edit_cancel` and `action_back` (`strings.xml:20,50`, +es) duplicate core
  `lillo_cancel`/`lillo_back`. nit; worth yes. Fix: use `CoreR.string.*` and delete the app's.
- **D13** `WheelFlowTest.kt:36-39` `tap(tag)`. nit; worth yes with the core test helper.
- **D14** `WheelScreensScreenshotTest.kt:50-53` `shot(name, dark)`. nit; worth yes with core
  `captureLightDark`.
- **D15** `@Config(sdk = [36])` in `WheelFlowTest`, `WheelRotationTest`,
  `WheelScreensScreenshotTest`. nit; worth yes with the convention plugin.
- **D20** `sound/TickPlayer.kt:12-20` SoundPool builder (same as slipper). Not releasing it is
  not a defect (Application-scoped). nit; worth no.
- **D23** `app/build.gradle.kts`: the common dependency block; also `:32`
  `androidx.dataStore.preferences` is declared although the app never touches DataStore directly
  (`core/platform` exposes it as `api`). nit; worth yes for that one line.
- **D24** `tools/generate_icon.py:47-56` `main()`. nit; worth no.

Missed by the cross-cutting audit:

- **R1** `ui/wheel/WheelScreen.kt:199-232` and `ui/edit/EditScreen.kt:71-95` hand-build a
  `Scaffold` + `TopAppBar` + back arrow, which `LilloPage(title, onBack)` already gives (with the same
  `back` tag; the edit screen's back has no tag today). nit; worth low (the wheel screen needs a
  snackbar host and actions; check `LilloPage` covers them first).
- **R2** `ui/wheel/WheelScreen.kt:282-296` the Spin button and `:438-445` "Let's go!" are brand-filled
  buttons with the same colours, size and type as core `LilloBigButton`, which also gives the
  Confirm haptic. nit; worth yes (consistency with the other apps).
- **R3** `ui/wheel/WheelScreen.kt:176, 185-193` haptics through `View.performHapticFeedback` with an
  SDK switch; Compose's `LocalHapticFeedback` (`HapticFeedbackType.Confirm`, `SegmentTick`), as in
  core `Page.kt:179-182`, does the switch itself. nit; worth low.
- **R4** `ui/home/HomeScreen.kt:155-160` settings as check items in an overflow menu, while
  whos-lying uses core `LilloSettingRow`. nit; worth no (product choice).
- **R5** `data/Shortcuts.kt` (dynamic launcher shortcuts) is the only shortcut code in the repo. A
  second app that wants shortcuts should move it to `core/platform`. none today.

## Specs and tests

Corrected in this PR (`openspec/specs/decision-wheel/wheel/spec.md`):

- The click requirement claimed "a click per boundary". The code plays at most one tick per frame
  when a boundary was crossed, throttled to about 40 a second, with sound only when sound is on
  (`WheelScreen.kt:173-179`). The requirement now says so.
- New scenarios for tested but unreferenced behaviour: a spin survives the activity being recreated
  (`aSpinSurvivesTheActivityBeingRecreated`), the released stored format still reads through
  `JsonStore` (`theStateTheReleasedAppWritesStillReads`), and the home with decisions in both looks
  (`homePortrait`, `homePortraitLight`).
- New tests that pin behaviour the spec already states: `shortcutsStopAtThree` (the "up to 3" cap;
  the old test had exactly three candidates), `theLastResultNeverShowsOnShortScreens` (the landscape
  home shows the line, not the card; the room rule alone already hides the card there, so the
  `!short` term in `HomeScreen.kt:110` is not pinned on its own, and no short screen with a wheel
  leaves the 240dp it needs) and `theMostPickedOptionIsALineUnderTheTitle`
  (the most-picked line, stated in DESIGN.md and now in the spec).

For phase 2:

- **S1** `domain/.../FavoritesTest.kt:57-62` `stateSavedByVersion1StillLoads` decodes with its own
  `Json { ignoreUnknownKeys = true }`, not the app's decoder. `theStateTheReleasedAppWritesStillReads`
  covers the real path; the v1 case should go through `JsonStore.decodeStored` too. nit; worth yes.
- **S2** `domain/.../ModelAndSynthTest.kt:26` "newest first" is checked through `historyOf`, which
  sorts, so the stored order is not what it proves (`acceptingRecordsTheDecisionNewestFirst` does
  prove it). nit; worth low: assert `state.history.first()`.
- **S3** Visible behaviour with no spec and no test: editing (a name is required, at least two
  distinct trimmed options, a duplicate is not added, deleting asks first), a launcher shortcut
  opening its wheel (and one to a deleted wheel staying on the home), the sound and avoid-repeats
  toggles in the overflow menu, vetoing from the chips and "Reset vetoes", the history sheet and
  its clear button, the "needs two options" state on the wheel. Turning the wheel by hand never
  ticks (only a spin's animation does), and the per-frame tick and its ~40/s throttle
  (`WheelScreen.kt:173-179`) have no test. nit; worth low. should-fix; worth yes for editing
  and the shortcut intent (B4 changes editing, so specify it together with that fix).
- **S4** Each Robolectric test that opens `MainActivity` must be alone in its class because the
  DataStore file can only be opened once per process (`WheelFlowTest.kt:27`,
  `WheelRotationTest.kt:28`). This shapes every flow test; see Factory evidence.

## Docs left

Corrected in this PR: `OPERATIONS.md` (test commands, missing test tags), `README.md` (store
capture steps, architecture row), `DESIGN.md` (teal is the Add button, the pointer is golden, the
large-font home screenshot), the comments in `tools/smoke_test.sh`, `tools/generate_icon.py` and
`WheelScreensScreenshotTest.kt`.

Left for phase 2 (production code):

- `app/.../ui/theme/WheelTheme.kt:45` calls `Hero` "the home summary's gradient"; the home has no
  summary any more (DESIGN.md `hero`: "the home doesn't use it"). nit.

## Factory evidence

From the factory (core, convention plugins, shared scripts): theme and window (`LilloTheme`,
`installLilloWindow`, `setLilloContent`, `LilloColors`), persistence with set-aside on unreadable
data (`JsonStore`), About sheet with appearance, language, rate and privacy (`LilloAboutSheet`),
`LilloSheet` for history, `ConfettiBurst`, `isShortScreen`, `accentEdge`, `entrance` and
`animationsEnabled`, `LilloIllustration` and `idleFloat`, `LilloSecondaryButton`,
`TestTagsAsResourceIds`, `LilloLinks`; build through the convention plugins (application, compose,
screenshots, baselineprofile, jvm library: SDK levels, signing, R8, Play Publisher); backup rules
(`lillo_data_extraction_rules`, `lillo_backup_rules`); tests through `captureScreenshot`,
`MainDispatcherRule` and `awaitMatching`; `smoke_lib.sh`, `capture_lib.sh`, `store_assets.py`,
`icon_lib.py`, `art_lib.py`.

Hand-written that a factory should provide:

- **F1** `baselineprofile/.../Profiles.kt` overrides no `journeys()`: the profile covers startup only,
  not the wheel screen (canvas, spin animation), although CLAUDE.md says each app profiles "its main
  journeys by test tag". should-fix; worth yes: open a wheel and spin by tag. A factory should make
  `journeys()` required, or fail when an app leaves it empty.
- **F2** The home's wheel cards have no test tag, so the flow test, the rotation test, the smoke test
  and the capture script all tap the localized preset name ("Where should we eat?"), and the smoke
  test has to force English. nit; worth yes: `wheel_<id>` tags, as `favorite_<id>` already does.
- **F3** One flow test per class because of DataStore (S4): a core test rule that gives each test
  its own store, or closes it, would let an app keep its journeys in one class. nit; worth low.
- **F4** Spin, Let's go, top bars and the delete dialog are hand-built (R1, R2); the About strings
  are copied (D11). A new app from `new-android-app` gets the same copies.
