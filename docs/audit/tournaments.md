# tournaments audit: open work

This file is the review's open work for tournaments ("¿Solo quedará uno?"); it is deleted when
phase 2 lands. Paths are relative to `apps/tournaments/` unless they start at the repo root.
Each entry: where, the failing scenario, severity (blocker / should-fix / nit), worth it, the fix.

## Bugs

No blocker. Five should-fix: a crash on a double tap (B1), rematches when a Swiss runs more rounds than recommended (B2),
a top cut that keeps stale seeds (B3), a crafted link that hangs or crashes the tournament screen
(B4), and a link's results dropped when both phones made one change each (B5). The rest are small.

- **B1** `app/.../ui/tournament/TournamentScreen.kt:288-301` with `domain/.../Tournaments.kt:85,110`
  and `app/.../ui/TournamentsViewModel.kt:54-56,99-104`. A double tap on "Pair round N" (or
  "Start top N") sends two changes before the screen recomposes. DataStore runs them one after the
  other, so the second `pairNextRound` sees the round just paired, unplayed, and its
  `check(canPairNextRound(t))` throws inside `JsonStore.update` in `viewModelScope`, which nothing
  catches: the app crashes. A throwaway ViewModel test with two `change { pairNextRound(it) }`
  calls in a row got `IllegalStateException: round not finished` uncaught on a dispatcher thread,
  which on a phone kills the process. The probe queued both changes directly; that a real double
  tap lands inside one store write is likely but not measured. `LilloBigButton` does not debounce; `TournamentsApp.kt:90` already
  guards the same race for Start. should-fix; worth yes. Fix: make both changes no-ops when they
  are no longer allowed (`if (canPairNextRound(it)) pairNextRound(it) else it`), and the same for
  `startTopCut`, `unpairLastRound` and `draw`.
- **B2** `domain/.../Swiss.kt:97-104` with `app/.../ui/setup/NewTournamentScreen.kt:244`. Setup lets
  a Swiss run up to n − 1 rounds. The bye is fixed before pairing, each round is paired greedily,
  and when no pairing without a rematch remains it falls back to `pool.chunked(2)` with no word.
  With random 2–0 results, 6 players repeat a match in 44–48 of 300 seeds from round 4, so already
  with 4 rounds (3 recommended). 7 to 12 players do the same from about n − 2 rounds (21 to 54 of
  300 seeds). At the recommended rounds no rematch showed in 300 seeds for 3 to 16 players, with or
  without draws. The spec promises no rematch only over the recommended rounds; setup offers more.
  should-fix; worth yes. Fix: when the rounds exceed the recommended count, pair so that later
  rounds can still avoid rematches (circle method for small fields, or a search that keeps a
  rematch-free completion), choosing the bye in that search; say so when a rematch cannot be
  avoided. The backtracking also blows up on big
  fields with many rounds: at 64 players and 63 rounds (random results, 3 seeds), pairing rounds
  23 to 27 took from 0.2 to 17 s each on a desktop JVM, and each run then stalled past 20 s on
  round 25, 27 or 28. It runs inside the store update, so that save never lands and every later
  change queues behind it. Nobody needs 25 rounds for 64 players (6 are recommended), so this
  part is nit; worth it only together with the pairing rewrite.
- **B3** `app/.../ui/tournament/Matches.kt:130` and `domain/.../Tournaments.kt:53-69`. Swiss results
  stay editable after the top cut has started (`canUnpairLastRound` checks `eliminationRounds == 0`;
  `record` does not). An 8-player Swiss with a top 4: after the cut starts, a corrected round-3
  result moves the 5th player above the 4th. The standings tab now draws the gold cut line under
  the new 4th, while the semifinal still holds the old one. The "clears what came after" warning
  covers knockout matches only (`Matches.kt:256-261`). Editing an earlier Swiss round after the
  next one was paired keeps the old pairings too, as in organised play. should-fix; worth yes.
  Fix: once the cut exists, warn in the result sheet; while the cut has no result, re-seed it from
  the new standings.
- **B4** `domain/.../Share.kt:36,53` with `domain/.../BracketLayout.kt:23-45`,
  `app/.../ui/tournament/BracketView.kt:121` and `Export.kt:97`. A link is untrusted input
  (`Share.kt:19-23`), but `isWellFormed` accepts any round up to 64 for knockout matches too, while
  a real bracket has at most 6. A crafted link with one knockout match at round 25 decodes and is
  stored. The import opens it (`TournamentsApp.kt:68`) on the bracket tab (`TournamentScreen.kt:81`),
  and `BracketLayout.of(25)` builds 2^24 first-round cells: an ANR or out-of-memory. Opening it again
  from the home does the same, and delete lives only in that screen's menu, so the entry cannot be
  removed short of clearing the app's data. A link whose matches repeat a (stage, round, slot)
  also passes, and those triples are `LazyColumn` keys (`Matches.kt:105`, `BracketView.kt:326`):
  Compose throws on the duplicate key. should-fix (needs a crafted link); worth yes. Fix: in
  `isWellFormed`, bound knockout rounds by `Bracket.rounds(players)`, Swiss rounds by
  `swissRounds`, each slot by its round's size, and require unique (stage, round, slot).
- **B5** `domain/.../Library.kt:28-32`. Two phones import the same tournament at revision 5. Each
  enters a different result, so both reach revision 6. When B's link reaches A, the revisions are
  equal and the copies differ: `import` answers NEWER_HERE, the toast says "Your copy has more
  recent results: kept yours" (`strings.xml:33`), and B's result is dropped with no dialog. The
  ask-before-replacing dialog exists for this case but only opens on a higher revision
  (`replacedBy`, `Library.kt:40`). should-fix; worth yes. Fix: treat an equal revision with
  different content as divergent and offer the Replace dialog.
- **B6** `app/src/main/AndroidManifest.xml:33`. A bare `https://jorgelillo7.github.io/t/` (no code)
  opens the app and toasts "That isn't a tournament link (or it got cut off)" (`import_invalid`):
  `sharedText()` passes the URL and `codeFromLink` returns null. Nobody shares a bare `/t/`. nit;
  worth no.
- **B7** `app/.../ui/setup/NewTournamentScreen.kt:114,240-245,262` against `domain/.../Tournaments.kt:30-31`.
  Setup and `create` disagree once players are removed. Rounds set by hand stay on screen
  (5 shown, 3 created, after going from 8 players to 4). A top cut that no longer fits stays
  selected but disabled, and `create` drops it with no word. The + button stops at n − 1, while
  `create` allows n for an odd field. nit; worth yes. Fix: derive the shown rounds and cut from
  the current field with the same rule `create` uses.
- **B8** `app/.../ui/setup/NewTournamentScreen.kt:109`. A pasted list that would pass 64 players
  is cut silently. nit; worth low. Fix: say how many were left out.
- **B9** `app/.../ui/tournament/TournamentScreen.kt:95-98`. `championAtOpen` is saved across
  recreation while `celebrate` is recomputed, so a champion decided while watching fires the
  confetti and the long-press haptic again on every rotation of that screen. nit; worth low. Fix:
  save that the celebration happened.
- **B10** `app/.../ui/tournament/Export.kt:34-37` with core `Sharing.kt:41-44`. "Export image"
  draws and PNG-compresses on the main thread: a 64-player bracket is 3696 × 2536 px (about 37 MB
  ARGB). nit; worth low. Fix: build the bitmap off the main thread.
- **B11** `app/.../ui/tournament/Matches.kt:256-261`. The warning "Changing this result clears the
  matches that came after it" shows whenever a later match has a score. If only the score changes
  and the winner stays, `Bracket.advance` clears nothing (`Bracket.kt:60`). nit; worth low. Fix: show it
  only when the picked winner differs from the stored one.

## Reuse and moves

From `docs/audit/crosscut.md`:

- **D11** about strings `app/src/main/res/values/strings.xml:23,24,145` (+es) and
  `ui/home/HomeScreen.kt:269-282` rebuilding `AboutTexts`. should-fix low; worth yes, with every
  app. Fix: core `lillo_about_*` defaults. Same block, line 281: `playStore("com.jorgelillo.tournaments")`
  hard-codes the package (crosscut "Smaller nits"); use `BuildConfig.APPLICATION_ID`.
- **D12** `action_cancel` (`strings.xml:18`, +es), used at `NewTournamentScreen.kt:386`,
  `HomeScreen.kt:264` and `TournamentScreen.kt:241`, repeats core `lillo_cancel`. nit; worth yes.
- **D13** `TournamentFlowTest.kt:40-43` `tap(tag)`. nit; worth yes with the core helper.
- **D14** `TournamentScreensScreenshotTest.kt:66-69` `shot(name, dark)`. nit; worth yes with core
  `captureLightDark`.
- **D15** `@Config(sdk = [36])` in `TournamentFlowTest.kt:35`, `ResultSheetTest.kt:23`,
  `TournamentScreensScreenshotTest.kt:35` (and the new `NewTournamentScreenTest`). nit; worth yes
  with the convention plugin.
- **D24** `tools/generate_icon.py` `main()`. nit; worth no.

Duplicates seen across apps, not listed in `crosscut.md`:

- **Link intake** `MainActivity.kt:25,31-39` (`savedInstanceState == null`, `onNewIntent`,
  `sharedText()`), the same lines as slipper's. nit; worth no (six lines on core `sharedText()`).
- **Share-link wrapper** `domain/.../Share.kt:15-67` wraps core `ShareLink` with its own `isWellFormed` and
  `sendableLink`, like whos-lying's and slipper's. nit; worth no (each validates its own model). A
  shared `ShareLink(serializer, path, isValid)` would make B4's kind of check harder to forget.
- `ui/Common.kt:25` `today()` against core `LilloToday` (left unverified by the cross-cutting
  review): `LilloToday` is a date flow that moves on at midnight for screens left open; setup only
  needs one read for its default day. Not a duplicate; worth no.

Missed by the cross-cutting audit:

- **R1** `ui/home/HomeScreen.kt:235-266` `ImportDialog` is whos-lying's `PackImportDialog`
  (`apps/whos-lying/.../ui/screens/PackScreens.kt:418-447`) with other strings, tags and colours:
  title, help text, a 4-line field with the link as placeholder, Import enabled when not blank,
  Cancel. A second copy, so it belongs in core. should-fix low; worth yes. Fix: a core
  `LilloLinkImportDialog(title, body, placeholder, onImport, onDismiss)` used by both.
- **R2** `ui/tournament/ShareSheet.kt:67-88` (QR when the link is under `QR_MAX_CHARS`, its help
  line, a "send link" button through `shareText`) matches whos-lying's pack share
  (`PackScreens.kt:405-414`). nit; worth yes together with R1.
- **R3** `ui/tournament/TournamentScreen.kt:226-244` the delete confirmation is the same
  Delete/Cancel `AlertDialog` as decision-wheel's (`EditScreen.kt:162-175`, without a title).
  nit; worth low.
- **R4** `ui/setup/NewTournamentScreen.kt:342-366` `Segmented`, a single-choice row with tags per
  option; core's About sheet builds its own appearance row the same way. nit; worth low.
- **R5** `app/build.gradle.kts:32` declares `androidx.dataStore.preferences`, which the app never
  imports (core `platform` exposes it with `api`). nit; worth yes (one line).

## Specs and tests

Already corrected (`openspec/specs/tournaments/`):

- `sharing-and-stats`: the requirement said a link for any played tournament is under 1,000
  characters. `smallEnoughForAQrCode` proves it for 16 players; a played 64-player knockout is
  1,208 characters (`sixtyFourPlayersStillFitAQrCode` prints it). The requirement now says
  16 players.
- New scenarios for tested but unreferenced behaviour: a link that names a missing player, or
  carries more than the app creates, is refused, and everything the app makes passes
  (`aLinkWhoseMatchNamesAMissingPlayerIsRefused`, `aLinkBeyondWhatTheAppCreatesIsRefused`,
  `everyTournamentTheAppMakesIsWellFormed`). The released stored format still reads
  (`theLibraryTheReleasedAppWritesStillReads`). Tablets show two panes in landscape and the phone
  layout upright (`tournamentTablet`, `tournamentTabletUpright`, which only record images, plus
  two new tests below).
- `bracket`: the requirement "A knockout can be played from creation to champion" had no statement;
  it now has one.
- `swiss`: the no-rematch requirement and scenario now say "over the recommended rounds", which is
  all `noRematchesAndOneByeEach` covers (B2).
- New tests that pin behaviour already shipped:
  - `aPhoneUprightOpensTheBracketOnTheRoundBeingPlayed`,
    `aPhoneUprightOpensTheBracketOnTheNextRoundOnceOneIsComplete` and `landscapeShowsTheWholeBracketFitted`:
    `bracketRoundByRound` and `bracketFittedInLandscape` only record images. These two check the
    tags: upright, round 1 selected with its four cards while it is played, round 2 with its two
    once round 1 is complete; the fitted bracket in landscape.
  - `aTabletInLandscapeShowsTheMatchesBesideTheBracket` and `aTabletUprightShowsOneTabAtATime`.
  - `aPastedListAddsEveryoneOnceAndStartCreatesTheTournament`: a pasted list adds everyone, and a
    repeated name (any case) is refused with a message.
  - `aNewTournamentTrimsItsTextsAndFitsItsSwissSettings`.
  - `theHomeListsTournamentsInProgressFirstThenTheMostRecent`.
  - `namesAndGamesUsedBeforeComeMostFrequentFirst`.

For phase 2:

- **S1** B2's fix needs a test over every round count from the recommended one to n − 1 (n for an
  odd field), at least 6 players with 4 rounds; `noRematchesAndOneByeEach` only runs the
  recommended count. should-fix; worth yes.
- **S2** B1, B3, B4 and B5 each need a test with their fix: a double `pairNextRound` change
  through the ViewModel, a Swiss edit after the cut, links with a round past the bracket or a
  duplicate match, and an equal-revision import that differs.
- **S3** Visible behaviour with no spec: the home summary (counts, next match, last champion,
  chips) and the empty home with its podium (`homePortrait`, `homeEmpty` only record images); the
  setup's known names and games as chips, the byes note, the date picker; the stats game filter;
  export as image (bracket, or standings before a bracket) and CSV; delete with its confirmation;
  the redraw and unpair menu items; the "clears what came after" warning; confetti and the haptic
  when the champion is decided while watching. nit; worth low each. A `home` capability would
  hold the first two.
- **S4** `TournamentFlowTest.kt:30-31`: one Robolectric test that opens `MainActivity` per module,
  because the DataStore file opens once per process (decision-wheel S4/F3).

## Docs left

Already corrected: `README.md` (how the bracket reads on a phone and where zoom is, "newest copy
wins" now asks first, the architecture row names core's `JsonStore`, `LilloQrCode` and sharing),
`OPERATIONS.md` (app test commands, the minSdk reason, the tablet captures, missing and wrong test
tags), `DESIGN.md` (zoom buttons only where the window is not short), the header of
`tools/smoke_test.sh` (it does not export an image) and the zoom comment in
`tools/capture_store_screenshots.sh` (a phone upright has no zoom buttons since 1.4).

Left as is:

- Store listing, both locales ("Pinch to zoom or turn the phone to see it whole" /
  "Amplíalo con los dedos o gira el móvil"): since 1.4 a phone upright shows one round at a time
  and pinching works only once turned. Shipped copy; change it with the next release's listing.
  nit.
- `app/.../ui/tournament/BracketView.kt:194` comment "Only in portrait": the buttons show where the
  window is not short (tablets), never on a phone upright, which reads round by round.
- `app/src/main/res/values/strings.xml:33` `import_newer_here` will be wrong for B5's case until
  that fix.

## Factory evidence

From the factory (core, convention plugins, shared scripts): theme and window (`LilloTheme`,
`installLilloWindow`, `setLilloContent`, `startsDark`, `LilloColors`), `LilloPage`,
`LilloBigButton`, `LilloSheet`, `LilloAboutSheet`, `LilloSummaryHero`, `LilloSectionTitle`,
`LilloIllustration` and `idleFloat`, `accentEdge`, `ConfettiBurst`, `isShortScreen` and
`isWideScreen`, `TestTagsAsResourceIds`, `LilloQrCode`; `JsonStore` (set-aside on unreadable data),
`sharedText`, `shareText`/`shareImage`/`shareFile`/`sharedCacheFile`, `LilloLinks`; `ShareLink`
from `core/sharelink`; build through the convention plugins (application, compose, screenshots,
baselineprofile, jvm library: SDK levels, signing, R8, Play Publisher); backup rules; tests through
`captureScreenshot`, `MainDispatcherRule` and `awaitMatching`; `smoke_lib.sh`, `capture_lib.sh`,
`store_assets.py`, `icon_lib.py`.

Hand-written that a factory should provide:

- **F1** `baselineprofile/.../Profiles.kt` overrides no `journeys()`: the profile covers startup
  only, not the tournament screen (bracket canvas, round pager, match list), although CLAUDE.md
  says each app profiles "its main journeys by test tag". should-fix; worth yes: open a tournament
  and switch tabs by tag. Same as decision-wheel F1: the factory should make `journeys()` required.
- **F2** Every link-sharing app hand-writes the same feature: the codec wrapper and its
  well-formedness check (where B4 slipped), the Activity intake, the paste dialog (R1),
  the share sheet (R2), the import toast and navigation (`ui/TournamentsApp.kt:55-71`) and the App
  Link filter (now checked by `scripts/check_app_links.py`). A core share-link feature with the
  filter written by the template would remove the copies.
- **F3** One flow test per module because of DataStore (S4); a core rule that gives each test its
  own store would let the journeys share a class (decision-wheel F3).
