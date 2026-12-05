# stadium-events audit

The review's open work for stadium-events ("¿Hay jaleo? Metropolitano"); this file is deleted when
phase 2 lands. Paths are under `apps/stadium-events/app/src/main/kotlin/com/jorgelillo/stadiumevents/`
(app) or `apps/stadium-events/domain/src/main/kotlin/com/jorgelillo/stadiumevents/domain/` (domain)
unless given in full. Each entry: where, the failing scenario, severity (blocker / should-fix / nit),
worth it, the fix.

## Bugs

No blocker. The feed the site publishes today (`stadium/events.json` in `jorgelillo7.github.io`,
built by its `scripts/stadium_events.py`) matches what the app reads: every one of the nine event
fields, `sources` ignored, nulls only on the nullable fields (`time`, `competition`), `time` only ever
`H:MM`/`HH:MM` (`stadium_events.py:131`, overrides checked at `:213`), `kind` only
`match|final|concert`, `level` only `busy|max`, days sorted and kept until the last one is past. The
new `theFeedTheSitePublishesReadsAsItIs` pins that shape.

- **B1 — should-fix, worth yes.** No way back to the reminders once notifications are off.
  `ui/JaleoApp.kt:51-58` asks for the permission once (`notificationsAsked` is stored), and nothing
  else in the app checks it: the About sheet has no reminders row and the screen never says the
  reminders are off. Yet the calm card promises "We'll let you know the evening before if there is"
  (`ui/JaleoScreen.kt:174-179`, `calm_reminder`) whatever the permission. A neighbour who tapped
  "Don't allow" by mistake on the first open gets no reminder ever, while the screen keeps promising
  one. christmas-countdown already shows a prompt while `!canNotify`
  (`apps/christmas-countdown/app/.../ui/ChristmasApp.kt:81-94`). Fix: while
  `!LilloNotifications.canNotify`, replace `calm_reminder` with a line and a button that open the
  app's notification settings; the second copy of that prompt goes to core (see Reuse, R4).
- **B2 — nit, worth yes (one constant).** `domain/Feed.kt:34,51` keeps at most `MAX_DAYS = 7` days per
  event. The builder writes every day of a run and keeps it until its last day is past, so a run of
  eight or more nights loses the later ones: those days answer "NO, a quiet day" with no reminder and
  the list counts 7 nights. The longest run in today's feed is four (Karol G). Fix: `MAX_DAYS = 31`
  (still bounded), and update `everyListAndTextIsCutToWhatTheAppShows`.
- **B3 — nit, worth yes.** `ui/JaleoViewModel.kt:64,97`: `offline` changes only on the ViewModel's
  own download. Open the app without a connection (a copy over three hours old: the download fails,
  the footer reads "No connection" with Try again), leave it in the background past 19:00, when the
  reminder job downloads the feed: back in the app, `refreshIfStale` sees a fresh copy and downloads
  nothing, so the footer reads "Checked today at 19:00" and "No connection" together. On a first open
  the loading card turns into the answer, with the same footer. Fix: drop `offline` when the stored
  `fetchedAt` moves on (keep the `fetchedAt` the failure saw, and compare in `combine`).
- **B4 — nit, worth yes.** `JaleoUiState.refreshing` (`ui/JaleoViewModel.kt:36,94`) is never read by
  `ui/JaleoScreen.kt`. "Try again" with still no network shows nothing for up to 15 s (30 s with the
  read timeout, `data/FeedRepository.kt:24-25`), then the same screen; repeated taps are ignored by the
  guard at `JaleoViewModel.kt:93`. For the people the app is for, a button that does nothing reads as
  broken. Fix: while `refreshing`, show "Looking for events…" and disable the button.
- **B5 — nit, worth low.** `domain/Jaleo.kt:99-102` leaves out every row of tomorrow's event, so a
  tour's later nights disappear when one night is tomorrow. With Harry Styles on 30 and 31 July and
  2 August, on 29 and 30 July the card shows the concert but the list does not show 2 August, and the
  card does not say there are more nights. Fix: leave out only tomorrow's date of that event (the
  row then counts from its next night).
- **B6 — nit, worth low.** Every failure reads as "No connection" (`ui/JaleoViewModel.kt:97`,
  `data/FeedRepository.kt:62`): an HTTP error, a file over 256 KB or one that does not parse. With a
  broken file on the site, every phone says "No connection: we'll try again later" for as long as the
  file stays broken. The site refuses to publish an empty or unreadable agenda
  (`stadium_events.py:224-225,258-260`), so this needs a bad hand edit. Fix: none needed in the app;
  keep the site's checks.
- **B7 — nit, worth yes (doc corrected here).** `domain/Feed.kt:21` reads `version` and nothing
  checks it, while OPERATIONS said "renaming or removing a field needs a new `version`". Bumping the
  number changes nothing for the phones: a file with `days` renamed fails to parse (B6, every phone
  keeps its last copy and says "No connection"); one with `either` renamed reads every LaLiga "5 or 6"
  as busy on both days. Already corrected: OPERATIONS now says a breaking change needs a new file
  next to this one. Fix in phase 2: none, or make the app refuse a newer `version` with a test.
- **B8 — nit, worth low.** `widget/JaleoWidget.kt:47-49` answers today all day once today is busy
  (`Jaleo.headline`). With a 14:00 match on Saturday and a concert on Sunday, at 20:00 on Saturday
  the widget still says "Today · Match · 14:00" while the reminder has just announced Sunday. The
  screen shows both. Fix, if wanted: `headline` moves to tomorrow once today's event has started
  (the rule `Jaleo.reminder` already uses).

## Reuse / moves

From `docs/audit/crosscut.md` (D11, D14, D15, D16, D23, D24 and the entries named in words):

- **D11 — should-fix (low), worth yes.** `about_version`, `about_rate`, `about_privacy`
  (`app/src/main/res/values/strings.xml:59,61,62` and `values-es`), with `AboutTexts` rebuilt at
  `ui/JaleoApp.kt:77-83`. Fix: core `lillo_about_*` defaults in `AboutTexts`.
- **D14 — nit, worth yes.** `shot(name, state, dark, widget)` at
  `apps/stadium-events/app/src/test/kotlin/com/jorgelillo/stadiumevents/ui/JaleoScreenshotTest.kt:47-68`.
  Fix: core `captureLightDark`; this one also scrolls to the widget card first.
- **D15 — nit, worth yes.** `@Config(sdk = [36])` in all ten Robolectric test classes of the app
  (`JaleoFlowTest`, `JaleoScreenshotTest`, `JaleoTextsTest`, `JaleoThemeTest` and the six in
  `evening/`). Fix: `robolectric.properties` from the convention plugin.
- **D16 — nit, worth low.** The WorkManager test clock and helpers: `EveningSchedulerTest.kt:33-47`
  (movable clock, `jobs()`, `pending()`), `pending()` again in `EveningWorkerBusyTest.kt:41`,
  `jobs()` in `EveningChainTest.kt:25`, and `initializeTestWorkManager` in three test Application
  classes (`TestStadiumEventsApplication.kt:16`, `ClockedApplication.kt:25`,
  `EveningWorkerCalmTest.kt:43`). Fix: a fixture in `core/reminders`.
- **D23 — nit, worth yes for three lines.** `app/build.gradle.kts:4` applies `kotlin.serialization`
  with no `@Serializable` in `app/src/main`; `:33` `androidx.dataStore.preferences` and `:35`
  `androidx.glance.material3` are never imported in `app/src/main` (`:core:platform` already gives
  DataStore as `api`). Fix: drop the three lines, and check the release build still starts.
- **D24 — nit, worth no.** `tools/generate_icon.py:47` `main()`.
- **The reminder chain (in the duplicates list, not in crosscut.md) — nit, worth no.**
  `evening/EveningScheduler.kt:18-23` and the worker's `try/finally` (`evening/EveningWorker.kt:21-31`)
  follow the same pattern as christmas-countdown's on core `LilloSchedule`; what is left per app is
  four lines.
- **`runCatchingCancellable` (single-user core API) — none.** Its only app call is
  `data/FeedRepository.kt:62`. The rule in CLAUDE.md asks every app to use it around suspend calls,
  so it stays in core.

Specific to this app:

- **R1 — nit, worth yes.** `apps/stadium-events/tools/compose_widget_screenshot.py:65-70` `rounded()`
  is `scripts/store_assets.py:80-85` line for line. Fix: import it from `store_assets`.
- **R2 — nit, worth yes.** `domain/Feed.kt:24` `STADIUM_URL` has no reader. Fix: delete it.
- **R3 — none today.** `data/FeedRepository.kt:20-47` `HttpFeedFetcher` (a bounded plain GET with a
  user agent) is the only network code in the Kotlin apps. A second app that downloads a file
  should move it to `core/platform`.
- **R4 — should-fix with B1.** The "reminders are off" prompt exists only in christmas-countdown
  (`ChristmasApp.kt:81-94`); B1 makes it a second copy. Fix: move it to `core/reminders` (state) and
  `core/designsystem` (the card) in the same change, and switch both apps.
- `IsoDateSerializer` (`domain/Feed.kt:121`), `JaleoTexts` and the Glance widget have no second user
  in the repo: they stay.

## Specs and tests

Already corrected (`openspec/specs/stadium-events/`):

- `answer`: new requirements "The answers follow the date" (`backInTheAppOnANewDayTheAnswersMoveOn`)
  and "The widget is offered until one is placed" (the four widget-offer ViewModel tests and the four
  widget screenshots); the texts scenario names `aMatchWithNoTimeAndNoCompetitionReadsCleanly`; "The
  first open answers tomorrow" had a scenario and no statement, now it has one; the event-day
  scenario names `busyToday` and `busyTodayLandscape`, the only tests that show the "¿Hay jaleo?"
  question; the header lists `JaleoThemeTest` and `JaleoScreenshotTest`.
- `feed-and-reminders`: the tolerant-reading requirement now states the size limits, with a bounds
  scenario naming the three tests that already proved them, and a scenario for the real file; the
  download requirement names both `FeedRepositoryTest` tests (a cancelled download is not offline);
  the stored-state scenario names the two new tests; the header lists `FeedRepositoryTest` and
  `JaleoTextsTest`.
- New tests: `JaleoTest.theFeedTheSitePublishesReadsAsItIs` (an excerpt of the published file: a
  fixed match, an unfixed one with `"time": null`, the final, a tour with a night off);
  `StoredStateTest.theStateTheCurrentAppWritesStillReads` (every field of today's state by name, the
  earlier test pinned 1.1's shape only); `StoredStateTest.theDayLastRemindedIsWrittenAsAnIsoDate`
  (the spec said "stored as an ISO date" and the only test decoded it).

For phase 2:

- **S1 — should-fix, worth yes.** `answer` says "The home-screen widget SHALL follow the phone's
  mode", and `DESIGN.md` says the same, but the widget has one look: its backgrounds are only in
  `res/drawable/` (no `-night` folder anywhere in `res/`) and its text is always `Ink`
  (`widget/JaleoWidget.kt:86`). Owner's call: keep one look and fix the spec and DESIGN.md, or add
  night drawables. No test covers either.
- **S2 — nit, worth yes.** The widget's content (`widget/JaleoWidget.kt:43-79`: "Open the app"
  before the first download, calm, "Maybe a match", the Today/Tomorrow label) has no test beyond
  `Jaleo.headline`. Fix: a Glance unit test (`glance-appwidget-testing`) for the four states.
- **S3 — nit, worth yes.** "Both go on the same channel with the same id, so the morning's replaces
  a stale 'Mañana'" (`feed-and-reminders`) is checked only for the evening's channel
  (`EveningWorkerBusyTest.kt:53`). Fix: one worker test that shows the evening's, then the morning's,
  and finds a single notification.
- **S4 — nit, worth low.** `theNotificationsQuestionIsAskedOnce` proves only the stored flag; that
  the system dialog is not shown again, and that Android 12 and older never ask, have no test. With
  B1, a flow test of the denied state.
- **S5 — nit, worth low.** `EveningWorkerCalmTest` and `EveningChainTest` run on the real clock and
  a feed around `LocalDate.now()`; between 09:00 and 19:00 and at night they exercise different
  branches of `Jaleo.reminder`. Fix: move them to `ClockedApplication`.
- **S6 — nit, worth low.** Screenshots `maybe`, `final`, `offline`, `busy_dark` and `busy_es` have no
  `+land` twin, and the loading card (first open, still downloading) has no shot. CLAUDE.md asks
  for upright and landscape.
- **S7 — nit, worth yes with B3 and B4.** Tests for the stale offline footer and for the Retry
  feedback.

## Docs left

Already corrected: `OPERATIONS.md` (the feed's `version` is not read by the app, and the limits; the
capture script's agenda date; the core test tags `widget_card`, `widget_add`, `about_sheet`);
`DESIGN.md` (the dark values of Text, Busy, Max and Calm); the docstring of
`tools/generate_icon.py` (the app's name).

Left for phase 2 (main source):

- `domain/Feed.kt:15` says the feed is built by `tools/stadium_events.py`; it is
  `scripts/stadium_events.py` in `jorgelillo7.github.io`. nit.
- `app/src/main/res/values/strings.xml:25` and `values-es`: the plural is named `days_in_a_row`, but
  a tour's nights need not be in a row (Harry Styles: 30 and 31 July, 2 August); the text itself
  ("3 days") is right. nit, worth low: rename to `days_count`.
- S1's `DESIGN.md` line waits for the owner's call.

## Factory evidence

From core and the factory:

- **Theme and window:** `installLilloWindow`, `startsDark`, `setLilloContent(light, dark)`,
  `LilloStyle`, `lilloIsDark`, the splash through core's `installSplashScreen`.
- **Design-system parts:** `LilloPage` (no title, actions), `LilloAboutSheet` with appearance and
  language, `LilloWidgetCard`, `LilloIllustration`, `LilloSectionTitle`, `accentEdge`.
- **Platform and reminders:** `JsonStore` (with `decodeStored` for the stored-format tests),
  `LilloToday`, `AppWidgetPins`/`WidgetOffer`, `LilloLinks`, `runCatchingCancellable`,
  `LilloSchedule` (`at`/`ensure`), `LilloNotifications` and `LilloChannel`, the WorkManager keep rule
  from `:core:reminders`' consumer rules.
- **Backup rules:** `lillo_backup_rules`, `lillo_data_extraction_rules`.
- **Convention plugins:** SDK levels, signing, R8, Play Publisher, screenshots with the accessibility
  checks, the baseline profile module.
- **Shared test helpers:** `captureScreenshot`, `MainDispatcherRule`, `StoreTimeout`, `awaitMatching`.
- **Shared scripts:** `smoke_lib.sh`, `capture_lib.sh`, `store_assets.py`, `icon_lib.py`, `art_lib.py`.

Hand-written here that a factory should provide:

- **Tests:** the About strings (D11), the light/dark wrapper (D14), the per-test SDK config (D15),
  the WorkManager clock and a test Application per clock (D16); every worker test needs its own
  class because DataStore opens once per process.
- **Permission flow:** each app with reminders writes its own ask-once logic and its own (or no)
  "reminders are off" state (B1, R4).
- **Widget store shot:** `compose_widget_screenshot.py` redraws the widget by hand because a
  launcher cannot be made to place one; a second app with a widget would copy it (R1 is the first
  piece to share).
- **Baseline profile:** startup only (`baselineprofile/.../Profiles.kt:6`, "One screen: startup is
  the whole journey"). Fair for one screen; the factory gives no default.

## Not read in detail

`tools/art/illustrations.py` beyond its pieces and `run` call, `tools/generate_store_assets.py`,
the baseline profile files under `app/src/release/generated/`, and the store images. Every test a
scenario names was read.
