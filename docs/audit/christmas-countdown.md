# christmas-countdown audit

The review's open work for christmas-countdown ("¿Ya es Navidad?"); this file is deleted when phase 2 lands.
Anything that changes the advent door order or `AdventPlan` contents is deferred to January.

## Bugs

- **B1 — should-fix, worth yes, before 25 December.** `ui/countdown/CountdownScreen.kt:71` draws
  Christmas Day without the Time/Sleeps selector, and `CountdownViewModel.kt:32` reads the real clock.
  On 25 December `CountdownFlowTest.kt:58` (`tap(R.string.mode_sleeps)`) times out, so the Test job
  fails on every PR that day. `tools/smoke_test.sh:9` (`tap "Time"`) fails the same way on the
  emulator's real date. Fix: give `CountdownViewModel` a clock (default `ZonedDateTime::now`), pin a
  date that is not Christmas Day in the flow test, and skip the mode taps in the smoke test when the
  Christmas Day title is on screen.
- **B2 — nit, worth yes (one line).** `music/MusicBoxPlayer.kt:24-25,31,37`: `stop()` then `play()`
  happens on every rotation (`ChristmasApp.kt:108-111`; the manifest has no `configChanges`). The
  cancelled job can still be inside `MusicBoxSynth.render`, which cannot be cancelled. Its
  `rendered.getOrPut` (a plain `LinkedHashMap`) then runs on a second `Dispatchers.Default` thread
  while the new job uses the same map and the `ShuffledPlaylist`, and neither is thread-safe. Each
  rotation also cuts the carol and starts the next one. Fix: run the player on
  `Dispatchers.Default.limitedParallelism(1)`.
- **B3 — nit, worth no.** `ui/advent/AdventViewModel.kt:61` and `ChristmasApp.kt:83-86`: the advent
  date only moves on resume. With the app left open on the advent tab across midnight, the new
  day's door stays locked (and its tap shows the "locked" toast) until the app is left and opened
  again, while the countdown ticks on. Fix: let `LilloToday` also check when the countdown clock
  crosses midnight.
- **B4 — nit, worth yes.** `widget/CountdownWidget.kt:45-47`: in time mode the widget shows
  "0 days to go" for all of Christmas Eve, the day people look at it most. Fix: when `days == 0`,
  show the hours left, or the sleeps.
- **B5 — should-fix, worth yes, defer to January.** `domain/AdventPlan.kt:11-14` (and the root
  CLAUDE.md, "Add advent activities or songs only outside December") say new activities may be
  added outside December. Each year draws from one SplitMix stream in a fixed order (songs, then
  each activity block), and `leastUsed`/`shuffled` (`AdventPlan.kt:118,124-125,133`) take one draw
  per pool entry. A new song keeps which days have music but changes the songs picked and every
  activity; a new activity in a block changes that block and the later ones; both from 2026 on.
  Only the current year's plan is ever shown, so an addition between January and November changes
  no calendar anyone sees. The cost is `AdventPlanTest.the2026CalendarNeverChanges` turning red
  with no documented way to update it, and the least-used rotation recomputed against a 2026 plan
  that was never shown. Fix: give each entry
  the first year it joins the pool and plan each year from the pool of that year, or freeze the
  published years as data.
- **B6 — nit, worth yes (accessibility).** `ui/components/Snowfall.kt:38-46` ignores core's
  `animationsEnabled()` (`core/designsystem/.../Motion.kt:36`), so the snow keeps falling with
  "Remove animations" on. Fix: draw the flakes still when animations are off.
- **B7 — nit, worth yes.** `baselineprofile/.../Profiles.kt:6` declares no `journeys()`, so the
  profile covers startup only, not the advent grid or the About sheet as the root CLAUDE.md
  describes. Fix: give the navigation items test tags and add the advent and About journeys.

## Reuse / moves

Taken from `duplicates.md` and the crosscut verdicts:

- **DUP-D11 — should-fix, worth yes.** The About strings at `res/values/strings.xml:59,61,62` (and
  `values-es`) are the same in all six apps. Fix: core `lillo_about_*` defaults in `AboutTexts`;
  `ui/about/AboutSheet.kt:36-42` then passes only the title and body.
- **DUP-D14 — nit, worth yes.** The light/dark `shot()` wrapper at
  `ChristmasScreensScreenshotTest.kt:41-44`. Fix: core `captureLightDark`.
- **DUP-D15 — nit, worth yes.** `@Config(sdk = [36])` sits in six test files here, the new
  `AdventViewModelTest` included. Fix: `robolectric.properties` written by the convention plugin.
- **DUP-D16 — nit, worth low.** The WorkManager test clock at `ReminderSchedulerTest.kt:33-41`
  (`ReminderChainTest.kt:25`, `TestChristmasCountdownApplication.kt:11`). Fix: core/reminders test
  fixtures.
- **DUP-D17 — nit, worth no.** The `scheduleNext`/`ensureNext` pair and the worker's try/finally at
  `reminders/ReminderScheduler.kt:22,28` and `ReminderWorker.kt:32`.
- **DUP-D23 and DUP-D24 — nit, worth no.** The app build file and `tools/generate_icon.py:51-60`.
- Only this app uses `LilloScreenHeader` (`ui/advent/AdventScreen.kt:93`). That is a fact for the
  single-user list, not a move.

Specific to this app:

- **R1 — nit, worth no for now.** `data/SettingsRepository.kt:11` keeps its own DataStore, behind a
  private static delegate, while every other app keeps its state in core's `JsonStore`. That is why
  each DataStore test here must be the only one in its class (`CountdownFlowTest.kt:22`,
  `ReminderChainTest.kt:18`, `AdventViewModelTest`), and why the app has no `StoredStateTest`.
  Moving to `JsonStore` would mean migrating released data. Fix: pin the format first (S1).
- `GlassCard` / `GradientBackground` (`ui/Components.kt:21,39`) and `Snowfall` have no second user:
  they stay in the app.

## Specs and tests

Changed in this PR:

- `advent-calendar`: a new requirement, "An opened door stays open for the year, and the calendar
  follows the day", proved by the new `AdventViewModelTest`. It covers only an unlocked door being
  stored, opened doors kept per year, and the move to a new day on resume; this is the app's first
  ViewModel test.
- "Every door shows its day" claimed the lock, the berry colour and the gift, but its test checks
  only the number and the label. It now also names `ChristmasScreensScreenshotTest.adventPortrait`
  and `adventPortraitLight`, which draw all three states.

For phase 2:

- **S1 — should-fix, worth yes.** No test pins the stored keys (`SettingsRepository.kt:16-21`:
  `sleeps_mode`, `music_enabled`, `reminder_prompt_dismissed`, `advent_opened_<year>`). Renaming
  one in December would close every door a child had opened. Fix: a stored-format test that writes
  the raw preferences and reads them through `SettingsRepository`. This needs a test seam for the
  DataStore, so it is a production change.
- **S2 — nit, worth yes.** The countdown spec's "the modes" scenario says the advent and About
  screens are reachable, but `CountdownFlowTest.kt:63-66` only taps and never checks that either
  screen appeared. Fix: assert `advent_title` and `about_title` are displayed.
- **S3 — nit, worth yes.** The countdown spec lists the widget as a source but has no requirement
  for it. `CountdownWidget` is untested. Fix: a requirement (days or sleeps by mode, Christmas Day)
  and a Glance test, or mark the scenario as a GAP.
- **S4 — nit, worth yes.** The share text (`ChristmasApp.kt:195-216`: days and hours, sleeps, under
  an hour, Christmas Day) is what users see, but it has no spec and no test. Fix: move the message
  out into a function with a unit test, and add a scenario.
- **S5 — nit, worth yes.** The worker's own rules have no app-level test: a job that runs on another
  day shows nothing, and the door reminder is skipped once that door is opened
  (`ReminderWorker.kt:25-28`). The notification tap that opens the advent tab
  (`SeasonNotifications.kt:71`, `MainActivity.kt:21`) is not tested either. Fix: a worker test
  with `TestListenableWorkerBuilder`, plus a scenario.
- **S6 — nit, worth low.** The reminder card (`ChristmasApp.kt:94-104`: Android 13 and up, asked
  once, never again after an answer or a denial) has no spec. Carols playing only while the app is
  visible (`ChristmasApp.kt:107-111`) is checked only by the smoke test. Fix: scenarios, the first
  one with a flow test.

## Docs left

- `app/src/main/play/listings/es-ES/full-description.txt`, advent paragraph: "puedes compartir por
  WhatsApp", but sharing uses the system chooser (`core/platform` `shareText`); the English text
  says "with your friends". This is published text: fix it with the next listing upload.
- Neither listing mentions the reminders, a feature since 4.1. Add them with the next listing upload.
- Root `CLAUDE.md`, "Add advent activities or songs only outside December": incomplete, since an
  addition moves the pinned 2026 plan (B5). Correct it together with the B5 fix.

## Factory evidence

From core and the factory:

- **Theme and window:** `setLilloContent`, `installLilloWindow`, `startsDark`, `LilloStyle`.
- **Design-system parts:** `LilloAboutSheet` + `AboutTexts`, `LilloWidgetCard` + `AppWidgetPins`,
  `LilloScreenHeader`, `LilloIllustration`, `LilloSectionTitle`, `idleFloat`,
  `isShortScreen` / `isWideScreen`, `TestTagsAsResourceIds`.
- **Platform and reminders:** `LilloToday`, `shareText`, `LilloLinks`, `LilloNotifications`,
  `LilloChannel`, `LilloSchedule`.
- **Backup rules:** `lillo_backup_rules`, `lillo_data_extraction_rules`.
- **Convention plugins:** SDK levels, signing, R8, Play Publisher, screenshots with the
  accessibility checks.
- **Shared test helpers:** `captureScreenshot`, `MainDispatcherRule`, `awaitMatching`.
- **Baseline profiles:** `AppBaselineProfile` and `AppStartupBenchmark`.
- **Shared scripts:** `smoke_lib.sh`, `capture_lib.sh`, `store_assets.py` and the icon library.
  `app/build.gradle.kts` holds only the id, the version and the dependencies.

Hand-written here that a factory should provide:

- **Tests:** the About strings (D11), the light/dark screenshot wrapper (D14), the per-test SDK
  config (D15) and the WorkManager test clock (D16).
- **App setup:** `TestChristmasCountdownApplication`, which starts a test WorkManager before
  `onCreate`. Any app with reminders or widgets needs the same.
- **Storage:** a hand-rolled DataStore repository with no stored-format test, against the
  `JsonStore` + `StoredStateTest` convention of the other apps.
- **Baseline profile:** a module with no journeys. The factory gives the hook but no default that
  taps the tabs.
