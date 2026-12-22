# Capability: run

A kid runs through an endless house chased by a grandma throwing slippers: tap to
jump (hold for higher), eat croquetas, land on furniture, and keep the gap to her open.
The run is a deterministic simulation stepped at a fixed rate.

- **Source:** `apps/slipper/domain/` (`Engine`, `World`, `House`, `GameConfig`)
- **Verified by:** `apps/slipper/domain/src/test/` (`EngineTest`, `FeaturesTest`, `GoldenTest`,
  `LessonTest`, `DemoTest`, `RunReplayTest`, `BalanceTest`), `apps/slipper/app/src/test/` (`SlipperFlowTest`,
  `LessonFlowTest`, `RunInterruptionTest`, `RunPauseTest`, `DemoFlowTest`, `HudAndVerdictTest`,
  `SlipperViewModelTest`, `StoredStateTest`)

---

### Requirement: The kid runs, speeds up and jumps as the finger asks

The kid SHALL run at `RUN_SPEED` or more, speeding up with distance up to
`MAX_RUN_SPEED`. A tap SHALL jump and the kid SHALL land again; holding for 0.3 s SHALL
jump at least 1.3 times as high as not holding; a tap just before landing SHALL be
buffered (`JUMP_BUFFER`) and jump on landing. A high jump SHALL land on the table, standing
at the table's height without bumping it, and walking off the table SHALL fall back to
the floor.

Input in a game this fast is never frame-perfect; the buffered tap is what makes a miss
feel like the player's fault and not the phone's.

#### Scenario: movement
- **WHEN** the run lasts 10 s on bare floor **THEN** the distance exceeds `RUN_SPEED` × 10, the speed at 20 s is above the speed at 0, and at distance 1,000 it equals `MAX_RUN_SPEED`
- **WHEN** the player taps **THEN** the kid is in the air, and standing again within 1.5 s
- **WHEN** the player holds for 0.3 s **THEN** the peak is more than 1.3 times that of a tap alone
- **WHEN** a tap comes while the kid is falling, almost down **THEN** the kid jumps on landing and is above 2.0 within 0.2 s
- **WHEN** a held jump meets a table **THEN** the kid ends standing at the table's height and the table is not bumped
- **WHEN** the kid stands on a table that ends **THEN** the kid falls to height 0
- *Verifies:* `theKidRunsAndSpeedsUp`, `aTapJumpsAndTheKidLandsAgain`,
  `holdingJumpsHigher`, `aTapJustBeforeLandingStillJumps`,
  `aHighJumpLandsOnTheTableAndRunsAcrossIt`, `walkingOffTheTableFallsBackToTheFloor`

### Requirement: The chase gap decides the run

Running clean SHALL open the gap to the grandma up to `MAX_GAP`. A chair SHALL be bumped
and close the gap by more than 1.5 below `START_GAP`, after which the gap grows again; a
low slipper that reaches a kid on the floor SHALL be consumed and cost more than
`HIT_LOSS`, and a high one SHALL pass over a kid on the floor with no loss. She SHALL catch
the kid when the gap closes (a caught run is `over` and stays unchanged by further input).
The more croquetas eaten, the harder she runs: with 20 eaten the gap ends below the gap
of a calm run.

#### Scenario: gap, hits and catching
- **WHEN** a run starts one below `MAX_GAP` **THEN** after 10 s the gap equals `MAX_GAP`
- **WHEN** the kid runs into a chair **THEN** it is bumped, the gap is below `START_GAP` − 1.5, and a second later it is larger
- **WHEN** a low slipper reaches a kid on the floor **THEN** it is gone and the gap is below `START_GAP` − `HIT_LOSS`
- **WHEN** a high slipper passes a kid on the floor **THEN** the gap is not below `START_GAP`
- **WHEN** the gap is 4 and the kid meets a chair **THEN** she catches him, the run is over, and a tap changes nothing
- **WHEN** 5 s are run from the same gap with 20 croquetas' worth of anger and with none **THEN** the angry run ends with the smaller gap
- *Verifies:* `runningCleanOpensTheGapUpToTheMax`,
  `runningIntoAChairStumblesOnceAndSheClosesIn`, `aLowSlipperHitsAKidOnTheFloor`,
  `aHighSlipperFliesOverAKidOnTheFloor`, `sheCatchesYouWhenTheGapCloses`,
  `angerMakesHerRunHarder`

#### Scenario: the extras
- **WHEN** a high slipper passes over a standing kid **THEN** there is one near miss worth `NEAR_MISS_POINTS` bonus and the gap is above `START_GAP` − 1
- **WHEN** a sandwich is picked up and two chairs follow **THEN** the first is blocked with no stumble and the shield is gone, and the second trips him
- **WHEN** skates are picked up before a chair **THEN** the chair is crashed through with no stumble and the gap ends above `START_GAP`
- **WHEN** the kid runs 2 s on skates and 2 s on foot from the same start **THEN** on skates he covers `SKATES_SPEED` (1.35) times the ground
- **WHEN** a cat is ahead **THEN** it runs away (`fled`) and the kid stumbles
- **WHEN** she throws from a full gap over 40 s **THEN** the kind warned is the kind thrown, every throw not close behind another is preceded by about a wind-up, and more than ten throws are made
- **WHEN** 90 s are played with a full gap **THEN** some throw follows the previous within `DOUBLE_GAP`
- *Verifies:* `aHighSlipperOverAStandingKidIsANearMissAndOpensTheGap`,
  `theSandwichBlocksOneHit`, `skatesAreFasterAndCrashThroughFurniture`, `onSkatesHeCoversMoreGround`,
  `theCatWalksTowardsTheKidAndTripsHim`,
  `sheWindsUpBeforeEachThrowAndTheNextKindIsKnown`, `laterSomeThrowsComeInPairs`

### Requirement: The tupper eats croquetas for later without angering her

A tupper power-up SHALL, for `TUPPER_TIME` (6 s), eat every croqueta inside a
`TUPPER_REACH_W` × `TUPPER_REACH_H` box centred on the kid: they score and count as eaten,
but they SHALL NOT raise the grandma's anger (`angerEaten`). A chunk SHALL carry a power-up at
`POWER_SHARE`, split sandwich 35%, skates 30% and tupper 35%. While a timed power-up is
active the HUD SHALL show its picture, its name and an outlined bar that drains with its time, so it never reads by colour alone.

Anger measures croquetas she saw taken from her plate; the tupper is the player's way to
collect without paying for it.

#### Scenario: the tupper
- **WHEN** the tupper is open and a croqueta floats above the kid's head **THEN** it is eaten and scores, and without the tupper it is not
- **WHEN** croquetas are eaten with the tupper open **THEN** they count as eaten but `angerEaten` and `anger` stay 0; eaten by hand they raise it by `ANGER_PER_CROQUETA`
- **WHEN** a croqueta is 13 units ahead or 12 behind **THEN** it is eaten; 19 ahead, or 17 high, it is not (the box is 28 × 20 around the kid)
- **WHEN** 6.1 s pass **THEN** the tupper is spent and a croqueta overhead is not eaten
- **WHEN** a tupper is picked up **THEN** its time is `TUPPER_TIME`
- **WHEN** power-ups are built over many seeds **THEN** about `POWER_SHARE` of the chunks carry one, split by the shares above
- **WHEN** the HUD shows a run with a quarter of the tupper's time left **THEN** it shows the tupper's name and a bar at one quarter, and no other timed power-up
- *Verifies:* `withTheTupperOpenCroquetasAroundHimAreEatenAndScore`,
  `theTupperDoesNotMakeHerAngrier`, `theTupperReachIsA28By20BoxAroundTheKid`,
  `theTupperRunsOutAfterItsTime`, `pickingUpTheTupperOpensItForItsTime`,
  `aChunkGetsAPowerUpAtThePowerShareAndTheKindsAreSplitSandwichSkatesTupper`,
  `aTimedPowerUpShowsItsNameAndABarThatDrains`

### Requirement: The TV remote sends her to her soap opera

A remote power-up SHALL only appear in the living room from chunk `REMOTE_FROM_CHUNK` on,
taking `REMOTE_SHARE` of that room's power-ups (the sandwich dropping to
`SANDWICH_SHARE_WITH_REMOTE`, skates and tupper keeping their ratio in the rest). For
`REMOTE_TIME` she SHALL run at `REMOTE_PACE` of the kid's speed, throw no slipper and not
wind up, and the gap MAY reach `MAX_GAP` + `REMOTE_EXTRA_GAP`. A throw due in the window is
dropped but the throw counter, the next time and the next kind advance exactly as if it had
been thrown, so the rest of the run is the same one. The HUD shows her bubble with a TV and
her icon greyed in the chase meter.

A seeded run must not depend on whether the player found the remote.

#### Scenario: the remote
- **WHEN** remotes are built over many seeds **THEN** they only stand in living-room chunks from chunk 10 on, and some do
- **WHEN** living-room power-ups are counted **THEN** the remote has its share, the sandwich is at its reduced share and skates and tupper split the rest in ratio
- **WHEN** the remote is picked up **THEN** its time is `REMOTE_TIME`
- **WHEN** the gap is full for 2 s with the remote **THEN** it ends at `MAX_GAP` + `REMOTE_EXTRA_GAP`, and without it at `MAX_GAP`
- **WHEN** 1 s is run from a gap of 12 with and without the remote **THEN** with it the gap grows by at least 0.9 × the kid's speed × (`GRANDMA_PACE` − `REMOTE_PACE`) more
- **WHEN** one run has the remote from the start and another does not **THEN** at every step they have the same throws, next throw time and next kind, while the first has no slipper in the air and no wind-up
- *Verifies:* `theRemoteOnlyAppearsInTheLivingRoomFromItsChunkOn`,
  `inTheLivingRoomTheRemoteTakesItsShareAndTheSandwichDrops`, `pickingUpTheRemoteStartsTheSoapOpera`,
  `whileTheRemoteIsOnSheFallsFurtherBehind`, `fromACloserGapTheRemoteOpensItAtHerSlowerPace`,
  `whileTheRemoteIsOnSheDoesNotWindUpOrThrowButTheThrowsStillAdvance`

### Requirement: A golden croqueta is rare, worth 100 and counts as five

From chunk `GOLDEN_FROM_CHUNK`, about `GOLDEN_SHARE` of the chunks SHALL hold one golden
croqueta, hanging at `GOLDEN_Y` or, when the chunk has a table, on it. Whether one comes SHALL
depend on its own random stream only, so nothing else in the house, the throws or the power-ups
moves because of it. Eating it SHALL give `GOLDEN_POINTS`, count as `GOLDEN_COUNTS_AS`
croquetas, and leave the combo as it was. The run of the day (a seed from `Daily.seed`, known
from the seed alone) SHALL always hold exactly one at chunk `DAILY_GOLDEN_CHUNK`.

#### Scenario: the golden croqueta
- **WHEN** a golden croqueta is eaten **THEN** the bonus is 100, five croquetas count, one golden is counted and the combo is 0
- **WHEN** one is eaten between two ordinary croquetas **THEN** the combo reaches 2 and the bonus adds up
- **WHEN** chunks before chunk 8 are built over many seeds **THEN** none holds one
- **WHEN** chunks from 8 on are built over many seeds **THEN** about 6% hold one
- **WHEN** a chunk is built **THEN** it holds one exactly when the golden stream's first draw is under the share
- **WHEN** one is placed **THEN** it is inside its chunk, on a table if the chunk has one and at `GOLDEN_Y` otherwise
- **WHEN** the run of the day's seed is used **THEN** chunk 15 holds exactly one, every day
- *Verifies:* `aGoldenCroquetaIsWorth100AndCountsAsFiveWithoutTouchingTheCombo`,
  `aGoldenCroquetaInTheMiddleOfAChainLeavesTheChainGoing`, `noGoldenCroquetaBeforeItsFirstChunk`,
  `aGoldenCroquetaComesInAboutSixPercentOfTheChunksFromChunkEight`,
  `theGoldenDrawComesFromItsOwnStreamOnly`,
  `theGoldenCroquetaHangsHighOrSitsOnATableAndInsideItsChunk`,
  `theRunOfTheDayAlwaysHasExactlyOneGoldenCroquetaAtChunk15`

### Requirement: Her anger cools while the kid runs clean

Every `ANGER_COOL_EVERY` seconds without a stumble or a slipper hit, anger SHALL drop by
one croqueta's worth (`ANGER_PER_CROQUETA`), never below zero and without banking credit
against later croquetas. A trip the sandwich blocks, or a crash on skates, is not a stumble.
The drawing shows it: her face redder and steam over her head as it rises.

#### Scenario: cooling
- **WHEN** 10 croquetas' worth of anger runs clean **THEN** it is 10 just before 5 s, 9 after 5 s and 8 after 10 s
- **WHEN** anger is 1 and 30 s run clean **THEN** it is 0, and a croqueta eaten after that raises it to 1
- **WHEN** the kid stumbles at about 4 s **THEN** at 5.1 s anger has not dropped, and at 9.5 s it has dropped once
- **WHEN** the sandwich blocks that same trip **THEN** anger drops at 5 s as usual
- *Verifies:* `everyFiveSecondsWithoutStumblingAngerDropsByOneCroquetasWorth`,
  `angerNeverGoesBelowZeroAndCoolingBanksNothing`, `aStumbleRestartsTheCooling`,
  `aTripTheSandwichBlocksDoesNotRestartTheCooling`

### Requirement: Power-ups float at varied places, and the HUD banner is brief

A power-up SHALL float inside its chunk, at a place and at a height (one of
`POWER_HEIGHTS`) drawn from the power-up stream, not always at the same spot. The challenge or
run-of-the-day banner SHALL show only for the first `HINT_SECONDS` of a run, like the jump hint,
and a score equal to the challenge SHALL read as a tie.

#### Scenario: placement, banner and tie
- **WHEN** power-ups are built over many seeds **THEN** each is inside its chunk at one of the heights, every height comes up and the place varies along the chunk
- **WHEN** the HUD is shown at 1 s with a challenge **THEN** the banner is there; at 20 s it is gone
- **WHEN** the final score equals the challenge **THEN** the verdict reads as a tie
- *Verifies:* `aPowerUpFloatsAtAVariedPlaceAndHeightInsideItsChunk`,
  `theChallengeBannerShowsAtTheStart`, `theChallengeBannerIsGoneOnceTheHintIs`,
  `aScoreEqualToTheChallengeIsATie`

### Requirement: The first run teaches the throws, and each power-up is explained once

The first run ever (no run finished yet, not a friend's challenge, not the run of the day) SHALL
open with `LESSON_THROWS` slow throws (`LESSON_PACE` of the usual speed, `LESSON_GAP` apart): a
low slipper and then a high one, each with "Jump it!" or "Stay down!" over it in flight and at
the screen's edge while she winds up; then the usual schedule takes over. Without the lesson no
throw is a lesson throw, so every other run (and every challenge) is the one its seed gives. A
lesson run SHALL offer no "Challenge a friend". The first time each power-up is picked up, the
HUD SHALL say what it does, and that SHALL be remembered on the phone (`powersSeen`).

#### Scenario: the lesson
- **WHEN** a lesson run plays with no input **THEN** the first throw is low and the second high, both are lesson throws, the first is slower than a usual one, and no later throw is one
- **WHEN** the throws of a lesson run are timed **THEN** they come at `FIRST_THROW`, then `LESSON_GAP` and `LESSON_GAP` later
- **WHEN** a run is not a lesson **THEN** no throw in 20 s is a lesson throw
- **WHEN** nothing has been played **THEN** the next run is a lesson, but not with a friend's challenge set, and not after a run has finished
- **WHEN** the first run ever ends in the app **THEN** its result has no "Challenge a friend", and the next run's result has it
- *Verifies:* `theFirstRunThrowsASlowLowSlipperThenASlowHighOne`,
  `theLessonThrowsComeTheirGapApartAndThenTheRunGoesOn`, `withoutTheLessonNoThrowIsALesson`,
  `onlyTheFirstRunEverIsALessonAndNeverAChallenge`, `theLessonRunOffersNoChallengeButTheNextRunDoes`

#### Scenario: power-ups explained
- **WHEN** a power-up is marked as explained, then another **THEN** both are kept, and a save holding them reads back
- **WHEN** the HUD is given a power-up just picked up for the first time **THEN** a line says what it does, and with none given, or once the run is over, no line shows
- *Verifies:* `aPowerUpIsExplainedOnce`, `thePowerUpsAlreadyExplainedReadBackToo`,
  `aPowerUpMetForTheFirstTimeIsExplained`, `aPowerUpAlreadyExplainedShowsNoTip`,
  `theTipGivesWayOnceTheRunIsOver`

### Requirement: Croquetas score and chain into a combo

Eating a croqueta SHALL count it and add `POINTS_PER_CROQUETA`; the score SHALL be
`distance × POINTS_PER_UNIT` plus the bonus. Croquetas eaten in a row SHALL build a combo
worth 10, 20, 30 and the combo SHALL reset after a pause longer than `COMBO_WINDOW`.
Eating SHALL never change the number or timing of the next throws.

A throw that shifted because the player ate would make a seeded run unrepeatable.

#### Scenario: scoring
- **WHEN** one croqueta is eaten **THEN** one is counted and the score is distance × `POINTS_PER_UNIT` plus `POINTS_PER_CROQUETA`
- **WHEN** three are eaten in quick succession **THEN** the combo is 3, the bonus 10 + 20 + 30 and the events carry 10, 20 and 30
- **WHEN** two are eaten further apart than the combo window **THEN** both count and the bonus is 20
- **WHEN** the distance is 100 and the bonus 25 **THEN** the score is 100 × `POINTS_PER_UNIT` plus 25
- **WHEN** runs with and without 10 croquetas eaten run 3 s **THEN** both made the same throws and have the same next throw time
- *Verifies:* `croquetasAreEatenAndScore`, `croquetasInARowBuildACombo`,
  `theComboResetsAfterAPause`, `scoreIsDistanceAndBonus`,
  `eatingCroquetasNeverMovesTheNextThrow`

### Requirement: The house is built ahead from a seed, the same every time

The house SHALL be built in chunks ahead of the kid (`BUILD_AHEAD`) and forgotten behind
(`KEEP_BEHIND`), the chunks contiguous and numbered in order. The same seed and inputs
SHALL give the same run and another seed a different house. No furniture SHALL stand in
the first `WARM_UP_CHUNKS` chunks, and at the start the house SHALL already reach 20 units
behind the kid. Rooms SHALL follow in the order kitchen, hall, living room and then
kitchen again every `CHUNKS_PER_ROOM`. Before `HIGH_FROM` seconds only low slippers SHALL
be thrown, except the first run's lesson throw. Over 200 seeds a decent bot SHALL last a median of 20 to 60 s, a careless one
under 20 s, almost every run ending, and skill SHALL matter (a 1.6 times longer median).

#### Scenario: determinism and difficulty
- **WHEN** the same seed and a fixed tapping pattern play 20 s twice **THEN** the runs are equal, and seed 43 builds a different house from seed 42
- **WHEN** a fixed bot plays seven seeds and the lesson **THEN** every step of each run is the released game's, so a friend's challenge replays alike
- **WHEN** 20 s are played with jumps held **THEN** the last chunk ends past the distance plus `BUILD_AHEAD`, the first past the distance minus `KEEP_BEHIND`, and chunks are contiguous
- **WHEN** a run starts **THEN** no furniture is before the end of the warm-up chunks and the first chunk starts before −20
- **WHEN** chunk indexes 0, `CHUNKS_PER_ROOM`, 2× and 3× are asked **THEN** the rooms are kitchen, hall, living room, kitchen
- **WHEN** a throw is due before `HIGH_FROM` **THEN** every slipper in the air is low
- **WHEN** 200 seeded runs are simulated by a decent and a careless bot **THEN** the medians, the end and the 1.6 ratio above hold
- *Verifies:* `theSameSeedAndInputsGiveTheSameRun`, `theHouseIsBuiltAheadAndForgottenBehind`,
  `theFirstChunksAreBareFloor`, `theStartIsNeverEmpty`, `roomsFollowEachOther`,
  `noHighSlippersInTheFirstSeconds`, `runsLastLongEnoughToBeFunAndAlwaysEnd`,
  `aSeedAndTheSameTapsGiveTheSameRunAsTheReleasedGame`, `theLessonRunIsTheSameAsTheReleasedGames`

### Requirement: The store screenshots come from a fixed demo

A debug build launched with the `demo` extra SHALL play fixed runs (`Demo.SEED`, and the run of
the day of `Demo.DAILY_DAY`) with `Demo.input` deciding every step, with no lesson and no power-up
explanations, standing still at each of `Demo.STOPS` until a tap and letting go at
`Demo.PILOT_UNTIL`. Both runs SHALL be free of hits and stumbles until then, the same at every
stop every time, and caught soon after. A release build ignores the extra.

Captures taken from live runs kept catching the kid mid-stumble.

#### Scenario: the demo
- **WHEN** both demo runs play on autopilot **THEN** no hit or stumble happens before `PILOT_UNTIL`, at every stop the kid is not stumbling and has eaten, and the run ends caught
- **WHEN** a demo run plays twice **THEN** the worlds at the stops are equal
- **WHEN** the app is launched with the extra and Play is tapped **THEN** it stands still at the first stop with the engine's score for it, goes on after a tap, and ends on its own
- *Verifies:* `theDemoRunsAreCleanAtEveryStop`, `theDemoRunsEndSoonAfterThePilotLetsGo`,
  `theDemoIsTheSameEveryTime`, `theDemoStandsStillAtEachStopAndEndsOnItsOwn`

### Requirement: A run can be played from start to being caught

A run SHALL play in the app until she catches the kid, then show the final score and record the
run; Retry SHALL start the next run, and the run of the day SHALL keep today's best.

#### Scenario: the flow
- **WHEN** a run is played in the app until the final score shows **THEN** one run and a best score above zero are stored; retrying starts a new one, and after three runs a best for today exists
- *Verifies:* `aRunEndsCaughtAndTheNextOneStarts`

### Requirement: A run waits while the app is away and survives turning the phone

When the app is paused (a call, another app), a run in progress SHALL stop and show "Paused" until
a tap, which goes on with the same run; the same when the window loses focus without the app
pausing (the notification shade). The tap that resumes a run SHALL NOT also make the kid jump. Recreating the activity (turning the phone) SHALL bring
back the same run, paused, not a new one from zero. A run lost because the
system closed the app in the background SHALL wait at its start for a tap, not run off unseen.

#### Scenario: interrupted
- **WHEN** the app is paused and resumed mid-run **THEN** "Paused" shows and the score does not move for 2 s; a tap goes on with the same run
- **WHEN** the activity is recreated mid-run **THEN** the run comes back paused with at least the score it had
- **WHEN** the window loses focus mid-run **THEN** "Paused" shows and the run does not move
- **WHEN** a paused run is tapped **THEN** it goes on and the kid is still on the floor (`vy` 0)
- *Verifies:* `aRunWaitsWhileTheAppIsAwayAndSurvivesARotation`, `aRunWaitsWhenTheWindowLosesFocus`,
  `theTapThatResumesARunDoesNotJump`

#### Scenario: the system closed the app
- **WHEN** the screen comes back with its saved state and no run in memory **THEN** "Paused" shows with a score of 0, and a tap starts the run
- *Verifies:* `aRunLostWithTheProcessWaitsAtItsStart`

### Requirement: Back pauses before it leaves

Back during a run SHALL pause it, never end it; back on a paused run SHALL leave to the home. A
run left like that SHALL be recorded once, exactly as if it had ended there (the run, its score for
the best and, in the run of the day, the day's best, its croquetas and golden croquetas and what
they unlock), with no result screen: what it unlocked SHALL be said in a short message instead. A
run left before it moved SHALL leave no trace, and a lesson run left from the pause SHALL keep all of that
but not count as a run, so the next one is the lesson again. A challenge run is no different, and its challenge SHALL stay
on the home.

#### Scenario: back during a run
- **WHEN** back is pressed mid-run **THEN** "Paused" shows and nothing is stored; a tap goes on and the next back pauses again
- **WHEN** back is pressed on the paused run **THEN** it is left once, as it stood, however many times back is pressed
- **WHEN** a paused run is left **THEN** the home shows, with one more run and the score on screen as the best, and no result; the run of the day's score is also the day's best
- **WHEN** the player taps after leaving **THEN** the run stays still
- **WHEN** a run is left at time 0 **THEN** nothing is stored; **WHEN** the lesson is left **THEN** its score and croquetas are stored, no run is counted and the next run is the lesson
- **WHEN** the run left completes the croquetas of a slipper **THEN** "New slipper unlocked" shows on the way home
- **WHEN** a paused challenge run is left **THEN** the same is stored and the challenge is still on the home
- *Verifies:* `backPausesTheRunAndASecondOneLeavesItOnce`, `aRunResumedAfterBackPausesAgainOnTheNextBack`,
  `backPausesARunAndLeavingItCountsItsScoreOnce`, `aRunOfTheDayLeftFromThePauseCountsForTheDay`,
  `aChallengeRunLeftFromThePauseCountsAndTheChallengeStays`,
  `aLeftLessonIsNoRunYetAndAnUnmovedRunLeavesNoTrace`, `aLessonLeftFromThePauseIsOfferedAgain`, `whatALeftRunUnlocksIsAnnounced`
