# Capability: sharing-and-stats

A tournament travels to another phone inside a link or QR code with no server, the
library merges what comes back, and the hall of fame and CSV summarise past tournaments.

- **Source:** `apps/tournaments/domain/` (`Share`, `Library`, `Stats`),
  `apps/tournaments/app/` (`TournamentsViewModel`), `core/sharelink`
- **Verified by:** `apps/tournaments/domain/src/test/` (`ShareTest`,
  `LayoutStatsLibraryTest`), `apps/tournaments/app/src/test/` (`TournamentsViewModelTest`,
  `TournamentFlowTest`, `TournamentScreensScreenshotTest`, `StoredStateTest`)

---

### Requirement: The whole tournament fits a link and a QR code

A tournament SHALL be encodable into a link `https://jorgelillo7.github.io/t/#1…` whose
data is never sent to a server, decodable back to an equal tournament from the link, the
bare code, or the website's `?d=` form. A link for a played 16-player knockout with comments
SHALL be under 1,000 characters, and a played 64-player knockout SHALL stay under
`Share.QR_MAX_CHARS`. Empty
text, text that is not valid base64, a truncated code and a link to another site SHALL
decode to nothing. A link SHALL be offered only when this app reads it back; otherwise the
share sheet SHALL say the tournament is too big for a link and offer only the image and CSV.

#### Scenario: the codec
- **WHEN** a played tournament is encoded and decoded **THEN** it is equal
- **WHEN** the link of a played 16-player knockout is made **THEN** it is under 1,000 characters, and a played 64-player knockout stays under `QR_MAX_CHARS`
- **WHEN** the code is taken from the link, from the bare code and from a `?d=` website link **THEN** each decodes to the same tournament
- **WHEN** the text is empty, `1notbase64!!`, a code with its last 20 characters dropped, or an `example.com` link **THEN** the result is null
- **WHEN** a tournament carries a comment longer than the app allows **THEN** no link is offered, and the share sheet shows the too-big note with no send button and no QR, keeping the image; a played tournament offers both
- *Verifies:* `roundTrip`, `smallEnoughForAQrCode`, `sixtyFourPlayersStillFitAQrCode`,
  `linkAndBareCode`, `garbageIsNull`, `onlyATournamentTheOtherPhoneAcceptsCanBeSent`,
  `shareTooBigPortrait`, `shareTooBigLandscape`, `aSendableTournamentOffersItsLinkAndQr`,
  `shareSendableLandscape`

### Requirement: A link is checked before it is stored

A decoded link is untrusted input and is stored and drawn as is, so it SHALL be refused unless
every match names players of the tournament, the players are at most 64 with distinct ids, the
texts are no longer than the app lets anyone type, the best-of is 1, 3 or 5, and no score is
beyond the best-of. Each match SHALL sit in a place the tournament has: a knockout round its
bracket has (the field's, or the top cut's), a Swiss round within its rounds, a slot its round
has, one match per place, a draw only in Swiss, and a knockout either whole (every place of its
bracket) or, for a top cut not started, absent. The day SHALL be one a calendar shows (years 1
to 9999), the revision at most `Share.MAX_REVISION`, the Swiss rounds and cut within what setup
allows. Every tournament the app creates, and every step taken on it, SHALL pass, and links the
released app made SHALL keep decoding to the same tournament.

A knockout round past the bracket lays out 2^(round − 1) cells (an ANR), two matches in one
place crash the lists that key matches by place, and a day past year 999,999,999 crashes the
home: each would also stay stored.

#### Scenario: validating a link
- **WHEN** a link's match names a player id the tournament does not have **THEN** it decodes to nothing
- **WHEN** a link has 65 players, a name over `MAX_NAME`, a 500-character comment, a best of 4, duplicate player ids or a score of 99 **THEN** each decodes to nothing
- **WHEN** the app creates a played knockout, a nine-player Swiss with a top 4 and a 64-player knockout **THEN** each is well formed
- **WHEN** a link has a knockout round 25, a round or slot past its bracket, two matches in one place, a Swiss match in a knockout, a draw in a knockout, the largest day, the largest revision, Swiss rounds in a knockout or past the most, a Swiss round or slot past its own, a cut as big as the field, a knockout with a single match or one match missing, or a cut match in a Swiss whose cut is not whole **THEN** each decodes to nothing
- **WHEN** 300 tournaments of any size and either format take 200 random steps each (results, draws, corrections, cleared results, pairings, undone pairings, redraws, cuts) **THEN** every step is well formed
- **WHEN** codes made by the released app (knockouts of 3, 16 and 64, Swiss with a cut, an odd Swiss to its most rounds with draws, a Swiss edited after its cut) are decoded **THEN** each decodes to the same tournament, every field and default as the released app read it; the tournaments in the stored library a released version wrote are well formed too
- **WHEN** any number of a link (its cut, best of, rounds, revision, day, a player's id, a match's round, slot, players or wins) is negative or as large as an Int holds **THEN** it decodes to nothing at once, never in a loop that does not end
- *Verifies:* `aLinkWithAnAbsurdNumberIsRefusedAtOnce`, `anyNumberHasABracketSize`,
  `aLinkWhoseMatchNamesAMissingPlayerIsRefused`, `aLinkBeyondWhatTheAppCreatesIsRefused`,
  `everyTournamentTheAppMakesIsWellFormed`, `aLinkWithAMatchWhereNoTournamentHasOneIsRefused`,
  `everyStepTheAppTakesStaysWellFormed`, `linksTheReleasedAppMadeStillDecodeIdentically`,
  `theLibraryTheReleasedAppWritesStillReads`

### Requirement: Importing keeps the newest copy

A tournament arriving from a link SHALL be added if new, SHALL be offered as an update when its
`revision` (bumped on every change) is higher, or equal with other content (the user then
decides, see below), SHALL be reported as already up to date when identical and as "newer here"
when older. Opening the same link twice SHALL
update, not duplicate, and a broken link SHALL produce an event with no result and no id.
New ids SHALL be 10 characters and distinct, a change to a stored tournament SHALL apply
to it, a change to a deleted one SHALL be ignored, and delete SHALL remove it.

#### Scenario: importing
- **WHEN** a message containing a link is imported, then the same link, then the same tournament with a higher revision **THEN** the results are ADDED, ALREADY_UP_TO_DATE and UPDATED, all for the same id
- **WHEN** the link text is not a tournament **THEN** the event has no result and no id
- **WHEN** a tournament that came from a link is deleted and the app is then recreated, or reopened from Recents with that link **THEN** it does not come back, and the next link is imported as ever
- **WHEN** a tournament is added, updated, imported again older and imported again equal **THEN** the results are ADDED, UPDATED, NEWER_HERE and ALREADY_UP_TO_DATE
- **WHEN** 50 ids are minted **THEN** all are 10 characters and distinct
- **WHEN** a stored tournament is renamed and its game changed **THEN** both changes are stored; changing a missing one does nothing and deleting empties the library
- *Verifies:* `aDeletedTournamentStaysDeletedWhenTheAppIsRecreated`,
  `aLinkIsNotImportedAgainFromRecents`, `aSharedLinkIsImportedOnceThenUpdated`, `aBrokenLinkSaysSo`,
  `importKeepsTheNewestCopy`, `newIdsAreShortAndDistinct`, `aChangeAppliesToTheStoredCopy`

### Requirement: A newer copy replaces the one here only when the user says so

Revisions are counted on each phone, so a link's "newer" copy can lack results entered only on
this one, and two phones that each entered one result reach the same revision with different
results. A link carrying a higher revision of a tournament already stored, or the same revision
with other content, SHALL NOT be stored at once: it SHALL wait while a dialog shows the matches played in the link and on the phone,
and SHALL replace the stored copy only on "Replace". "Keep mine" SHALL leave the stored copy
exactly as it was and open it.

#### Scenario: asking before replacing
- **WHEN** only a newer copy of a stored tournament is offered **THEN** it is the one reported as replacing something; an equal or older copy, or an unknown tournament, replaces nothing
- **WHEN** two copies of one tournament each got a different result **THEN** at the same revision the other is offered for replacing, and Replace stores it as UPDATED, through the ViewModel too
- **WHEN** a newer copy is imported **THEN** nothing is stored or announced until the user answers; "Replace" stores it and reports UPDATED
- **WHEN** the user keeps the copy here **THEN** the stored tournament is unchanged and the event opens it
- **WHEN** a newer link is opened while the app runs and turned down, then opened again and accepted **THEN** the stored copy stays, then is replaced
- **WHEN** the dialog is shown upright and in landscape **THEN** it passes the accessibility checks
- *Verifies:* `aCopyAtTheSameRevisionWithOtherResultsIsOfferedForReplacing`,
  `aLinkWithOtherResultsAtTheSameRevisionAsksAndReplaces`, `onlyANewerCopyReplacesWhatIsHere`, `aSharedLinkIsImportedOnceThenUpdated`,
  `aNewerCopyCanBeTurnedDown`, `aNewerCopyFromALinkReplacesTheTournamentOnlyWhenConfirmed`, `replaceDialog`,
  `replaceDialogLandscape`

### Requirement: Stats match players by name, and every match exports as CSV

Across tournaments a player SHALL be matched by name ignoring case and surrounding
spaces (ids are per tournament), and stats SHALL be filterable by game, ignoring case. Players
SHALL rank by titles, then finals played, then match win rate; those level on all of it and on matches
played SHALL share their place and its medal. The
CSV SHALL carry one row per match with a field holding a comma quoted and an inner quote
doubled, and a text starting with `=`, `+`, `-`, `@`, a tab or a carriage return SHALL be written
with a leading `'`: names come from links, and a spreadsheet would run them as formulas.

#### Scenario: stats and CSV
- **WHEN** " pepe " in one tournament and "Pepe" in another are combined with three other names **THEN** there are four players, Pepe has two tournaments, the titles add up to two, and filtering by "pokémon" in lower case leaves one title
- **WHEN** a tournament named `Cup, 2026` has a comment `20 vidas a 0, "fácil"` **THEN** the first data row starts with `"Cup, 2026"` and ends with the comment quoted with its inner quotes doubled
- **WHEN** one player has a title and a final, another a title only, another a final only, another a better win rate and no final **THEN** they rank in that order, with titles, finals and win rate counted per player
- **WHEN** a tournament named `=1+1`, game `+Magic`, players `=HYPERLINK(…)` and `@Luis` and a comment `-gg` is exported **THEN** each of those cells starts with `'`, so a spreadsheet shows it as text instead of running it
- *Verifies:* `statsMatchPlayersByName`, `csvQuotesCommas`, `theHallOfFameRanksByTitlesThenFinalsThenWinRate`,
  `csvWritesFormulaLikeTextsAsText`

### Requirement: The library keeps reading and lists what matters first

The library stored by a released version SHALL keep reading after any change to the model. The
home SHALL list tournaments in progress first, then the most recent day. Names and games used before SHALL be offered most used first (matched ignoring case,
spelled as in the last tournament stored), with blank games left out.

#### Scenario: the stored library
- **WHEN** the JSON a released version wrote, with a played knockout and a Swiss with a draw and a top 2, is read **THEN** names, game, format, best-of, scores, comment, draw and cut come back
- **WHEN** a finished tournament is newer than two in progress **THEN** the home lists the two in progress first, the more recent of them on top, then the finished one
- **WHEN** "Ann" and "ANN" played in two tournaments, Bob and Cat in one each, and the games were "Magic", "magic", "Chess" and none **THEN** the names offered are ANN, Bob, Cat and the games magic, Chess
- *Verifies:* `theLibraryTheReleasedAppWritesStillReads`,
  `theHomeListsTournamentsInProgressFirstThenTheMostRecent`, `namesAndGamesUsedBeforeComeMostFrequentFirst`
