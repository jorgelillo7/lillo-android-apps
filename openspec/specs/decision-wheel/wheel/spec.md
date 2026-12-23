# Capability: wheel

A wheel of options the user spins to decide, where each option's slice of the circle is
its real chance of winning, recently accepted results are less likely to come up again,
and the user's wheels, history and settings persist.

- **Source:** `apps/decision-wheel/domain/` (`DecisionEngine`, `Spin`, `Model`,
  `ClickSynth`), the persistence and screens in `apps/decision-wheel/app/`
- **Verified by:** `apps/decision-wheel/domain/src/test/`,
  `apps/decision-wheel/app/src/test/` (the `WheelFlowTest` end-to-end flow, the
  `WheelRotationTest`, the `ShortcutFlowTest`, the `WheelResultTest`, `HomeMenuTest` and `EditScreenTest` screen
  tests, the `WheelsViewModelTest`, the `StoredStateTest`, the `ShortcutsTest`, the `DeletedWheelShortcutTest` and the screenshot tests)

---

### Requirement: A slice's size is its chance, and the landing is uniform

Each option still in play SHALL get a slice whose share of the circle equals its weight
over the total, laid out in the user's order. A spin SHALL end at a uniformly random angle
after several full turns (`Spin.plan`), so each option wins with its share; a harder fling
SHALL add time. The option under the fixed top pointer after a turn SHALL be the winner.

The wheel is only honest if what is drawn is what is drawn from; a landing that favoured
some angles would make the picture lie.

#### Scenario: shares and landing
- **WHEN** options weighted 1, 0.25 and 0.75 are laid out **THEN** their slices sweep 0.5, 0.125 and 0.375 of the circle, in that order
- **WHEN** four equal slices are turned to 0°, 100°, 190° and 10° **THEN** the pointer reads the first, third, second and fourth, and a rotation of whole extra turns reads the same slice
- **WHEN** 20,000 seeded spins land on a wheel of weights 1 and 0.25 **THEN** the small slice wins between 18 % and 22 % of them
- **WHEN** a soft and a hard fling are planned from the same angle **THEN** the soft one still turns more than four full turns and the hard one lasts longer
- *Verifies:* `segmentsShareTheCircleByWeight`, `pointerReadsTheSegmentUnderTheTop`,
  `uniformLandingMatchesTheWeights`,
  `spinsTurnSeveralTimesForwardAndLongerWhenFlungHarder`

### Requirement: An option can have more chances

In the editor each option SHALL have one, two or three chances (`Wheel.chances`, one when it says
nothing), and its slice SHALL be that many times wider, on the wheel and on the home's small one, so it
wins that much more often. A recent result's penalty SHALL apply on top, and more chances SHALL never
be marked as "picked recently". A wheel saved before chances SHALL read with one each.

#### Scenario: chances
- **WHEN** b has three chances and a one **THEN** their slices sweep 0.75 and 0.25, and 20,000 spins give b between 73 % and 77 %; a stored figure over three counts as three
- **WHEN** a has two chances and was just accepted **THEN** it weighs 0.5 against 1.0
- **WHEN** a wheel holds chances, or none, on disk **THEN** they read back, or every option has one
- *Verifies:* `anOptionWithMoreChancesGetsAWiderSliceAndWinsThatOften`,
  `aRecentResultIsPenalisedOnTopOfItsChances`, `onlyARecentResultIsMarkedWhateverItsChances`,
  `theChancesOfAnOptionStillRead`, `wheelWithChances`

### Requirement: Recently accepted results are less likely, for a while

With "avoid repeats" on, the most recent distinct accepted results of the wheel (newest
first) SHALL get the chance multipliers `DecisionEngine.RECENT_PENALTIES` = 0.25, 0.5 and
0.75, so at most three options are penalised; options never accepted keep full weight.
History older than `RECENT_WINDOW_MILLIS` (30 days) SHALL NOT penalise, and with the
setting off every option SHALL weigh the same. Vetoed options SHALL be left out and the
order kept. Only accepted results count as history.

Without the penalty a wheel that keeps landing on the same dinner stops being a decision
aid; the cap and the window stop an old result from haunting an option forever.

#### Scenario: weights
- **WHEN** there is no history **THEN** every option has the same weight
- **WHEN** three results were accepted, one 1 day ago, one 3 and one 6 days ago **THEN** the newest weighs 0.25, the next 0.5, the third 0.75 and an unused option 1.0
- **WHEN** the only result is 40 days old, or the setting is off **THEN** nothing is penalised
- **WHEN** an option is vetoed **THEN** it is out and the others keep their order
- **WHEN** four distinct results were accepted, the newest twice **THEN** the three newest distinct ones weigh 0.25, 0.5 and 0.75 and the fourth 1.0
- **WHEN** a spin's result is turned down with "Spin again" **THEN** nothing enters the history until a result is accepted
- **WHEN** a result was accepted a minute ago **THEN** with "avoid repeats" on its chip is marked recent and the hint explains the smaller slice; with it off nothing is marked
- *Verifies:* `avoidRepeatsMarksARecentResultAsLessLikely`, `withAvoidRepeatsOffNothingIsMarkedRecent`,
  `everyOptionHasTheSameWeightWithoutHistory`,
  `recentResultsGetLessChanceNewestFirst`, `oldHistoryAndDisabledSettingDoNotPenalise`,
  `vetoedOptionsAreOutAndOrderIsKept`, `onlyTheThreeNewestDistinctResultsArePenalised`,
  `spinAPresetWheelAndAcceptTheResult`

### Requirement: The wheel reads well and clicks as it turns

Neighbouring slices, including the last and the first, SHALL never share a colour, cycling
a palette (`colorSlots` requires at least three colours). The number of boundaries crossed
between two rotations SHALL drive the click: during a spin, a frame that crosses at least
one boundary SHALL tick (a haptic tick, and the sound when sound is on), at most about 40 times a
second. Turning the wheel by hand SHALL NOT tick. The click sound SHALL be a short WAV, written and
loaded when a wheel opens, so the first spin's ticks are heard.

#### Scenario: colours and click
- **WHEN** 1 to 20 slices are coloured from a palette of six **THEN** no two neighbours match, the last and first included
- **WHEN** four equal slices turn from 10° to 80°, 80° to 100° and 0.5° to 720.5° **THEN** 0, 1 and 8 boundaries are crossed
- **WHEN** the click is rendered **THEN** it has 500 to 1,500 samples and its WAV starts with `RIFF` and is 44 bytes plus two per sample
- **WHEN** a wheel opens **THEN** the click's WAV is in the cache before the first spin
- **WHEN** the wheel is dragged round slowly by hand **THEN** it turns and nothing ticks
- **WHEN** a spin plays with the sound on **THEN** it ticks at least once and the ticks never outnumber one per 25 ms of the spin; with the sound off it never ticks the sound
- *Verifies:* `neighboursNeverShareAColour`, `countsBoundariesForTheClick`,
  `clickIsShortAndProducesAValidWav`, `spinAPresetWheelAndAcceptTheResult`,
  `aSlowDragTurnsTheWheelWithoutTickingAndTakesTheResultAway`,
  `aSpinTicksWithTheSoundOnNoFasterThanAboutFortyASecond`, `withTheSoundOffASpinNeverTicksTheSound`

### Requirement: Favourites lead, shortcuts follow use, presets can be restored

Wheels SHALL list favourites first, each group in the user's order. Launcher shortcuts
SHALL be the favourites then the most recently used wheels, up to `AppState.MAX_SHORTCUTS`
= 3. A shortcut SHALL open its wheel ready to spin; one to a wheel deleted since SHALL leave the
user on the home. Deleting a wheel SHALL turn off a shortcut to it the user pinned, with a message saying
the wheel was deleted, and restoring an example wheel SHALL turn its shortcut on again. Its short label SHALL be the name cut to 25 UTF-16 units, never through a
surrogate pair, and through a character only when the first character alone is longer than the
label; a name the launcher refuses SHALL leave that shortcut out. Restoring presets SHALL bring back only the example wheels that were deleted, never
overwriting an edited one or the user's own.

#### Scenario: order, shortcuts and presets
- **WHEN** wheels c and b are starred in that order **THEN** the list is b, c, a, d, and unstarring b removes its star
- **WHEN** d is a favourite and d, c, a were used most recently in that order **THEN** the shortcuts are d, c, a; with no history and no favourite there are none
- **WHEN** presets are restored after one was deleted and another edited **THEN** the deleted one returns after the user's wheels and the edited one, with its new name and star, is kept
- **WHEN** two favourites and two other recently used wheels are candidates **THEN** only three shortcuts are offered, the favourites first
- **WHEN** the app is opened from a shortcut **THEN** its wheel shows ready to spin; from a shortcut to a deleted wheel **THEN** the home shows
- **WHEN** a wheel with a shortcut is deleted, and then comes back **THEN** its shortcut is turned off, and then on
- **WHEN** a name longer than 25 units has an emoji across the cut **THEN** the short label stops before the emoji
- **WHEN** the name's first character alone is longer than 25 units **THEN** the label is its first 25 units, or 24 when the 25th would split a surrogate pair, never empty
- *Verifies:* `favouritesComeFirstKeepingTheUsersOrder`, `shortcutsAreFavouritesThenRecent`, `shortcutsStopAtThree`,
  `restoringBringsBackOnlyDeletedPresets`,
  `restoringPresetsBringsBackOnlyTheMissingOnes`,
  `aShortcutOpensItsWheelAndOneToADeletedWheelStaysHome`, `aLongNameIsCutWithoutSplittingACharacter`,
  `aDeletedWheelsShortcutIsTurnedOffAndComesBackWithTheWheel`

> **GAP — unverified.** How a launcher shows a pinned shortcut once turned off has no test here.

### Requirement: State persists, history is capped, an old save still loads

The wheels, the history and the sound setting SHALL survive a JSON round trip; the history
SHALL be kept newest first and capped at `AppState.MAX_HISTORY` = 300 results, and a
state saved by version 1 (no favourites) SHALL still load with nothing starred. Saving
SHALL add a new wheel or replace the one with the same id in its place; deleting a wheel
SHALL drop its history and no one else's; accepting SHALL record the decision newest first.

#### Scenario: persistence
- **WHEN** a state with a wheel, a decision and the sound off is encoded and decoded **THEN** it is equal
- **WHEN** 310 decisions are added **THEN** 300 remain and the last one added is first
- **WHEN** a JSON saved without favourites is read through the app's store decoder **THEN** the wheel is not a favourite
- **WHEN** the JSON the released app writes (wheels, a favourite, history, both settings off) is read through the app's store decoder **THEN** every field comes back as written
- **WHEN** a new wheel is saved, then an existing one with the same id **THEN** the first is appended and the second replaces the original in its place
- **WHEN** a wheel with decisions is deleted **THEN** only its decisions go
- **WHEN** two results are accepted **THEN** the later is first; clearing a wheel's history empties it
- **WHEN** avoid-repeats and sound are turned off and a wheel is starred **THEN** the stored state shows them and lists the starred wheel first
- **WHEN** the home's menu entries Sound and Avoid repeats are tapped **THEN** each flips its setting: an entry that is on turns it off and one that is off turns it on, and the other setting is untouched
- *Verifies:* `theSoundEntryTurnsASoundThatIsOnOff`, `theSoundEntryTurnsASoundThatIsOffOn`,
  `theAvoidRepeatsEntryTurnsTheSettingOffWhenItIsOn`, `theAvoidRepeatsEntryTurnsTheSettingOnWhenItIsOff`,
  `stateSurvivesAJsonRoundTrip`, `historyIsNewestFirstAndCapped`,
  `stateSavedByVersion1StillLoads`, `theStateTheReleasedAppWritesStillReads`,
  `savingAddsANewWheelAndReplacesAnExistingOne`,
  `deletingAWheelDropsItsHistoryOnly`, `acceptingRecordsTheDecisionNewestFirst`,
  `settingsAndFavouritesAreSaved`

### Requirement: The home shows the last result when there is room

The home SHALL show the latest decision whose wheel still exists in a card under the wheels,
with that wheel's name and day and a "Spin again" button that opens the wheel; with no decision
yet, the card SHALL offer a first spin on the first favourite, else the first wheel. The card
SHALL show only while the list is unscrolled and leaves at least 240dp free under the wheels
(more as the font grows),
and never on short screens. Where the card does not show, the last decision SHALL be a compact
line under the title instead; it SHALL never be said in both places. When an option has been
accepted more than once, the most picked option and its count SHALL be a line under the title.

#### Scenario: the last result card
- **WHEN** the history holds a decision for a deleted wheel and older ones **THEN** the last result is the newest decision whose wheel exists; with no history the first spin is offered on the favourite
- **WHEN** the home has two wheels and decisions, or none, in either look **THEN** the card shows the last result, or the first-spin invitation
- **WHEN** ten wheels fill the screen **THEN** no card shows and the last decision is a line under the title; at twice the font size the card shows only where it fits
- **WHEN** the card shows **THEN** no line under the title repeats it
- **WHEN** the home is shown on a phone turned sideways **THEN** no card shows and the last decision is a line under the title
- **WHEN** one option was accepted twice **THEN** a line under the title names it as the most picked, with its count
- **WHEN** a result was just accepted and the user goes back home and taps "Spin again" **THEN** that wheel opens
- *Verifies:* `theHomeOffersTheLastResultElseAFirstSpinOnTheFavourite`, `homePortrait`,
  `homePortraitLight`, `homeFirstSpin`, `homeFirstSpinLight`, `theLastResultNeedsRoom`,
  `theLastResultIsSaidOnce`, `theLastResultNeverShowsOnShortScreens`,
  `theMostPickedOptionIsALineUnderTheTitle`, `homeLargestFont`, `spinAPresetWheelAndAcceptTheResult`

### Requirement: The result card names the slice under the pointer

The result card SHALL show only while its option is the slice under the pointer. Whatever moves
the slices outside a spin SHALL take the card away: turning the wheel by hand, clearing the
vetoes, editing the wheel's options, clearing its history (which lifts the recent penalties). A
trip to Edit or a rotation that changes none of them SHALL keep the card. History SHALL be locked
while a spin runs, and an option vetoed and then removed from the wheel SHALL leave no veto
behind. Tapping an option vetoes it for this wheel's spins; with fewer than two options left the
wheel SHALL NOT spin.

"Let's go!" records what the card says; a card that no longer matches the pointer would record
an option the wheel did not land on, or one it no longer has.

#### Scenario: the card and the pointer agree
- **WHEN** the wheel is dragged by hand under the fling speed after a spin **THEN** the card goes and Spin is offered
- **WHEN** an option is vetoed, the wheel spun and the vetoes cleared **THEN** the card goes
- **WHEN** the user leaves the wheel and comes back with nothing changed **THEN** the card is still there
- **WHEN** the winner and the vetoed option were removed from the wheel while away **THEN** the card and "Clear vetoes" are gone
- **WHEN** a spin is running **THEN** History cannot be opened; **WHEN** the history is cleared with a result showing **THEN** the card goes
- **WHEN** three of four options are vetoed **THEN** Spin is disabled
- *Verifies:* `aSlowDragTurnsTheWheelWithoutTickingAndTakesTheResultAway`, `clearingTheVetoesTakesTheResultAway`,
  `aResultSurvivesATripAwayUnlessTheOptionsChanged`, `clearingTheHistoryTakesTheResultAwayAndWaitsForTheSpin`,
  `aWheelWithOneOptionLeftCannotSpin`

### Requirement: A screen reader hears the result and each option's state

When the wheel stops its result SHALL be announced. Each option SHALL read as a checkbox: off and
"Left out" when vetoed, and "picked recently" after its name when its slice is smaller for that.

#### Scenario: what is spoken
- **WHEN** Pizza was accepted a minute ago and Burger is vetoed **THEN** Pizza reads "Pizza, picked recently", on, and Burger reads off, "Left out"
- **WHEN** a spin ends **THEN** the wheel, a live region, says "It's decided!" and the winner
- *Verifies:* `theResultAndTheChipsStatesAreSpoken`

### Requirement: The winner can be taken out for another spin, and the decision sent

The result card SHALL offer to take the winner out and spin again: it is vetoed and the wheel spins among
the rest. When one option is left it SHALL be shown as the result with no more spins to offer. Once a
result is accepted, the message that it was saved SHALL offer to share it as text, with the wheel's name
and the store link; the message SHALL go when another spin starts, so Share never sends an earlier
result. A second tap on a card already leaving SHALL do nothing.

That is how a group uses a wheel for turns and raffles; and it decides for people who are in a chat.

#### Scenario: down to the last one
- **WHEN** the winner of three is taken out twice **THEN** each spin lands on one of those left, the pointer agrees, the one taken out reads as left out, and the last one shows with only "Let's go!"
- *Verifies:* `takingTheWinnerOutSpinsAmongTheRestUntilOneIsLeft`

#### Scenario: sharing
- **WHEN** a result is accepted and "Share" tapped **THEN** that option is shared
- **WHEN** a result is accepted, another spin accepted at once and "Share" tapped **THEN** the second is shared, alone
- **WHEN** "Let's go!" or "Take it out" is tapped twice **THEN** one decision is recorded, or one option taken out
- **WHEN** a decision with no option is accepted or found on disk **THEN** it is not stored nor shown
- *Verifies:* `shareSendsTheLastResultAccepted`, `aDoubleTapOnTheCardCountsOnce`, `aBlankDecisionIsIgnored`,
  `anAcceptedResultCanBeShared`

### Requirement: Editing a wheel

A wheel SHALL need a name and at least two distinct options, each trimmed. An option already in
the list SHALL NOT be added again. An option typed but not added with Add or Done SHALL count, and
Save SHALL keep it. A list pasted or typed into it, one option per line or between commas or
semicolons, SHALL add them all (the comma of a number does not count). Tapping an option SHALL let its
text be changed in its place, keeping its chances; a blank or repeated text changes nothing. Deleting a wheel, and leaving the editor with something typed or changed, SHALL ask first.

#### Scenario: editing
- **WHEN** one option is added and a second is left typed in the field **THEN** Save is enabled and saves both
- **WHEN** "Pizza" is added twice, the second time with spaces around it **THEN** the list has one "Pizza"; Save waits for a name and a second option, and a cleared name disables it again
- **WHEN** back is pressed with an option typed **THEN** the editor asks, and leaves only on "Discard"; with nothing changed it leaves at once
- **WHEN** Delete is tapped and the dialog cancelled **THEN** nothing is deleted; confirmed **THEN** the wheel is deleted
- **WHEN** three lines are pasted, and "Eva, Hugo" typed and saved **THEN** the wheel has the five
- **WHEN** an option with three chances is changed in its row, by Done or straight to Save **THEN** the new text is in its place with its chances; a fourth tap on them comes back to one
- **WHEN** the last of eight options is changed with 200 dp of height, a phone sideways with its keyboard up **THEN** its field is on screen, the ones above scrolled away
- **WHEN** an option is tapped, scrolled out of the list and the new-option field tapped **THEN** scrolling the option back does not take the focus from it
- **WHEN** the phone is folded or turned while an option is being typed **THEN** it still has the focus and its text, also when its row is not on screen at first in the new shape; typing elsewhere by then, it does not take it. The name and the new option keep theirs too
- **WHEN** an option is tapped **THEN** the caret is after its text
- **WHEN** the keyboard opens over the name, the new option or an option's row on a phone sideways **THEN** the field is whole above it
- **WHEN** only the chances changed and back is pressed **THEN** the editor asks
- *Verifies:* `aPastedListGoesStraightIn`, `aPastedListBecomesItsOptions`,
  `anOptionIsChangedInItsPlaceAndKeepsItsChances`, `anOptionIsChangedInItsPlaceUnlessTheNewTextIsBlankOrTaken`,
  `changingOnlyTheChancesAsksBeforeLeaving`, `theOptionBeingChangedTakesTheFocusOnlyWhenTapped`, `theOptionBeingChangedKeepsTheFocusWhenThePhoneIsFolded`,
  `anOptionBeingTypedKeepsTheFocusWhenThePhoneIsTurnedAndBack`, `theNewOptionKeepsTheFocusWhenThePhoneIsTurned`,
  `theCaretOpensAfterTheText`, `theFieldBeingTypedInIsWholeAboveTheKeyboard`, `theOptionBeingChangedIsSeenInLittleRoom`, `anOptionLeftInTheFieldIsSavedWithoutTappingAdd`, `aNameAndTwoDistinctOptionsAreNeeded`,
  `deletingAsksFirst`, `backWithSomethingTypedAsksBeforeDroppingIt`, `backWithNothingTypedLeavesAtOnce`

### Requirement: Spinning, accepting and creating works end to end

A user SHALL be able to spin a wheel and accept the result, and to create a wheel, through the
real app.

#### Scenario: spin and accept
- **WHEN** the user opens the eat-out preset, spins and accepts
- **THEN** one decision is stored for that wheel with one of its options, home shows it, and "Spin again" opens that wheel
- *Verifies:* `spinAPresetWheelAndAcceptTheResult`

#### Scenario: create a wheel
- **WHEN** the user creates a wheel "Smoke" with options One, Two and Three
- **THEN** it is saved with those options and opens ready to spin
- *Verifies:* `createAWheel`

### Requirement: A spin survives the activity being recreated

Turning the phone mid-spin SHALL NOT lose the spin: the wheel SHALL start again at the angle the
spin was heading for and show the option under the pointer as the result. A finished spin SHALL
keep its angle when the activity is recreated.

#### Scenario: rotation
- **WHEN** the activity is recreated 400 ms into a spin **THEN** the result card shows, and accepting it stores the option under the pointer
- **WHEN** the activity is recreated after a spin has landed **THEN** the wheel's angle is unchanged
- *Verifies:* `aSpinSurvivesTheActivityBeingRecreated`
