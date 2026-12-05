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
