# Capability: swiss

Swiss rounds: everyone plays every round against a similarly ranked opponent, with no
rematches over any number of rounds setup offers, one bye per player, organised-play points and tie-breakers, and an optional
knockout of the best.

- **Source:** `apps/tournaments/domain/` (`Swiss`)
- **Verified by:** `apps/tournaments/domain/src/test/` (`SwissTest`), `apps/tournaments/app/src/test/` (`ResultSheetTest`)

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

### Requirement: More rounds than recommended still pair without rematches

Setup offers up to n − 1 rounds (n for an odd field, `Swiss.maxRounds`), where pairing each
round greedily by points runs out of new opponents. Past the recommended rounds the rounds
SHALL follow a round-robin rotation (the circle method) seated from round 1's pairings, each
round the unused rotation round whose pairs sit closest in the standings: no pair SHALL meet
twice and nobody SHALL get two byes, for any round count setup offers. Pairing SHALL return at
once for the biggest field at its most rounds. A tournament whose rounds don't follow the
rotation (paired by an earlier version) SHALL still get its next round, from a bounded search,
and a pairing that repeats an earlier match SHALL be marked as a rematch in the match list.

A round runs inside the store update: a search that grows with the field would stall every save.

#### Scenario: any round count
- **WHEN** 3 to 12 players play every round count from the recommended one to the most, twenty seeds each, with random results and draws **THEN** no pair meets twice, nobody has two byes and everyone is seated every round
- **WHEN** eight players play five rounds **THEN** round 4's first table holds one of the top two of the standings
- **WHEN** 64 players play 63 rounds **THEN** every round pairs, the whole run takes well under 30 seconds, with no rematch
- **WHEN** six players paired by the earlier greedy pairing, one rematch already in, ask for round 5 **THEN** it is paired with everyone seated
- *Verifies:* `anyRoundCountSetupOffersPairsWithoutRematches`, `pastTheRecommendedRoundsTheLeadersStillMeet`,
  `sixtyFourPlayersAndSixtyThreeRoundsPairQuickly`, `aTournamentPairedTheOldWayStillGetsItsNextRound`

### Requirement: Standings follow the organised-play rules

A win SHALL score `Standings.WIN` = 3 and a draw `Standings.DRAW` = 1. Ties SHALL break by
the opponents' match-win percentage, then the player's game-win percentage, then the
opponents' game-win percentage, each floored at one third. Without a cut the Swiss
SHALL end when no further round can be paired, and the leader SHALL be the champion;
with a top cut the best SHALL be seeded into a bracket, first against fourth in the
semifinals of a top four, and the bracket's winner is champion.

#### Scenario: points and the leader
- **WHEN** a four-player round has one draw and one 2–1 result **THEN** the standings read 3, 1, 1, 0 with the 2–1 winner first and a game-win rate above 0.6
- **WHEN** a four-player Swiss without a cut plays its two rounds **THEN** there is no champion after the first, no further round can be paired after the second, and the leader is champion
- **WHEN** an eight-player Swiss with a top cut of four finishes **THEN** the top cut can start, seeds the first and fourth into the same semifinal, and the cut's winner is champion
- **WHEN** players are level on points **THEN** the opponents' match-win percentage decides before the game-win percentage, which decides before the opponents' game-win percentage, and a winless opponent counts as one third
- *Verifies:* `drawsAndTieBreakers`, `swissWithoutCutEndsWithTheLeader`,
  `topCutSeedsTheBestIntoABracket`, `tieBreakersInOrderWithAOneThirdFloor`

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
