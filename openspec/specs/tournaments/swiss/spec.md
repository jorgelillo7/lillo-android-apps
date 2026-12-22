# Capability: swiss

Swiss rounds: everyone plays every round against a similarly ranked opponent, with no
rematches over the recommended rounds and the last two counts setup offers, one bye per player, organised-play points and tie-breakers, and an optional
knockout of the best.

- **Source:** `apps/tournaments/domain/` (`Swiss`)
- **Verified by:** `apps/tournaments/domain/src/test/` (`SwissTest`, `SharedTitleTest`, `LeavingTest`,
  `NamesAndLeagueTest`), `apps/tournaments/app/src/test/` (`ResultSheetTest`, `MatchListTest`,
  `SetupAndSwissScreenshotTest`)

---

### Requirement: Rounds pair by ranking without rematches, one bye each

The recommended number of rounds (`Swiss.recommendedRounds`) SHALL be enough for one
undefeated player: 1 for 2 players, 2 for 4, 3 for 6 and 8, 4 for 11, 5 for 32. Over the recommended rounds, pairing SHALL never repeat a match, and with an odd number of players every round SHALL give one
player a bye, never the same player twice; with an even number there SHALL be none. A
bye SHALL count as a win (`Standings.WIN` points). A paired round with no result yet
SHALL be re-pairable, and once a result is in it SHALL NOT.

#### Scenario: pairing
- **WHEN** rounds are recommended for 2, 4, 6, 8, 11 and 32 players **THEN** the counts are 1, 2, 3, 3, 4 and 5
- **WHEN** 3 to 12 players play a full Swiss of the recommended rounds with five seeds each **THEN** no pair meets twice, each round has one bye for odd groups and none for even, nobody has two byes, and every player is in the standings
- **WHEN** a five-player round is played **THEN** the player with the bye has `Standings.WIN` points
- **WHEN** the next round is paired and untouched **THEN** it can be unpaired, back to round 1; once a result is recorded it cannot
- *Verifies:* `recommendedRounds`, `noRematchesAndOneByeEach`, `byeCountsAsAWin`,
  `unpairWhileTheRoundIsUntouched`

### Requirement: More rounds than recommended: by points, a rotation at the last two counts

Setup offers up to n − 1 rounds (n for an odd field, `Swiss.maxRounds`). For a Swiss not set to
the last two counts, pairing up to the recommended rounds SHALL be the released app's, pairing for pairing. Past them it SHALL still go by
points, with the bye chosen inside a search bounded to 50,000 steps, and
SHALL repeat a match or give a second bye only when that search finds no pairing that avoids both;
for fields it can search through (checked against every pairing for 5 to 10 players) that means
only when none exists. A Swiss set to the last two counts setup offers
(`Swiss.usesRotation`: n − 2 and n − 1 for an even field, n − 1 and n for an odd one) SHALL pair
every round after the first from a round-robin rotation (the circle method) seated from round
1's pairings, each round the unused rotation round whose pairs sit closest in the standings: no
pair SHALL meet twice and nobody SHALL get two byes. One whose rounds don't follow the rotation
(paired by an earlier version) SHALL go by points. Pairing SHALL return at once for the biggest
field, whatever its history, and a pairing that repeats an earlier match SHALL be marked as a
rematch in the match list.

Measured over 300 tournaments each, pairing by points leaves a rematch only at those two counts
(6 % of 8-player, 13 % of 12-player and 25 % of 16-player tournaments), while the rotation puts a
winner against a loser in round 2 in 41 to 95 % of them. A round runs inside the store update: a
search that grows with the history would stall every save.

#### Scenario: pairing past the recommended rounds
- **WHEN** 3 to 16 players play the recommended rounds, five seeds each, with random results and draws **THEN** every round pairs exactly as the released app paired it
- **WHEN** 5 to 10 players play a count past the recommended one and below the last two, twenty seeds each **THEN** a round repeats a match only when trying every pairing finds none without a rematch or a second bye
- **WHEN** 3 to 16 players play one of the last two counts, twenty seeds each **THEN** no pair meets twice, nobody has two byes and everyone is seated every round; for 8 players those counts are 6 and 7, for 6 players 4 and 5
- **WHEN** 64 players play 63 rounds (the rotation) and 61 rounds (by points) **THEN** each run takes well under 30 seconds, and the 63 rounds have no rematch
- **WHEN** a crafted link holds 62 rounds of 64 players all played across a group of 33 and one of 31 **THEN** the next round, which no pairing can give without a rematch, is paired in well under a second
- **WHEN** six players paired by the earlier greedy pairing, one rematch already in, ask for round 5 **THEN** it is paired with everyone seated
- **WHEN** the match list shows a Swiss round that replays an earlier match **THEN** that card, and only that one, says "Rematch"
- *Verifies:* `upToTheRecommendedRoundsPairingIsTheReleasedOne`, `extraRoundsAvoidARematchWhileAPairingWithoutOneExists`,
  `theLastTwoRoundCountsNeverRematch`, `sixtyFourPlayersPairQuicklyForEveryRound`,
  `aCraftedHistoryThatExhaustsTheSearchStillPairsQuickly`, `aTournamentPairedTheOldWayStillGetsItsNextRound`,
  `aRepeatedSwissPairingIsMarkedAsARematch`

### Requirement: Standings follow the organised-play rules

A win SHALL score `Standings.WIN` = 3 and a draw `Standings.DRAW` = 1. Ties SHALL break by
the opponents' match-win percentage, then the player's game-win percentage, then the
opponents' game-win percentage, each floored at one third. Without a cut the Swiss
SHALL end when no further round can be paired, and the leader SHALL be the champion, or, when the
top players are level on points and on all three tie-breakers, every one of them;
with a top cut the best SHALL be seeded into a bracket, first against fourth in the
semifinals of a top four, and the bracket's winner is champion.

#### Scenario: points and the leader
- **WHEN** a four-player round has one draw and one 2–1 result **THEN** the standings read 3, 1, 1, 0 with the 2–1 winner first and a game-win rate above 0.6
- **WHEN** a four-player Swiss without a cut plays its two rounds **THEN** there is no champion after the first, no further round can be paired after the second, and the leader is champion
- **WHEN** an eight-player Swiss with a top cut of four finishes **THEN** the top cut can start, seeds the first and fourth into the same semifinal, and the cut's winner is champion
- **WHEN** players are level on points **THEN** the opponents' match-win percentage decides before the game-win percentage, which decides before the opponents' game-win percentage, and a winless opponent counts as one third
- *Verifies:* `drawsAndTieBreakers`, `swissWithoutCutEndsWithTheLeader`,
  `topCutSeedsTheBestIntoABracket`, `tieBreakersInOrderWithAOneThirdFloor`

#### Scenario: a shared title
- **WHEN** a Swiss without a cut ends with two, four, six or eight players level on points and every tie-breaker **THEN** all of them are champions and share place 1, whatever order their names were typed in, and those level below share their place too (1, 1, 3, 3)
- **WHEN** a single tie-breaker separates them **THEN** there is one champion; **WHEN** there is a top cut **THEN** nobody is champion before the knockout and the places stay one each
- **WHEN** the title is shared **THEN** the tournament's banner (its summary line in landscape), the home's card and the exported image say "Shared title" with every name: up to eight on the screens and then "and N more", all of them on their own lines in the image. The home's one-line summary says how many share it. Each player has the title, and the same medal if level there too, in the hall of fame
- **WHEN** its CSV is exported **THEN** a last column `shared_title` names them; any other tournament's CSV has no such column
- *Verifies:* `twoPlayersWhoDrawShareTheTitle`, `everyoneLevelSharesItHoweverMany`,
  `theOrderTheNamesWereTypedInDecidesNothing`, `oneTieBreakerIsEnoughForASingleChampion`, `aTopCutStillPlaysForTheTitle`,
  `eachOneWhoSharesATitleHasItInTheHallOfFame`, `theCsvNamesWhoSharesTheTitleAndIsAsBeforeOtherwise`,
  `aSharedTitleIsCountedOnTheSummaryAndNamedOnTheCard`, `sharedTitle`, `sharedTitleLight`,
  `sharedTitleLandscape`, `sharedTitleHome`, `sharedTitleHomeLandscape`, `sharedTitleExportedImage`,
  `eightShareATitle`, `eightShareATitleLandscape`, `eightShareATitleHome`, `eightShareATitleHomeLandscape`,
  `aTitleSharedByMoreThanEightCountsTheRest`

#### Scenario: the table with large fonts
- **WHEN** the phone's font is at 150 % or more **THEN** the table keeps position, name and points on one line and puts the record and the tie-breakers under the name, nothing cut off
- *Verifies:* `standingsLargeFont`, `standingsLargeFontLandscape`

### Requirement: A Swiss result changed after the cut started keeps the cut true

Swiss results stay editable after the top cut starts. While no cut match has a result, a
changed Swiss result SHALL seed the cut again from the new standings; a cleared one SHALL take
the cut away until the Swiss is over again. Once a cut match has a result the cut SHALL stay as
it is. The result sheet of a Swiss match SHALL say which of the two applies.

#### Scenario: editing under the cut
- **WHEN** an eight-player Swiss with a top 4 has started its cut and round 1 is turned around **THEN** the semifinals hold the new first against the new fourth and the new second against the new third
- **WHEN** a Swiss result is then cleared **THEN** the cut is gone and cannot start until the result is back
- **WHEN** a semifinal has a result and a Swiss result changes **THEN** the semifinals stay as they were
- **WHEN** the result sheet opens on a Swiss match after the cut started **THEN** it says the cut is seeded again, or, once the cut has a result, that it stays
- *Verifies:* `aSwissResultChangedAfterTheCutSeedsItAgain`, `aSwissResultAfterTheCutStartedSaysItSeedsTheCutAgain`,
  `aSwissResultAfterTheCutHasResultsSaysTheCutStays`

### Requirement: A player can leave halfway

While some result is in and a Swiss still has a round to pair or a top cut to draw, a tap on a player in
the standings SHALL ask whether they leave. Whoever leaves SHALL keep their results and their place in the table, marked,
and SHALL NOT be paired from the next round on; the same tap brings them back. At least two players
SHALL stay. Whoever leaves keeps their points and MAY still win a Swiss or a league without a cut. Fields that
become odd have byes as usual, and a match SHALL be repeated only when no pairing of those left avoids it, whoever
has the bye; in a league (and any Swiss on the rotation)
whoever was to meet the one who left SHALL have the bye, so nobody meets twice. The top cut SHALL
take those still there, the next in the table for each one gone, and those who left only if there are too few; the
line under the cut SHALL be below the last who goes through, and the shared picture SHALL mark who left. A new draw has everyone.

Who left is stored as an added field: older stored tournaments and links read as before, and an
older app reads a newer link but pairs the player who left as if they were there.

#### Scenario: leaving and coming back
- **WHEN** the leader of eight leaves after round 1 **THEN** they are in no later round, keep their points and their row, each round has one bye and nobody has two
- **WHEN** one of four to nine players leaves a league after any round **THEN** no pair meets twice and everyone still there has met everyone
- **WHEN** a player who left comes back **THEN** the next round has them
- **WHEN** no result is in, no round is left to pair and no cut to draw, only two would stay or it is a knockout **THEN** leaving is not offered
- **WHEN** the second of eight leaves after the last round, before the top four is drawn **THEN** the fifth takes the place and the line goes under them; coming back gives it back; once the bracket is drawn neither is offered
- **WHEN** 4 to 8 players lose one or more after round 1, 40 draws each **THEN** a round repeats a match only when trying every pairing and every bye finds none without one
- **WHEN** the leader of a league leaves and nobody reaches their points **THEN** they are the champion
- **WHEN** the first of a Swiss with a top four has left **THEN** the cut is made of others; with too few left it is still whole
- **WHEN** a tournament someone left is sent as a link **THEN** it reads back equal; a link naming a player who is not there, one twice, too many, or anyone in a knockout is refused
- **WHEN** a name in the standings is tapped **THEN** a question comes first, and only its confirm button changes anything
- *Verifies:* `whoLeavesIsNotPairedAgainAndKeepsWhatTheyDid`, `aLeagueGoesOnWithoutARematch`,
  `whoComesBackIsPairedAgain`, `leavingIsOnlyOfferedWhileItChangesSomething`, `theTopCutTakesWhoeverIsStillThere`,
  `aNewDrawBringsEveryoneBack`, `whoLeftTravelsInTheLinkAndCostsNothingOtherwise`,
  `aLinkWithAMatchWhereNoTournamentHasOneIsRefused`, `linksTheReleasedAppMadeStillDecodeIdentically`,
  `everyStepTheAppTakesStaysWellFormed`, `aPlayerLeavesFromTheStandingsAfterAQuestion`,
  `betweenTheLastRoundAndTheCutTheNextOneTakesThePlace`, `theCutsLineIsOnlyThereWhenSomeoneIsLeftOut`,
  `withSomeoneGoneARematchIsTheLastResort`, `whoLeavesALeagueInTheLeadCanStillWinIt`,
  `aPlaceTakenInTheCut`, `aPlaceTakenInTheCutLandscape`, `sharedTitleExportedImage`,
  `someoneLeft`, `someoneLeftLight`, `someoneLeftLandscape`, `someoneLeftLargeFont`
