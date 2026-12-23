# Capability: game

The impostor word game for 3 to 24 players on one phone: roles are dealt, the group
discusses and votes players out, the game ends when the civilians or the infiltrators
win, and a match of several games crowns whoever scored most.

- **Source:** `apps/whos-lying/domain/` (`Game`, `Settings`, the match scoring),
  `apps/whos-lying/app/` (`GameViewModel`, the home)
- **Verified by:** `apps/whos-lying/domain/src/test/` (`GameTest`,
  `PlayerStatsTest`, `ExhaustiveGameTest`, `GameSerializationTest`, `SampleRoundTest`), `apps/whos-lying/app/src/test/`
  (`GameViewModelTest`, `GameFlowTest`, `WelcomeNoteFlowTest`, `RoundsDialogTest`, `PackEditScreenTest`, `StoredStateTest`, `RoundScreensScreenshotTest`, `WordReportTest`)

---

### Requirement: Each mode deals what it promises

In **Original** every player SHALL be told their role; impostors SHALL get no word, and with
the impostor hint on, the entry's similar word as a hint. In **Mysterious** nobody SHALL be
told their role but journalists: impostors SHALL get the similar word as if it were the word,
and journalists (0 or more) SHALL get no word, know it, and never start. In **Chaos** one game in
five (`Game.ALL_IN_PROBABILITY`) SHALL make everyone an impostor, with no hint for anyone, and one in five
(`Game.PAST_CAP_PROBABILITY`) SHALL deal more impostors than the cap allows, each with or
without a hint; the others SHALL deal a random count within the cap, every impostor with a
hint; everyone SHALL know their role and the game SHALL never score. In **drawing** mode a Mysterious impostor
SHALL draw blind, knowing it. Impostors and journalists together SHALL be at most half the group
(`Rules.maxInfiltrators`), at least one of them, with an impostor except in Mysterious; Chaos
ignores the set count.

Mysterious only works if the impostor cannot tell from the screen; the cap keeps a game from
being decided before it is played.

#### Scenario: what each role is dealt
- **WHEN** an Original game with two impostors is dealt with the hint on and off **THEN** both know their role and have no word, and the hint is the similar word only when on; civilians have the word and know their role
- **WHEN** a Mysterious game is dealt **THEN** the impostor has the similar word and does not know their role, and civilians do not know theirs
- **WHEN** a drawing game is dealt in each mode **THEN** the impostor has no word and knows it
- **WHEN** a Mysterious game with two journalists and no impostor is dealt with 30 seeds **THEN** both journalists have no word, know it, and never start
- *Verifies:* `originalTellsEveryoneTheirRoleAndTheHintIsTheSimilarWord`,
  `mysteriousImpostorGetsTheSimilarWordAndDoesNotKnow`, `drawingImpostorsGetNoWordInAnyMode`,
  `journalistsGetNoWordKnowItAndNeverStart`

#### Scenario: limits and chaos
- **WHEN** limits are asked **THEN** 3 players allow 1 infiltrator, 4 allow 2, 15 allow 7 (an odd group rounds down) and 24 allow 12; Mysterious starts with 3 players and one journalist alone, and not with nobody; settings beyond the cap are brought within it
- **WHEN** 400 Chaos games of five are dealt **THEN** about three in five stay within the cap with every impostor hinted, about one in five has everyone as an impostor and nobody hinted, every count from one to everyone shows up, all tell every role, none is scored, and games past the cap have impostors with and without a hint; 600 games of 24 include one where all 24 are impostors
- **WHEN** every combination of mode, drawing, hint, players, impostors and journalists is played out **THEN** each invalid one refuses to start and each other deals and ends consistently
- *Verifies:* `impostorsAndJournalistsAreAtMostHalfTheGroup`,
  `chaosDealsUpToTheCapAndSometimesPastItUpToEveryone`,
  `everyCombinationDealsRightAndEveryGameEndsConsistently`

#### Scenario: settings saved by earlier versions
- **WHEN** settings written with modes CLASSIC, BLIND, DRIFTER or the chaos switch are read **THEN** they become Mysterious, Original without hint, Mysterious with one journalist and Chaos, and an unknown mode reads as Original
- **WHEN** new settings are written and read back **THEN** they are the same and use no old name
- **WHEN** settings in the shape the current app writes (mode, impostors, hint, last guess, journalists, packs, timer, drawing, rounds) are read **THEN** every field keeps its value
- *Verifies:* `theModesOfEarlierVersionsMapOntoTheNewOnes`, `theNewSettingsReadBackAsWritten`,
  `theStateTheReleasedAppWritesStillReads`, `theSettingsTheCurrentAppWritesStillRead`

### Requirement: The game ends the moment someone wins

The civilians SHALL win when every infiltrator is out; the infiltrators SHALL win when at
most one civilian is left, together if impostors and journalists both remain, the
journalists alone if only they remain. An eliminated journalist SHALL get one guess at the
word (below, "Only the word wins by itself"): a right guess SHALL end the game as
`JournalistGuessed`, a wrong one
SHALL let the game go on, and a wrong guess by the last infiltrator SHALL give the
civilians the win. In a chaos game where everyone is an impostor, the game SHALL end as
`NoCivilians` when one player is left. A move SHALL NOT change the game it started from,
voting SHALL be refused once someone has won, and ending a game early SHALL end it as
`EndedEarly`, not `NoCivilians`. In the app, a vote or a guess the game is not waiting for (a
second tap on "Confirm vote" or "Guess" before the screen leaves) SHALL be ignored, not crash.

#### Scenario: outcomes
- **WHEN** the only impostor of a Mysterious game is eliminated **THEN** the civilians win, and the game dealt earlier still has no outcome
- **WHEN** one civilian of three is eliminated in Mysterious **THEN** the infiltrators win with the impostor role
- **WHEN** two civilians of five are eliminated in Mysterious with a journalist **THEN** impostor and journalist win together, each scoring `Scoring.INFILTRATOR_WIN`
- **WHEN** the impostor is eliminated and then two civilians **THEN** there is no outcome after the impostor, and the journalist wins alone, scoring `INFILTRATOR_WIN`
- *Verifies:* `civiliansWinWhenEveryInfiltratorIsOut`, `impostorsWinWhenOneCivilianIsLeft`,
  `impostorAndJournalistWinTogetherWhenOneCivilianIsLeft`,
  `theJournalistWinsAloneWhenTheImpostorWasCaught`

#### Scenario: the journalist's guess
- **WHEN** the journalist is eliminated and guesses `"  cafe "` for the word "Café" **THEN** the guess is right and the outcome is `JournalistGuessed`
- **WHEN** the journalist guesses wrong in a game of five **THEN** nothing is decided, no guess is pending and four players are alive
- **WHEN** the impostor and then the journalist are eliminated and the guess is wrong **THEN** the civilians win
- *Verifies:* `eliminatedJournalistGuessesWithAccentsAndCaseIgnored`,
  `wrongJournalistGuessKeepsTheGameGoing`,
  `aWrongGuessByTheLastInfiltratorHandsTheWinToTheCivilians`

#### Scenario: the end of a game
- **WHEN** four all-impostor chaos players are eliminated one by one **THEN** nothing is decided after two and the game ends as `NoCivilians` with one player alive after three
- **WHEN** someone has won in a game of four with a journalist **THEN** a further elimination fails
- **WHEN** a game with a journalist is revealed with nothing decided **THEN** the outcome is `EndedEarly`
- **WHEN** the app's vote is confirmed twice, or a vote comes while a guess is pending, or a guess comes after the game ended **THEN** the extra move is ignored and the game is unchanged
- *Verifies:* `anAllImpostorGameEndsWhenTheVotesLeaveOnePlayer`, `votingStopsAsSoonAsSomeoneWins`,
  `endingEarlyIsNotANoCiviliansGame`, `aSecondVoteOrGuessIsIgnored`

### Requirement: Only the word wins by itself, and the group has the last word

A guess SHALL be right whatever its case, accents, spaces, hyphens, plain punctuation or leading article
(`Rules.match`), and end the game. In a word of five letters or more a guess one typo away (a letter changed,
missing or added, two swapped) SHALL be put to the group, yes or no: "“Plaza”: do we count it as “Playa”?". It
may be a slip or another word, and the app cannot tell. That question SHALL be asked only when the round ends
either way, settled as the guess is made. While it could go on, a close guess SHALL look like any wrong one,
sentence and buttons alike: an impostor still in would work the word out from "one letter away". A digit SHALL never be a typo, nor a guess that is
another word of the packs or the similar word dealt. A word or guess with symbols ("C++", an emoji) SHALL be
compared as written. A guess the app takes for wrong SHALL decide nothing by itself either: the group SHALL go
on, which counts it as wrong, or say it was right, asked once more. Back SHALL not leave while a guess is
waited for or undecided.

One typo on a party-night keyboard must not decide a game, and nobody argues with a phone.

#### Scenario: right, close or wrong
- **WHEN** "hot-chocolate", "el turron" and "formula 1" are guessed for "Hot chocolate", "Turrón" and "Fórmula 1" **THEN** they are right
- **WHEN** "Chocolate" is guessed with one letter missing, added, changed or two swapped, or "Plaza" for "Playa" **THEN** the group decides; with two typos, for the four letters of "Gato", or with a word of the packs, it is wrong
- **WHEN** "Fórmula 2" is guessed for "Fórmula 1" **THEN** it is wrong
- **WHEN** 🍔 is guessed for 🍕, or "C" for "C++" **THEN** it is wrong; each is right for itself
- **WHEN** a guess is one letter away with another impostor in **THEN** the screen says it is not the word, with "Continue" and "It was right", and nothing about how close it was
- *Verifies:* `aGuessIsRightWhateverItsSpacesAccentsOrArticle`, `oneLetterAwayIsForTheGroupToDecide`,
  `aDigitIsNeverATypo`, `aWordWithSymbolsIsComparedAsWritten`, `theSimilarWordIsNeverANearlyRightGuess`,
  `nearlyRightPortrait`, `nearlyRightLandscape`, `nearlyRightLargestFont`,
  `aCloseGuessGivesNothingAwayWhileTheRoundGoesOn`

#### Scenario: the group's verdict
- **WHEN** the only impostor's guess is taken by the group, or not **THEN** the game ends as `ImpostorGuessed`, or the civilians win
- **WHEN** a guess the app does not take is made in the app **THEN** the game waits, scores nothing, and is settled once: a second tap changes nothing
- **WHEN** back is pressed before the guess or on its verdict **THEN** the screen stays and the game still waits; **WHEN** "It was right" is tapped and confirmed **THEN** the result shows the guesser as the winner
- **WHEN** the wrong guess is on screen, upright, on a landscape phone or with the largest text **THEN** "It was right" is reachable
- *Verifies:* `theGroupCanTakeAGuessTheAppDidNot`, `theGroupDecidesOnAGuessTheAppDidNotTake`,
  `theGroupOverrulesAWrongGuess`, `wrongGuessPortrait`, `wrongGuessLandscape`, `wrongGuessLargestFont`

### Requirement: In Original, a voted-out impostor can steal the win by naming the word

With the setting "Impostor's last guess" on (`GameSettings.impostorLastGuess`, off by default and
read as off from settings saved before it existed), an impostor voted out in **Original** SHALL get
one guess at the civilians' word before anything else is decided, as a journalist does: a right
guess SHALL end the game as `ImpostorGuessed`, scoring
`Scoring.INFILTRATOR_WIN` for the guesser alone; a wrong one SHALL leave them out and let the game
go on, or give the civilians the win when they were the last impostor. No vote SHALL be taken while
the guess is pending. Mysterious and Chaos SHALL ignore the setting. The rule SHALL survive the
moves of a game and Android stopping the app mid-guess.

Most groups already play this house rule; in the app it keeps the impostor in the game to the end.

#### Scenario: the last guess
- **WHEN** a civilian and then one of two impostors are voted out in Original with the last guess on **THEN** that impostor must guess, a vote is refused meanwhile, and " PLAYA " for "Playa" ends the game as `ImpostorGuessed` with 15 points for them alone, counted as a round
- **WHEN** the only impostor is voted out and guesses wrong **THEN** the civilians win
- **WHEN** the setting is off, or the game is Mysterious or Chaos with it on **THEN** a voted-out impostor gets no guess
- **WHEN** a game with the rule is stored mid-game and an impostor then waits for the guess **THEN** the game reads back waiting and a right guess wins
- **WHEN** the rule is played out over every combination of settings **THEN** each guess ends or continues the game consistently and scores only the guesser
- **WHEN** the impostor names the word in the app **THEN** the outcome is `ImpostorGuessed` and only they score
- *Verifies:* `aVotedOutImpostorWinsAloneByNamingTheWord`,
  `aWrongLastGuessByTheOnlyImpostorHandsTheWinToTheCivilians`,
  `theLastGuessIsOffByDefaultAndOnlyInOriginal`, `anImpostorWaitingForTheLastGuessComesBackWaiting`,
  `everyCombinationDealsRightAndEveryGameEndsConsistently`, `anImpostorWhoNamesTheWordScoresAlone`,
  `theNewSettingsReadBackAsWritten`

### Requirement: A match scores winners and counts only finished games

Winners SHALL score `Scoring.CIVILIAN_WIN` = 5 (civilians) or `Scoring.INFILTRATOR_WIN` =
15 (the infiltrators who won; a journalist whose guess was right scores alone); a Chaos game
SHALL score nobody. An early end
SHALL score nobody and SHALL NOT count as a round (`Match.counts`), while `NoCivilians`
does count. A match SHALL be over when `Match.isOver` (rounds played reach the chosen
number; 0 means no limit), the choices being `Match.ROUND_OPTIONS` = 3, 5, 7, 10 and 0,
recommended by group size, and ties SHALL share the leadership with nobody leading at
zero points. Catching the impostor in the app SHALL score the game once.

The impostor side is rarer and harder to play, so it pays more; counting abandoned games
would let a match end without anyone having played it.

#### Scenario: scoring a game
- **WHEN** the civilians win a Mysterious game **THEN** every civilian scores 5
- **WHEN** the infiltrators win with three players **THEN** only the impostor scores 15
- **WHEN** one of two journalists is eliminated and guesses right **THEN** only that journalist scores 15
- **WHEN** the civilians win a Chaos game **THEN** nobody scores
- **WHEN** a game is revealed early **THEN** nobody scores
- *Verifies:* `winnersScoreWhetherEliminatedOrNot`

#### Scenario: a match
- **WHEN** rounds are counted **THEN** 9 of 10 is not over, 10 of 10 is, a limit of 0 never is, and 7 of 10 leaves 3
- **WHEN** outcomes are counted **THEN** `EndedEarly` is not a round and `NoCivilians` is
- **WHEN** scores tie at the top **THEN** both leaders are listed, and nobody leads at zero
- **WHEN** rounds are recommended **THEN** 4 players get 10 and 10 players get 5, and 24 players get one of the options
- **WHEN** random games with a journalist are played until three finished ones count **THEN** exactly three are counted, an early end among them scores nothing, and the leaders are those with the best positive score
- *Verifies:* `matchEndsAfterTheChosenRoundsAndTiesShareTheWin`,
  `aMatchCountsOnlyFinishedGamesAndCrownsTheLeaders`

#### Scenario: in the app
- **WHEN** a game is started with four players and revealed early **THEN** its outcome is `EndedEarly`, and after a later save no round is counted and no score exists
- **WHEN** the impostor is eliminated in a four-player game **THEN** the civilians win, the round count becomes 1 and three players are scored, matching the points shown, and revealing and saving again leaves the round count at 1 and the scores unchanged
- *Verifies:* `aGameEndedEarlyIsNotARound`, `catchingTheImpostorScoresTheGameOnce`

### Requirement: The podium can be sent, and each player's record is kept

The podium SHALL offer to share who won (or the tie), everyone's points and the store link as text,
unless nobody scored. The app SHALL keep, per player and across matches, the games played on each
side, those won, and the times caught as an impostor (`PlayerStats`), counting the games that score
and count as a round and no others. They SHALL show from the podium and from Settings, the best
liars first, SHALL follow a renamed player (added to the record the new name already had), and SHALL stay until the group clears them, which asks
first. A state saved before them SHALL read with none.

Friends who play every week get a running joke, and the group chat gets the result.

#### Scenario: the message
- **WHEN** Ana leads with 25, Bea has 15 and Carlos none **THEN** the text names Ana, lists the three with their points, best first, and ends with the store link; a tie names both leaders
- *Verifies:* `thePodiumMessageNamesTheWinnerAndEveryonesPoints`

#### Scenario: the record
- **WHEN** the only impostor is caught **THEN** they have one game as an impostor, caught once, and every civilian one game won
- **WHEN** a journalist wins two games by guessing **THEN** only they have wins; Chaos and a game ended early add nothing
- **WHEN** players are ranked **THEN** the most games won as an impostor come first, then the fewest times caught, then the name
- **WHEN** a scored game ends in the app, its impostor is renamed and the match reset **THEN** their record follows the new name; cleared, there is none
- **WHEN** the stored stats of this version are read, or a state with none **THEN** every figure comes back, or none
- *Verifies:* `twoRecordsAddUp`, `aCaughtImpostorAndTheCiviliansWhoWonAreCounted`, `gamesAddUpAndAJournalistsGuessWinsAlone`,
  `chaosAndGamesEndedEarlyDoNotCount`, `theBestLiarsComeFirst`, `theGroupDecidesOnAGuessTheAppDidNotTake`,
  `thePlayersStatsStillRead`, `statsPortrait`, `statsLandscape`, `statsLargestFont`

### Requirement: Setup keeps the players and limits valid

Names SHALL be trimmed, typed up to `Rules.MAX_NAME` = 20 characters (never cut through an emoji), and blanks and case-insensitive duplicates skipped; a player SHALL be
renamed in place, keeping their points; every change to the group SHALL set rounds and
discussion time to what suits its size (`Match.recommendedRounds`, a minute per player), except that a
match in progress (`Match.inProgress`) keeps the length it has; no change to
the group or the settings SHALL end a match in progress: a length at or below the rounds already played
becomes the next of `Match.ROUND_OPTIONS` past them, or no limit (`Match.keepGoing`); the match length
dialog SHALL show those lengths as unavailable and ignore a tap on them (`Match.canPick`); a requested
impostor count SHALL be reduced to what the players allow; a game SHALL not start with
too few players; starting SHALL deal the game and remember its civilian word as a recent
word. A whole game SHALL be playable from the welcome screen to catching the impostor.

#### Scenario: setup and flow
- **WHEN** `"  Ana "`, `""`, `"ana"` and `"Bea"` are added **THEN** the players are Ana and Bea; removing Ana leaves Bea
- **WHEN** 5 impostors are requested with seven players **THEN** the setting becomes 3 (at most half)
- **WHEN** two players try to start **THEN** it returns false and there is no game
- **WHEN** four players start **THEN** the game has one impostor and the civilian word is stored in the recent words
- **WHEN** three players reveal their cards and vote for the impostor in the app **THEN** the outcome is `CiviliansWin`
- **WHEN** back is pressed on that result **THEN** setup shows, ready for the next game
- **WHEN** Bea is renamed to "bea", then to " ANA " or a blank, then to " Beatriz " **THEN** the players are Ana, Beatriz and Carlos in their places; a civilian who scored and is renamed keeps the points under the new name
- **WHEN** three players join, rounds are changed to 3, and six more join **THEN** three players get the recommended rounds and 3 minutes, and nine get 5 rounds and 9 minutes
- **WHEN** setup is shown in Mysterious at the cap and in Chaos **THEN** the cap warning shows and "more impostors" is off, and Chaos shows the players but no impostor count
- **WHEN** setup is at the cap with 3 and with 24 players, in Original and in Mysterious **THEN** the warning reads "Max 1 impostor (or journalist) for 3 players" and "Max 12 impostors (and journalists) for 24 players"; 15 players with 6 of 7 show no warning
- **WHEN** the players are opened from setup and Ana is renamed **THEN** the list closes back to setup with the new name
- **WHEN** four players have played 3 rounds of 10 and nine more join (13 are recommended 3 rounds) **THEN** the match length stays 10 and the discussion time follows the group; picking 3 rounds in setup makes it 5, and the next start keeps the scores and the 3 rounds played
- **WHEN** 7 of 10 rounds are played **THEN** a pick of 5 or 7 becomes 10 and past every option it becomes no limit; before a match, or once it is over, the length asked for stands
- **WHEN** the match length dialog opens with 6 of 10 rounds played **THEN** 3 and 5 are unavailable and tapping one picks nothing, while 7, 10 and no limit can be picked; with no round played, or the match over, every length can be picked
- **WHEN** a longer name is typed or pasted **THEN** it stops at the limit, dropping a whole emoji rather than half of one
- *Verifies:* `aCutNameKeepsWholeEmoji`, `renamingAPlayerKeepsTheirPlaceAndPoints`, `aRenamedPlayerKeepsTheirScore`,
  `theGroupSizeSetsRoundsAndDiscussionTime`, `setupMysteriousAtTheCap`,
  `setupChaosHasNoImpostorCount`, `theGroupIsOneRowAwayFromSetup`,
  `theCapWarningAtThreePlayersIsSingular`, `theCapWarningAtTwentyFourPlayersAllowsTwelve`,
  `belowTheCapThereIsNoWarning`,
  `addPlayerTrimsAndSkipsBlanksAndDuplicates`,
  `updateSettingsKeepsImpostorsWithinWhatThePlayersAllow`, `aGameNeedsEnoughPlayers`,
  `startingAGameDealsAndRemembersTheWord`, `aWholeGameEndsWithTheImpostorCaught`, `backFromAResultIsSetup`,
  `aGroupChangeMidMatchKeepsTheMatchGoing`, `aSettingsChangeNeverEndsAMatchInProgress`,
  `aMatchIsInProgressFromItsFirstRoundUntilItIsOver`, `aMatchInProgressOffersOnlyTheLengthsItHasNotReached`,
  `theRoundsDialogDisablesTheLengthsAlreadyReached`, `aDisabledLengthPicksNothing`,
  `beforeAMatchEveryLengthCanBePicked`, `onceAMatchIsOverEveryLengthCanBePickedForTheNextOne`

### Requirement: A match half played is continued or restarted from the home

With a scored match half played (rounds played, not over, not Chaos), the home SHALL offer
"Continue match", which deals the next round straight away, and "New match", which sets the
scores back to zero and opens setup; otherwise it SHALL offer "Play". A Chaos game SHALL add no
points and use up no round, its result SHALL go straight to the next game, and the home SHALL
show no leader or round for it. The reveal card SHALL show the role in Original and Chaos, the
hint or "no word" for impostors, and only the word in Mysterious; results SHALL show an
impostor's hint, and on a tablet sideways the word, the hint and the impostors side by side, so none
falls below the buttons.

#### Scenario: home and Chaos
- **WHEN** the home shows a group at round 4 of 10 **THEN** it offers Continue match and New match, not Play; a Chaos group shows Play and no leader
- **WHEN** a game is won in the app and the home's Continue match is tapped **THEN** the next round's reveal opens with one round played; New match instead opens setup with no scores and no rounds
- **WHEN** a round continued from the home ends and back is pressed on its result **THEN** setup shows, as in a match started from setup
- **WHEN** the last round of a match continued from the home is won and the podium's New match is tapped **THEN** setup shows, the podium is gone, and the scores and rounds are back to zero
- **WHEN** a Chaos game ends in the app **THEN** nobody scores and no round is used
- **WHEN** each kind of card is shown **THEN** civilians and impostors of Original are told their role, a hint shows as "Your hint", a journalist is told, and a Mysterious card shows only the word
- **WHEN** a Mysterious impostor's card is shown in place of a civilian's **THEN** it shows the same texts but for the word, and no role or hint line
- **WHEN** a result is shown on a 10" tablet sideways **THEN** its facts sit in one row and the impostor's name is on screen
- *Verifies:* `homeWithGroup`, `resultTabletLandscape`, `aChaosGroupHasNoMatchToContinue`, `aHalfPlayedMatchContinuesFromTheHome`,
  `aNewMatchFromTheHomeStartsFromZero`, `backFromAContinuedRoundsResultIsSetup`,
  `aMatchContinuedFromTheHomePlaysToThePodium`, `aChaosGameScoresNothingAndUsesNoRound`, `secretCardsPortrait`,
  `aMysteriousImpostorsCardReadsLikeACiviliansCard`

### Requirement: A first-time host can try a sample round from the home

While no group is saved, the home SHALL offer "Try a sample round": three made-up players
(`SampleRound`), always the same Original deal with one hinted impostor, played on the real round
screens (every card, one vote, who it was, who won) and then back to the home. Every step SHALL carry
a "Sample round · nothing is saved" badge, and the round SHALL save nothing: no players, played
words, scores or rounds, and no game in progress; it offers no report and no ranking.

A group decides in the first minute whether the host can explain the game; a round they can watch
explains it faster than the rules.

#### Scenario: the sample round
- **WHEN** a sample round is dealt in either language **THEN** it is the same Original game of three, with one impostor who has a hint and the food pack's first word, and any vote ends it
- **WHEN** a host with no group taps "Try a sample round", reveals the three cards and votes **THEN** the result shows with the badge and no report, Continue goes back to the home, and the saved state still has no players, words, scores or rounds, and no game
- **WHEN** the home has no group, and when the vote and result of a sample round are shown **THEN** the button and the badge are on screen, upright and sideways
- *Verifies:* `aSampleRoundIsTheSameOriginalGameOfThreeWithOneHintedImpostor`, `anyVoteInTheSampleRoundEndsIt`,
  `aSampleRoundPlaysThroughAndSavesNothing`, `homeOffersASampleRound`, `homeOffersASampleRoundLandscape`,
  `sampleRoundVote`, `sampleRoundVoteLandscape`, `sampleRoundResult`, `sampleRoundResultLandscape`

### Requirement: A round in progress survives Android stopping the app

The game in progress SHALL be kept in the ViewModel's saved state, so that when Android stops the
app in the background mid-round (a call, the camera) the same cards, survivors, last elimination,
forced vote and pending guess come back, and the round plays on. A game that had already scored
SHALL NOT score again once brought back. Before the first game nothing SHALL be kept.

A party does not restart a round because someone took a call. The game holds every secret, so it is
kept only for the task, never on disk or in backups.

#### Scenario: brought back
- **WHEN** a round of five is stopped after a civilian was voted out and time ran out **THEN** it comes back with the same cards, word and survivors, the elimination and the forced vote, and voting out the impostor wins it
- **WHEN** a finished, scored game comes back and is revealed again **THEN** the round count and the scores do not change
- **WHEN** the app is stopped before any game **THEN** no game comes back
- **WHEN** a game waiting for a journalist's guess, or mid-vote, is written and read back **THEN** it is the same game and plays on; every outcome reads back
- *Verifies:* `aRoundInProgressComesBackAfterAndroidStopsTheApp`, `aFinishedGameBroughtBackIsNotScoredAgain`,
  `noGameIsKeptBeforeTheFirstOne`, `aJournalistWaitingToGuessComesBackWaiting`,
  `aGameMidVoteComesBackWithTheSameSurvivors`, `everyOutcomeReadsBack`

### Requirement: A word can be reported from the result

"Report this word" SHALL build the Google Form link, prefilled with the word, the similar
word dealt for the game (`Game.similarWord`, kept whether or not a card shows it; empty when the pack had
none), the pack, the language, the reasons ticked joined by commas, and the
comment trimmed. The form URL and field ids are `WordReport`'s constants, copied from the live form's
prefilled link (`apps/whos-lying/OPERATIONS.md`, "Report-a-word form"); the test pins them against
accidental edits, not against the live form.

A player reports a bad word in two taps, and the browser sends it: the app itself never goes online.

#### Scenario: the form link
- **WHEN** a report is made for "Café" with "Té", two reasons and a padded comment **THEN** the link points at `WordReport`'s form with each value in its field and the comment trimmed
- **WHEN** a report has no similar word and no reasons **THEN** both fields are sent empty
- **WHEN** a game is dealt in Original without the hint, in Mysterious drawing, or in Original with it, and plays on **THEN** the game keeps the similar word dealt; a pack with no other word keeps none
- *Verifies:* `aReportOpensTheFormPrefilledWithTheWordAndTheReasons`, `aReportWithNoSimilarWordSendsItEmpty`,
  `theDealtSimilarWordIsKeptWhenNoCardShowsIt`

### Requirement: The discussion timer pauses on a tap and forces the vote at zero

With a discussion time set, the debate (a round countdown) and the drawing screen (a timer bar)
SHALL count it down from the full time at every round of discussion, pause and resume on a tap, and at
zero beep, show "Time's up!" and open the vote with no way back to the debate, by button or by back.
Both screens SHALL share one countdown (`rememberDiscussionTimer`), and turning the phone SHALL keep it: the time left,
the added minutes and the pause. With 10 seconds left it SHALL
give a short beep, and "+1 min" SHALL add a minute as often as wanted until the time is up.

A timer the group can pause keeps a debate moving without cutting off a good argument.

#### Scenario: the clock runs out
- **WHEN** three players reach the debate and the timer is tapped **THEN** it stands still well past the discussion time; tapped again, at zero "Time's up!" shows and the vote opens forced, with no way back to the debate, and back leaves the vote on screen
- **WHEN** "+1 min" is tapped **THEN** the clock reads a minute more
- **WHEN** the debate is on a landscape phone, or a foldable's outer screen sideways **THEN** the clock, whole on one line, and "+1 min" are on screen, beside the text
- **WHEN** it is paused in Spanish on a landscape phone, with the largest text or on that outer screen **THEN** the hint reads whole at 12 sp, inside the ring where two lines fit and below it where they do not
- **WHEN** the hint is tapped, inside the ring or below it **THEN** the clock pauses, and runs on at the next tap; a screen reader hears the time, the hint and the action ("pause the clock") as one button
- **WHEN** the phone is turned with time spent, a minute added and the clock paused, and back **THEN** it reads the same and stays paused, then runs on from there; the drawing's open colour wheel and a half-typed guess are kept too
- *Verifies:* `theDebatesClockSurvivesTurningThePhone`, `theDrawingsClockAndColourWheelSurviveTurningThePhone`,
  `aGuessSurvivesTurningThePhone`, `debateLandscape`, `debateOnAFoldsOuterScreenSideways`, `theHintInsideTheRingPausesTheClock`, `theHintBelowTheRingPausesTheClock`, `debatePausedLandscapeSpanish`,
  `debatePausedLargestFontSpanish`, `debatePausedOnAFoldsOuterScreenSpanish`, `theDiscussionTimerPausesAndThenForcesTheVote`, `aMinuteMoreKeepsTheDiscussionGoing`

### Requirement: A round is never lost to a stray tap, nor to a sleeping phone

Leaving the reveal or the debate (talking or drawing), by back or by the arrow, SHALL ask first;
back then goes to setup and the arrow to the home. "End and reveal" SHALL ask before it shows
everyone's role. Back SHALL do nothing during the three-second countdown. From the first card to who
was voted out, the phone's screen SHALL stay on.

The phone goes from hand to hand, and lies on the table for minutes while the group talks.

#### Scenario: leaving and ending
- **WHEN** back is pressed on the reveal or the debate and "Cancel" tapped **THEN** the round goes on; **WHEN** "Leave the round" is tapped, even as time runs out **THEN** setup shows
- **WHEN** "End and reveal" is tapped and cancelled **THEN** the round goes on; confirmed **THEN** the result shows, ended early
- *Verifies:* `leavingARoundOrEndingItAsksFirst`, `aRoundLeftOnPurposeGoesBackToSetup`,
  `aRoundLeftAsTimeRunsOutGoesBackToSetup`

#### Scenario: the screen stays on
- **WHEN** the cards are revealed and the group debates **THEN** the screen is kept on; **WHEN** the result shows **THEN** it is not
- *Verifies:* `theScreenStaysOnDuringARoundAndNotAfterIt`

### Requirement: In drawing mode the canvas lasts the game

In drawing mode the shared canvas SHALL keep its strokes across the rounds of discussion of one game,
and a new game SHALL start on a blank canvas. The canvas SHALL not be kept when Android stops the app.

#### Scenario: strokes
- **WHEN** a stroke is drawn, a civilian is voted out and the group goes on **THEN** the stroke is still there; starting the next game clears it
- *Verifies:* `theDrawingIsKeptAcrossRoundsAndClearedByANewGame`

### Requirement: The home shows the group whole on low screens

On a window too low for the home's art and the saved group's card (a foldable's outer screen, its 4:3
inner screen sideways), the home SHALL leave the art out, keep the card whole and scroll what does not fit.

#### Scenario: a foldable
- **WHEN** the home of a saved group is shown on the outer screen and on a 4:3 inner screen sideways **THEN** the group's card is whole
- *Verifies:* `homeWithGroupOnAFoldsOuterScreen`, `homeWithGroupOnAWideInnerScreen`

### Requirement: Settings are one tap away from the home

The home SHALL open the settings sheet (language, look, rules, sharing, rating, privacy) from an
info icon at its top right, the place every app keeps its About, upright and on a short landscape
screen; the sheet opens expanded and scrolls (core `LilloSheet`), as do the how-to, modes,
report and pack-share sheets.

#### Scenario: a landscape phone
- **WHEN** the home is shown on a landscape phone and the top-right icon is tapped **THEN** it is on screen and opens the settings
- **WHEN** the modes guide is opened **THEN** it opens expanded on Original, and covers Mysterious and Chaos
- **WHEN** Dark is picked in the settings sheet **THEN** the app's look becomes Dark
- *Verifies:* `theHomeOpensTheSettingsFromTheTopRight`, `theModesSheetOpensFullyOnTheThreeModes`,
  `theSettingsOfferTheLook`

### Requirement: The welcome note is shown until the host asks not to see it again

On a first launch the home SHALL show a welcome note with "Don't show this again" ticked. Closing
it with the box ticked SHALL keep it closed on every later start (`welcomeSeen`); closing it with
the box unticked SHALL close it for this start only, so the next start shows it again. Once it is remembered, the
settings sheet SHALL still show it on request, with no checkbox.

A note shown on every launch would only teach the group to dismiss it unread.

#### Scenario: the welcome note
- **WHEN** the app starts for the first time and Ok is tapped with the box as it came **THEN** the note closes and `welcomeSeen` is saved
- **WHEN** the box is unticked and Ok is tapped **THEN** the note closes, the home is behind it and `welcomeSeen` stays unsaved
- *Verifies:* `theWelcomeNoteIsRememberedWhenClosedWithTheBoxTickedByDefault`,
  `theWelcomeNoteIsNotMarkedSeenWhenTheBoxIsUntickedBeforeClosing`
