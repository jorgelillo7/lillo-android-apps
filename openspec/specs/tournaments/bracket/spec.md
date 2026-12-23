# Capability: bracket

Casual knockout tournaments for any number of players: a seeded bracket with byes, the
best-of series per match, a two-sided layout, and the champion's path.

- **Source:** `apps/tournaments/domain/` (`Bracket`, `BracketLayout`, `Model`, `Tournaments`),
  `apps/tournaments/app/` (`TournamentsViewModel`, `ui/setup/`, `ui/tournament/`)
- **Verified by:** `apps/tournaments/domain/src/test/` (`BracketTest`,
  `LayoutStatsLibraryTest`), `apps/tournaments/app/src/test/`
  (`TournamentFlowTest`, `ResultSheetTest`, `TournamentScreensScreenshotTest`,
  `NewTournamentScreenTest`, `CelebrationTest`, `TournamentsViewModelTest`)

---

### Requirement: Any number of players fit a bracket with fair byes

The bracket SHALL be the smallest power of two that fits the players (`Bracket.size`),
with `Bracket.rounds` rounds, seeded in the standard order so the best seeds meet last.
Every player SHALL appear exactly once in the first round, no match SHALL be two empty
places, the byes SHALL number the bracket size minus the players, and the bracket SHALL
hold size − 1 matches. With six players the byes go straight to the semifinals.

Casual groups are never a power of two, and a bye that plays a bye would stall a round.

#### Scenario: size, seeds and byes
- **WHEN** 1, 2, 3, 5, 8, 11 and 16 players are sized **THEN** the brackets are 2, 2, 4, 8, 8, 16 and 16, with 3 rounds for 6 players and 4 for 11
- **WHEN** an eight-slot bracket is seeded **THEN** the order is 1, 8, 4, 5, 2, 7, 3, 6
- **WHEN** any number from 2 to 33 players is drawn **THEN** the first round has size/2 matches, none empty, each player once, size − n byes, and size − 1 matches overall
- **WHEN** six players are drawn **THEN** the two byes are exactly the players in the semifinals, each semifinal having one place filled and no result yet
- *Verifies:* `sizesAndRounds`, `standardSeedOrder`, `everyPlayerOnceAndNoByeAgainstBye`,
  `sixPlayersByesGoStraightToSemis`

### Requirement: Results advance winners, and a changed result clears what followed

Recording every pending match SHALL crown the final's winner as champion and finish the
tournament. Changing an earlier result SHALL clear the downstream matches' scores and
comments and the champion, and put the new winner in the next round. A match SHALL be won
by whoever reaches the majority of its best-of 1, 3 or 5. The random draw SHALL be
redoable only before any result is recorded.

A result edited under later rounds would leave a bracket nobody actually played.

#### Scenario: advancing and editing
- **WHEN** 11 players play every pending match 2–1 **THEN** the final's first player is the champion and the tournament is over
- **WHEN** a four-player bracket is played to its champion and a semifinal result is then reversed **THEN** the final holds the other semifinalist with 0–0, no comment and no champion
- **WHEN** a best-of-1 match is recorded 1–0, a best-of-5 match 2–1 and then 2–3 **THEN** the first has a champion, the best-of-5 has none after 2–1 and the second player after 2–3
- **WHEN** a tournament has no results **THEN** it can be redrawn, which changes the matches; after one result it cannot
- **WHEN** a result is entered **THEN** best of 1 offers no score, best of 3 offers 2–0 and 2–1, best of 5 offers 3–0, 3–1 and 3–2 (never 3–3), and a Swiss draw in best of 3 offers 0–0 and 1–1
- **WHEN** a tournament is changed (a result, a cleared result, a new Swiss round) **THEN** its revision goes up by one each time, and a shared copy keeps its day, revision and champion
- **WHEN** the result of a semifinal whose final has a score is edited **THEN** the warning that later matches are cleared shows only once the other player is picked as winner; until then the sheet says clearing the result clears them
- *Verifies:* `theClearsWhatFollowedWarningShowsOnlyWhenTheWinnerChanges`, `playingItOutCrownsAChampion`, `changingAnEarlierResultClearsWhatFollowed`,
  `bestOfOneAndFive`, `redrawOnlyBeforeResults`, `theScoresOfferedFollowTheBestOf`,
  `bestOfThreeOffersTwoScores`, `bestOfOneHasNoScoreToPick`, `aSwissDrawOffersLevelScoresOnly`,
  `everyChangeBumpsTheRevision`
### Requirement: A second tap on a step already taken changes nothing

"Pair round N", "Start top N", undoing pairings and the redraw SHALL leave the tournament as it
is when they are no longer allowed: a double tap sends the change twice, and the second one
lands after the first.

#### Scenario: double taps
- **WHEN** a round is paired, then paired again; undone, then undone again; the cut started, then started again; a played knockout redrawn **THEN** each second change returns the tournament unchanged
- **WHEN** two "pair the next round" changes reach the ViewModel in a row **THEN** one round is paired and the revision goes up once
- *Verifies:* `aSecondTapOnAStepAlreadyTakenChangesNothing`, `aDoubleTapOnPairNextRoundPairsOnce`

### Requirement: The champion is celebrated once

Confetti and a long-press buzz SHALL mark a champion decided while the tournament is on screen,
not one already decided when it opens, and not again when the screen is recreated (rotation).

#### Scenario: celebrating
- **WHEN** a two-player final gets its result while shown, then the screen is recreated **THEN** the phone buzzed once
- **WHEN** the final's result is then cleared and entered again **THEN** the phone buzzes a second time
- *Verifies:* `theChampionIsCelebratedOnceNotAgainWhenTheScreenIsRecreated`

### Requirement: The two-sided layout and the champion's path

For three rounds the layout SHALL have 5 columns and 2 rows with 7 cells, the first-round
cells split into a left and a right side, the semifinals one column in from each end and
the final in the middle column with the centre side. A bracket of a single round (just a
final) SHALL have one column. The champion's path SHALL be the matches the champion won:
three of them in an eight-player bracket.

#### Scenario: layout
- **WHEN** three rounds are laid out **THEN** there are 5 columns, 2 rows and 7 cells, with left and right sides, semifinals in columns 1 and 3 and the final in column 2
- **WHEN** only a final exists **THEN** the layout has one column
- **WHEN** an eight-player bracket is played out **THEN** the champion's path has three matches, one per round, the last being the final
- *Verifies:* `twoSidedLayoutForEightPlayers`, `aFinalAloneIsCentred`,
  `championPathEndsAtTheFinal`
### Requirement: A phone upright reads the bracket one round at a time

On a window narrower than 600dp that is neither short nor wide (a phone held upright), the bracket SHALL
show one round at a time: a tab per round over full-width match cards, opening on the
earliest round with a match ready to play, else the last. Landscape screens and tablets SHALL
keep the whole two-sided bracket, fitted, with zoom.

#### Scenario: round by round
- **WHEN** a four-player knockout is created, its first round played, then the final **THEN** the round to show is 1, then 2, and stays 2; a league without a knockout has none
- **WHEN** an eight-player knockout with two results is shown on a phone upright, in both looks **THEN** it opens on the quarterfinals, one card per match; once the quarterfinals are complete it opens on the semifinals
- **WHEN** the same knockout is shown in landscape **THEN** the whole bracket shows, fitted
- *Verifies:* `theRoundToShowIsTheOneBeingPlayed`, `bracketRoundByRound`, `bracketRoundByRoundLight`,
  `bracketFittedInLandscape`, `aPhoneUprightOpensTheBracketOnTheRoundBeingPlayed`,
  `aPhoneUprightOpensTheBracketOnTheNextRoundOnceOneIsComplete`,
  `landscapeShowsTheWholeBracketFitted`

#### Scenario: the bracket with large fonts
- **WHEN** the phone's font is at 200 % **THEN** the cards grow with it and both names read whole in height, round by round and in the fitted bracket
- *Verifies:* `bracketLargeFont`, `bracketLargeFontLandscape`

### Requirement: Wide screens show the matches beside the bracket

A wide window (a tablet in landscape, an unfolded phone) SHALL show the match list in a pane of its own
with the bracket beside it (for a knockout); a tablet held upright SHALL use the phone layout, one tab at
a time. Where the pane beside the matches is narrower than 540dp, as on a foldable, the bracket SHALL read
one round at a time. Folding and unfolding SHALL keep the matches' scroll and an open question. Picking the matches' tab SHALL open them at the first round that still needs results.

#### Scenario: two panes
- **WHEN** a played eight-player knockout is shown on a tablet in landscape **THEN** the matches and the bracket show side by side
- **WHEN** it is shown on a tablet held upright **THEN** the phone layout shows, with its tabs
- **WHEN** it is shown on a foldable's square inner screen **THEN** the matches show beside the bracket, one round at a time
- **WHEN** the matches are scrolled, or a player's "leaves" question is open, and the phone is unfolded and folded again **THEN** they still are
- **WHEN** the first round is entered from the bracket and the matches' tab is picked **THEN** they open at the second
- *Verifies:* `tournamentTablet`, `tournamentTabletUpright`, `aTabletInLandscapeShowsTheMatchesBesideTheBracket`,
  `aTabletUprightShowsOneTabAtATime`, `aSquareInnerScreenReadsTheBracketRoundByRound`, `tournamentOnAWideInnerScreen`,
  `theMatchesKeepTheirScrollOnceUnfoldedAndBack`, `aQuestionAboutAPlayerIsStillOpenOnceUnfoldedAndBack`,
  `theMatchesOpenAtTheRoundNowPending`

### Requirement: Setting up a tournament

A new tournament SHALL take its players from a typed or pasted list split at commas and
semicolons, SHALL refuse a name already in (ignoring case and surrounding spaces) with a
message, and SHALL store its name, game and player names trimmed. A pasted list that would pass
64 players SHALL add who fits and say how many were left out. A Swiss SHALL play at most
n − 1 rounds (n for an odd field), and a top cut SHALL be dropped unless it is smaller than the
field; the rounds and cut shown SHALL be those, for the field as it is now.

#### Scenario: players and settings
- **WHEN** "Ann, Bob;Cat, ann" is added and Start is tapped **THEN** Ann, Bob and Cat are in, "ann" is refused with a message, and the tournament has those three players
- **WHEN** a tournament is created with spaces around its name, game and player names **THEN** they are stored trimmed
- **WHEN** a four-player Swiss asks for 10 rounds and a top 4, and a five-player one for 10 rounds and a top 2 **THEN** the first gets 3 rounds and no cut, the second 5 rounds and its top 2
- **WHEN** 66 names are pasted **THEN** the message says 2 were left out, and the tournament has 64 players
- **WHEN** eight players get five rounds and a top 4, then four are removed **THEN** the screen shows 3 rounds and no cut, + stays at 3, and Start creates 3 rounds and no cut
- *Verifies:* `aPastedListAddsEveryoneOnceAndStartCreatesTheTournament`,
  `aNewTournamentTrimsItsTextsAndFitsItsSwissSettings`, `aPastedListPastSixtyFourSaysHowManyWereLeftOut`,
  `theRoundsAndCutShownFitTheFieldAsItIsNow`

### Requirement: A knockout can be played from creation to champion

Through the real app, a user SHALL be able to create a knockout, record every match from the
matches tab and see the champion, with the tournament stored on the phone.

#### Scenario: the flow
- **WHEN** a user creates "Smoke cup" with Ann, Bob, Cat and Dan, starts it and records the three matches in the matches tab **THEN** the champion is shown and one tournament named "Smoke cup" is stored
- *Verifies:* `aKnockoutFromNewTournamentToChampion`
