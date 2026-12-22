# Capability: home-and-setup

The home that summarises the library, the setup screen that starts a tournament and the hall of fame.

- **Source:** `apps/tournaments/app/` (`ui/home/`, `ui/setup/`, `ui/stats/`)
- **Verified by:** `apps/tournaments/app/src/test/` (`HomeScreenTest`, `NewTournamentScreenTest`,
  `StatsScreenTest`, `TournamentScreensScreenshotTest`, `SetupAndSwissScreenshotTest`)

---

### Requirement: The home summarises the library and invites a first tournament

The home SHALL show a summary with how many tournaments are running and finished, the
tournament to play next with how many of its matches are waiting (or "next round" when none
is), and the champion of the latest finished one; the hall of fame SHALL be offered only once
a tournament exists. With no tournament, the home SHALL invite making the first one, show an
empty podium and offer neither the hall of fame nor the other chips.

#### Scenario: the summary
- **WHEN** the library is empty **THEN** the "make your first one" chip and the new-tournament button show, with no hall of fame and no next or champion chip
- **WHEN** a four-player knockout with nothing played is the only tournament **THEN** the next chip names it with 2 matches to play, the first-one chip is gone, no champion chip shows and the hall of fame is offered
- **WHEN** a finished tournament sits beside a running one **THEN** the champion chip names the finished one's champion and both are listed
- **WHEN** only finished tournaments are stored **THEN** no next chip shows and the champion chip does
- *Verifies:* `theEmptyHomeInvitesTheFirstTournament`, `theSummaryNamesTheNextTournamentAndItsPendingMatches`,
  `theSummaryNamesTheLastChampion`, `withEverythingFinishedNothingIsNextAndTheChampionShows`

#### Scenario: the empty podium
- **WHEN** the empty home is shown **THEN** its picture is recorded upright
- *Verifies:* `homeEmpty`

### Requirement: Setup offers what the group used before

Setup SHALL offer the names used in earlier tournaments as one-tap chips until they are in the
list, the games played before ahead of the built-in suggestions (a tap fills the game, a second
tap clears it), a note of how many players get a bye in a knockout that is not a power of two,
and a date picker that opens on the day shown: Ok with no change keeps the day and Cancel never
changes it.

#### Scenario: chips, byes and date
- **WHEN** Ann and Bob played before and setup opens **THEN** "+ Ann" and "+ Bob" show, tapping one adds the player and removes its chip, and Start creates the tournament with both
- **WHEN** a game played before is tapped and Start pressed **THEN** the tournament has that game; tapped again, it has none
- **WHEN** five players are listed for a knockout **THEN** the setup says 3 players go straight to round 2 (bye)
- **WHEN** the date picker is opened and cancelled, then opened and confirmed untouched **THEN** the day is still today
- *Verifies:* `namesUsedBeforeAreOfferedAsChipsUntilTheyAreInTheList`,
  `gamesPlayedBeforeAreChipsThatFillTheGameAndTapAgainClearsIt`, `aKnockoutThatIsNotAPowerOfTwoSaysHowManyGetABye`,
  `theDatePickerKeepsTheDayWhenOkedUntouchedOrCancelled`

#### Scenario: a screen reader changes the rounds
- **WHEN** a Swiss of six is set up **THEN** the buttons beside the rounds read "One round more" and "One round less", and take 3 to 4 and back
- *Verifies:* `theRoundsButtonsSayWhatTheyChange`

### Requirement: The hall of fame can be narrowed to one game

The hall of fame SHALL list every player of every tournament with the number of tournaments
counted; when any tournament names a game, a chip per game SHALL narrow both the ranking and
the count to that game, and "All" SHALL bring everyone back. With no game recorded there SHALL
be no chips.

#### Scenario: the game filter
- **WHEN** a Magic night and a Chess night are stored and no filter is on **THEN** all four players are ranked and the count reads 2 tournaments
- **WHEN** the Magic chip is tapped **THEN** only the Magic players remain and the count reads 1 tournament; "All" restores both
- **WHEN** no tournament names a game **THEN** there are no filter chips
- *Verifies:* `withNoFilterEveryPlayerOfEveryGameIsRanked`, `aGameChipNarrowsTheBoardToThatGame`,
  `withNoGamesThereAreNoFilterChips`

### Requirement: A league is everyone against everyone

Setup SHALL offer "League" beside the knockout and the Swiss: a Swiss set to all the rounds its
field has and no knockout, with nothing else to choose, stored and paired as any Swiss set so. A
Swiss of three or more players set that way SHALL be called a league wherever the format is named. With large fonts
the formats SHALL wrap instead of being cut.

#### Scenario: the preset
- **WHEN** a league of six is set up **THEN** no rounds or cut are asked, and it is created with five rounds and no cut
- **WHEN** a league of three to eight is played **THEN** everyone meets everyone once; a Swiss of the recommended rounds, one with a cut and a knockout are no league
- *Verifies:* `aLeagueIsCreatedWithAllItsRoundsAndNoCut`, `aLeagueIsASwissWhereEveryoneMeetsEveryoneOnce`,
  `setupLeague`, `setupLeagueLight`, `setupLeagueLandscape`, `setupLeagueLargeFont`

### Requirement: The same people can play again

A tournament that is over SHALL offer another with the same players: setup opens with its players,
game, format, best-of, rounds and cut filled in, to change or start as they are, and a name and day
of its own. A name repeated in it, which only a crafted link can bring, SHALL be there once. On short screens the offer is only in the menu, where the bracket needs the height.

#### Scenario: again
- **WHEN** a Swiss of eight with a cut is played again **THEN** the new tournament has its players and settings, another id and another name
- **WHEN** a finished knockout's button is tapped and Start pressed **THEN** a second tournament with the same names is stored and is not over
- *Verifies:* `playingAgainAfterALinkWithRepeatedNamesHasEachOnce`, `playingAgainStartsWithTheSamePeopleAndSettings`, `aNameIsFixedAfterTheDrawAndTheSamePeoplePlayAgain`
