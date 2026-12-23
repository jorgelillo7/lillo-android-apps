# Capability: challenges-and-progress

A run of the day, challenge links that replay a friend's seed and score, croquetas that
unlock skins, and the best score and totals kept on the phone.

- **Source:** `apps/slipper/domain/` (`Challenges`, `Daily`, `Sprites`),
  `apps/slipper/app/` (`SlipperViewModel`, the `JsonStore`), `core/sharelink`
- **Verified by:** `apps/slipper/domain/src/test/` (`EngineTest`, `GoldenTest`),
  `apps/slipper/app/src/test/` (`SlipperViewModelTest`, `HudAndVerdictTest`,
  `ChallengeFlowTest`, `DailyAtMidnightFlowTest`, `RecetarioFlowTest`, `StoredStateTest`)

---

### Requirement: A challenge travels in a link and carries the game version

A challenge (seed and score) SHALL travel in a link starting `https://jorgelillo7.github.io/c/#`,
read back equal from a message holding it and as nothing from text without one. A link
SHALL carry the game version (`GameConfig.VERSION`): a link written now holds it, one
written for version 1 reads back as version 1 and as not the same run (`sameRun` false),
and a current one as the same run. A link whose score is below 0 or above
`Challenges.MAX_SCORE`, or whose version is not between 1 and `Challenges.MAX_VERSION`, SHALL
read as nothing; any seed is a run, and a newer game's version still reads. Links the released
versions wrote (version 2 from 1.0 to 1.5, version 3 since 1.6) SHALL keep reading the same. A
link with no version (no release wrote one; only the 0.1 prototype) reads as this version's. A
challenge made with another version of the game SHALL carry a note on the home that the run will
differ.

#### Scenario: the link
- **WHEN** a challenge of seed 123456789 and score 1240 is linked **THEN** the link has the prefix and reads back equal from "¿Me ganas? <link>"; "no link here" reads as nothing
- **WHEN** a link made for version 1 is read **THEN** its version is 1 and it is not the same run; a current one is
- **WHEN** a link is made now **THEN** its decoded payload contains the current `VERSION` as `"v"` (the current `VERSION`)
- **WHEN** the app imports a challenge text **THEN** the challenge is set and its seed is the next one until dismissed, after which the previous seed returns
- **WHEN** it imports text without a challenge **THEN** the invalid-link flag is set until dismissed
- **WHEN** a challenge link is made for seed 5 and score 321 **THEN** it reads back as that challenge
- **WHEN** a link carries a score of −5, a score above `MAX_SCORE`, version 0 or a version above `MAX_VERSION` **THEN** it reads as nothing; version 4 reads as version 4
- **WHEN** literal links as versions 3 and 2 wrote them (version 2's not the same run), a version-1 one, one without a version, one with a negative seed and an unknown key, and the website's `?d=` form are read **THEN** each reads back as the challenge it holds; the game writes the version-3 one byte for byte; a `?d=` form with a broken escape (`%zz`, a trailing `%`) reads as nothing
- *Verifies:* `aChallengeTravelsInALink`, `aChallengeLinkCarriesTheGameVersion`, `aChallengeNoRunCouldScoreIsRefused`,
  `linksAlreadySharedStillRead`, `aChallengeWithAbsurdNumbersIsRefusedOrPlays`, `aLinkMadeNowWritesItsVersionToo`, `aChallengeLinkSetsTheSeedUntilDismissed`,
  `textWithoutAChallengeIsReported`, `theChallengeLinkCarriesSeedAndScore`

#### Scenario: another version's challenge on the home
- **WHEN** the home shows a challenge from another version **THEN** the note is there; from this version it is not
- *Verifies:* `aChallengeFromAnotherVersionIsNotedOnTheHome`, `aChallengeFromThisVersionHasNoNote`

### Requirement: A challenge outlives closing the game while its link is in Recents

A challenge SHALL not be stored; the game reopened from Recents with the link that brought it SHALL
show it again.

#### Scenario: reopened from Recents
- **WHEN** Android reopens the game with a challenge link it had already delivered **THEN** the home shows the challenge
- *Verifies:* `theChallengeIsStillThereWhenTheGameIsReopenedFromRecents`

### Requirement: A link opened during a run goes to the home once

A challenge link opened while a run or its result is on screen SHALL go back to the home, where
the challenge shows. It SHALL do so once: turning the phone (the activity recreated) during a
challenge run SHALL keep the same run going, not go back to the home.

#### Scenario: a link while playing
- **WHEN** a challenge is imported **THEN** it is announced once; once shown it is no longer announced, and the challenge stays
- **WHEN** a challenge run is going and the phone is turned **THEN** the run is still on screen with its score; **WHEN** another link then arrives **THEN** the home shows with its challenge
- *Verifies:* `anImportedChallengeIsAnnouncedOnceWhileItStays`,
  `aChallengeRunSurvivesARotationAndANewLinkDuringARunGoesHome`

### Requirement: The result reads as a verdict

Against a challenge, the result SHALL read as won above its score, a tie at its score, and lost
below it, naming the challenge's score. Without a challenge, a score above a best that is above
0 SHALL read as a new record; the first run and a score below the best show no verdict.

#### Scenario: verdicts
- **WHEN** a run scores 1311, 1310 or 900 against a challenge of 1310 **THEN** it reads won, a tie, or lost naming 1,310
- **WHEN** a run scores 1310 with no challenge **THEN** over a best of 100 it is a new record; over a best of 0 there is no verdict; 90 against 100 has none
- *Verifies:* `aScoreAboveTheChallengeBeatsIt`, `aScoreEqualToTheChallengeIsATie`,
  `aScoreBelowTheChallengeNamesItsScore`, `withoutAChallengeABetterScoreThanTheBestIsARecord`,
  `theFirstRunSetsNoRecord`, `aScoreBelowTheBestHasNoVerdict`

### Requirement: The run of the day is the same all day

The daily seed SHALL be the same for the whole day and today's best SHALL be kept from
the best of the day's runs, starting from zero on a new day. Until it is played on the day,
the home SHALL mark it as not played today, in words. A run of the day SHALL count for the day
it was started on, even when she catches the kid after midnight.

#### Scenario: the daily run
- **WHEN** two daily runs score 300 and 200 **THEN** today's best is 300, and on the next day it reads 0 and the seed differs from the previous day's
- *Verifies:* `theRunOfTheDayIsTheSameAllDayAndKeepsTodaysBest`

#### Scenario: caught after midnight
- **WHEN** a run of the day starts before midnight and ends after it **THEN** its score is kept as the best of the day it started on, and the new day reads as not played
- *Verifies:* `aRunOfTheDayCaughtAfterMidnightCountsForTheDayItStartedOn`

#### Scenario: not played today
- **WHEN** the home shows and the run of the day was last played on another day **THEN** its button carries the "Not played today" tag; played today, it does not
- *Verifies:* `theRunOfTheDayIsMarkedUntilPlayedToday`, `theRunOfTheDayPlayedTodayIsNotMarked`

### Requirement: Playing the run of the day every day makes a streak

The days in a row on which the run of the day was played SHALL be counted. From the second one the
home's button, the result and its picture SHALL say so ("🔥 4 days"). It SHALL stay on the home the
day after the last one, until that day passes without playing; then the next run of the day starts
at one. A save from before streaks counts its last day played. A date one or two days before the last one
played (a flight west, a corrected clock) SHALL change neither the streak nor the day it was last played,
and the home SHALL keep showing it, with the same run of the day, already played and with its best; further back than that the clock had been ahead, and it starts again
from that day. The home SHALL move to the new day when the app comes back and at midnight.

#### Scenario: a streak
- **WHEN** the run of the day is played twice on one day, once on the next and again three days later **THEN** the streak is 1, 2 and 1; it still reads 2 the day after the second and 0 the day after that; an ordinary run does not count
- **WHEN** a save with a run of the day and no streak is played on the next day **THEN** the streak is 2
- *Verifies:* `daysInARowMakeAStreakAndAMissedDayStartsAgain`, `aSaveFromBeforeStreaksStartsFromItsLastDay`,
  `theStreakAndTheErrandsReadBackToo`

#### Scenario: the date goes back
- **WHEN** a streak of 2 meets a date one or two days before its last day **THEN** the home still shows 2, runs of the day leave it as it is, and the day after the last one makes it 3; three days before, it starts at 1
- **WHEN** the errands of a day are done and the date goes back one or two days **THEN** the same errands show, done, and pay nothing more; three days before, that day's are new
- **WHEN** the run of the day is played after the date went back a day **THEN** it is the one played last, the home does not mark it as not played, and a better score is a record and its best
- *Verifies:* `aDateSetBackADayOrTwoKeepsTheStreakAndPaysNoErrandTwice`,
  `afterTheDateGoesBackTheRunOfTheDayIsStillTheOnePlayed`

#### Scenario: a new day with the app open
- **WHEN** the app comes back on another day **THEN** the home shows the new day's run and errands
- **WHEN** a run begun before midnight ends after it **THEN** it does the errands of the day it was begun on
- *Verifies:* `theHomeMovesOnToTheNewDayWhenTheAppComesBack`, `aRunBegunBeforeMidnightIsJudgedByThatDaysErrands`

### Requirement: Grandma has three errands a day

Each day SHALL have three errands of different kinds, the same for everyone, from the day alone:
eat croquetas, close ones, score, seconds, or how far through the house, each in a single run. The
first run that does one SHALL earn a golden croqueta for it, once a day; any run counts, also one
left from the pause, but not the first run ever; it is judged by the errands of the day it was begun on.
A date set back a day or two SHALL keep the last day's errands. The home SHALL list them with a tick on those done
once a run has been played, and the result SHALL name those the run did. They SHALL read what the
run already counts: the simulation and the challenge links stay the same.

#### Scenario: the day's errands
- **WHEN** a week's errands are asked **THEN** they are the recorded ones; over 400 days they are always three different kinds and every kind comes up
- **WHEN** each kind is checked against a run **THEN** it reads only its own count, from its amount up
- **WHEN** a run does the three errands **THEN** three golden croquetas and the recipe they make are earned; another such run that day earns nothing, and the next day's does; in the first run ever nothing is earned
- **WHEN** the home shows before any run **THEN** there are no errands on it
- *Verifies:* `aDaysErrandsAreFixed`, `threeDifferentKindsEveryDayAndEveryKindComesUp`,
  `eachKindReadsItsOwnPartOfTheRun`, `anErrandDoneAlreadyIsNotDoneAgain`, `theFactsOfARunAreWhatItCounted`,
  `anErrandGivesAGoldenCroquetaOnceADay`, `theErrandsAreNotOnTheHomeBeforeTheFirstRun`, `homeErrands`,
  `homeErrandsLight`, `homeErrandsLandscape`, `homeErrandsLargeFont`

### Requirement: The run of the day's result and a record are shared as a picture

The result of a run of the day, and of a new record that answers no friend's challenge, SHALL offer
"Share the picture" in place of "Challenge a friend": a square PNG with the house, the game's name,
what it was (the run of the day and its streak, or a new record), the day, the score, the croquetas
and the golden ones, sent with a message holding the challenge link to the same run. The lesson's
slippers are not its seed's, so it is never shared.

A group chat is the game's only channel, and a picture travels better there than a link.

#### Scenario: sharing the day's result
- **WHEN** a run of the day ends and "Share the picture" is tapped **THEN** there is no challenge button, a PNG is written and the share sheet opens with it and the message
- *Verifies:* `theRunOfTheDayResultSharesAPictureWithTheLink`

#### Scenario: sharing a record
- **WHEN** a run beats an earlier best **THEN** the picture is offered and not the challenge; below the best, or against a friend's challenge, the challenge is; after the lesson neither is
- *Verifies:* `aRecordIsSharedAsAPicture`, `aRunThatIsNoRecordIsSentAsAChallenge`,
  `aRecordAgainstAFriendIsAnsweredWithTheChallenge`, `aLessonsRecordIsNotShared`, `recordCard`, `recordCardLight`,
  `recordOffersThePicture`, `recordOffersThePictureLandscape`

### Requirement: Progress is kept, and croquetas unlock skins

A finished run SHALL keep the best score and add its croquetas to the totals, counting
runs. A locked skin SHALL be ignored when chosen; finishing a run with enough croquetas
(`unlockAt`) SHALL unlock it and then it can be chosen. The sound SHALL toggle to muted.
The pixel-art sprites file SHALL parse and contain the named sprites, a 34 × 40 kid.

#### Scenario: progress
- **WHEN** runs of 500 (3 croquetas) and 200 (2 croquetas) finish **THEN** the saved best is 500, runs 2 and croquetas 5
- **WHEN** a locked skin is chosen **THEN** it is ignored; finishing with its `unlockAt` croquetas reports it unlocked, and then choosing it sticks
- **WHEN** a locked slipper and a locked outfit are chosen **THEN** the saved choices stay the classic ones
- **WHEN** the sound is toggled **THEN** muted is stored
- **WHEN** the sprites file is parsed **THEN** kid, grandma, slipper and croqueta sprites exist and the first kid frame is 34 × 40
- *Verifies:* `aRunKeepsTheBestScoreAndAddsUpTotals`,
  `croquetasUnlockSkinsAndOnlyUnlockedOnesCanBeChosen`, `aLockedSlipperOrOutfitChosenIsIgnored`, `theSoundToggles`,
  `theSpritesFileParses`

### Requirement: Golden croquetas unlock recipes and the kid's outfits

Every `GOLDEN_PER_RECIPE` golden croquetas found over all runs SHALL unlock the next of
twelve recipes (saved as `golden` and `recipes`), and every four recipes SHALL unlock the next
kid outfit. A finished run SHALL report the recipes and the outfit it unlocked; a locked
outfit SHALL be ignored when chosen. The Recetario SHALL list the twelve recipes, the ones not
yet unlocked as "???"; a tap on an unlocked one SHALL open it as grandma tells it, in a few lines. A save written before these existed SHALL still read.

#### Scenario: recipes and outfits
- **WHEN** golden croquetas are 0, 2, 3, 13, 36 and 1000 **THEN** recipes unlocked are 0, 0, 1, 4, 12 and 12
- **WHEN** recipes are 0, 3, 4, 8 and 12 **THEN** the outfits unlocked are 1, 1, 2, 3 and 4
- **WHEN** runs find 2, then 1, then 9 golden croquetas **THEN** the second unlocks the first recipe, the third unlocks recipes 2 to 4 and the first outfit, and the saved totals follow
- **WHEN** a locked outfit is chosen **THEN** it is ignored, and once unlocked it sticks
- **WHEN** the Recetario opens with two recipes **THEN** their names show and the other ten read "???"
- **WHEN** an unlocked recipe is tapped **THEN** grandma's words for it show; tapping one still "???" opens nothing
- **WHEN** a save holds only golden, recipes and kidSkin **THEN** it reads, and an older save reads with the defaults
- *Verifies:* `threeGoldenCroquetasUnlockARecipeUpToTwelve`, `everyFourRecipesUnlockAnOutfit`,
  `goldenCroquetasUnlockRecipesAndEveryFourRecipesAnOutfit`, `onlyAnUnlockedOutfitCanBeChosen`,
  `theRecipeBookShowsTheEarnedRecipesAndHidesTheRest`, `theGoldenCroquetasRecipesAndOutfitReadBackToo`,
  `theSaveTheReleasedAppWritesStillReads`, `grandmasWords`, `grandmasWordsLight`, `grandmasWordsLandscape`,
  `grandmasWordsLargeFont`

#### Scenario: wearing an unlocked slipper from the result
- **WHEN** a run unlocks a slipper the kid is not wearing **THEN** the result offers "Wear it"; already wearing it, it says so and offers nothing
- *Verifies:* `anUnlockedSlipperNotWornOffersWearIt`, `anUnlockedSlipperAlreadyWornSaysSo`

#### Scenario: the croquetas to the next slipper
- **WHEN** a result has croquetas still to go for the next slipper and no slipper was just unlocked **THEN** it counts them; with a slipper just unlocked, or none left to unlock, no count shows
- *Verifies:* `theResultCountsTheCroquetasToTheNextSlipper`,
  `noCountShowsWhenASlipperWasJustUnlockedOrNoneIsLeft`, `noCountShowsWhenNoSlipperIsLeftToUnlock`

#### Scenario: wearing an unlocked outfit from the result
- **WHEN** a run unlocks an outfit the kid is not wearing **THEN** the result offers "Wear it"; already wearing it, it says so and offers nothing
- *Verifies:* `anUnlockedOutfitNotWornOffersWearIt`, `anUnlockedOutfitAlreadyWornSaysSo`
