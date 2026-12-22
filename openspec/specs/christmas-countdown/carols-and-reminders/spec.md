# Capability: carols-and-reminders

Carols played by an on-device music-box synthesiser (no audio files), a shuffled playlist
that does not repeat back to back, and reminders at the moments that matter.

- **Source:** `apps/christmas-countdown/domain/` (`Melody`, `ShuffledPlaylist`,
  `Reminders`), `apps/christmas-countdown/app/` (`MusicBoxPlayer`, `ReminderWorker`,
  `ReminderScheduler`, `SeasonNotifications`, the reminder card in `ChristmasApp`)
- **Verified by:** `apps/christmas-countdown/domain/src/test/` (`MelodyTest`,
  `ShuffledPlaylistTest`, `RemindersTest`), `apps/christmas-countdown/app/src/test/`
  (`MusicBoxPlayerTest`, `ReminderSchedulerTest`, `ReminderChainTest`, `ReminderWorkerTest`,
  `AdventFromNotificationTest`, `CountdownFlowTest`, `CarolsButtonTest`)

---

### Requirement: Carols are scores the synthesiser renders cleanly

A score line `name:beats | …` SHALL parse note names with sharps and rests to MIDI
numbers (A4 is 69 and 440 Hz, F#5 is 78, C4 is 60, a rest has no pitch or frequency) and
sum their beats. Every built-in carol SHALL fill whole bars and stay between MIDI 72 and
89, the music-box range. Rendering SHALL produce exactly the carol's duration of samples
at the given rate, with a peak between 20,000 and the 16-bit maximum; a non-looping
render SHALL be longer than a looping one, so the last note rings out.

#### Scenario: scores and synthesis
- **WHEN** `A4:1 | F#5:0.5 R:2 C4:1` is parsed at 120 bpm **THEN** the notes are 69, 78, a rest and 60, the total is 4.5 beats and A4 is 440 Hz
- **WHEN** each built-in carol is checked **THEN** its length is a whole number of bars and its pitches are within 72–89
- **WHEN** "Jingle Bells" is rendered at 8 kHz **THEN** the sample count matches its duration and the peak is between 20,000 and 32,767
- **WHEN** "Silent Night" is rendered without looping **THEN** it has more samples than the looped render
- *Verifies:* `parsesPitchesSharpsAndRests`, `carolsFillWholeBars`,
  `carolsStayInAMusicBoxRange`, `synthRendersAudibleUnclippedLoop`,
  `nonLoopingRenderLetsTheLastNoteRingOut`

### Requirement: One carol at a time, even across a rotation

The player SHALL run one job at a time: when it is stopped and started again (a rotation) while
a carol is still being synthesised, the new job SHALL wait for the stopped one before it renders.

Synthesis cannot be cancelled halfway, and the rendered cache and the playlist are not safe to
share between two threads.

#### Scenario: stop and play while rendering
- **WHEN** the player is stopped and started while the first carol renders **THEN** no second render starts until the first ends, and the next carol renders after it
- *Verifies:* `aStoppedCarolStillRenderingNeverRunsAlongsideTheNextOne`

### Requirement: The carols share the phone's speaker

Left on, the carols SHALL start as the app opens only if nothing else is playing; asked for with the
button, they SHALL stop other music. They SHALL play only while they hold the phone's audio focus: a
call SHALL silence them until it ends, another player SHALL stop them, and they SHALL not start while
the focus is refused. The button SHALL say whether they are on, so when they did not start or were
stopped one tap is enough to hear them. Turning the phone SHALL not stop them; leaving the app SHALL.

Opening a countdown must not cut off somebody's podcast.

#### Scenario: a call and another player
- **WHEN** the focus is lost for a moment and comes back **THEN** the carols stop and start again
- **WHEN** another app takes the focus for good **THEN** they stop, give the focus up and do not start again on their own
- **WHEN** the focus is refused **THEN** no carol starts; asked for again once it is free, they do
- *Verifies:* `theCarolsFallSilentDuringACallComeBackAfterItAndStopForAnotherPlayer`,
  `theCarolsDoNotStartWhileACallHoldsTheSpeaker`

#### Scenario: the app opens with the carols left on
- **WHEN** other music is playing **THEN** the carols do not start and the other music is not touched; one tap on the button starts them, turning the phone keeps them, and after another player stopped them one tap starts them again
- **WHEN** nothing is playing **THEN** they start, and leaving the app stops them
- *Verifies:* `theCarolsStartOnTheirOwnOnlyWhenNothingElsePlays`,
  `openedOverOtherMusicOneTapStartsTheCarolsAndTurningThePhoneKeepsThem`,
  `openedInSilenceTheCarolsStartAndLeavingTheAppStopsThem`

### Requirement: The playlist plays everything once a round and never repeats back to back

Every item SHALL play once per round, never the same item twice in a row (over 1,000
plays), and a single item SHALL simply repeat.

#### Scenario: shuffling
- **WHEN** 20 rounds are played **THEN** each round contains every item exactly once
- **WHEN** 1,000 items are played **THEN** no two neighbours are equal
- **WHEN** there is one item **THEN** it plays again each time
- *Verifies:* `everyItemPlaysOncePerRound`, `neverRepeatsTheSameItemBackToBack`,
  `singleItemJustRepeats`

### Requirement: Reminders fall on the milestones, the morning, and open doors only

Morning reminders SHALL be due on 25 November (one month left), 1 December (the advent
starts), 18 December (one week left) and 25 December (Christmas Day), and not on other
days. The afternoon reminder (a door waiting, at 14:00) SHALL be due from 2 December to 24 December
only while the day's door has not been opened, and not on 1 December, on 25 December or
before the season. The next slot SHALL walk the season: from October to 25 November's
morning, from 25 November to 1 December's morning, from 1 December to 2 December's
afternoon, and so on, wrapping to next year after Christmas.

#### Scenario: when reminders fire
- **WHEN** the morning of 25 Nov, 1 Dec, 18 Dec and 25 Dec is asked **THEN** the milestone, advent start, one week and Christmas Day reminders are due, and 10 December's morning has none
- **WHEN** the afternoon of 2 or 24 December is asked with the door closed **THEN** the door reminder is due; with it open, or on 1 Dec, 25 Dec or 30 Nov, none
- **WHEN** the next slot is asked from 18 Oct, 25 Nov 10:00, 30 Nov 23:00, 1 Dec 10:00, 17 Dec 14:00, 18 Dec 10:00, 24 Dec 14:00 and 25 Dec 10:00 **THEN** the answers are 25 Nov morning, 1 Dec morning, 1 Dec morning, 2 Dec afternoon, 18 Dec morning, 18 Dec afternoon, 25 Dec morning and 25 Nov 2027 morning
- *Verifies:* `milestonesAndBigDaysInTheMorning`, `doorReminderOnlyWhenItIsStillClosed`,
  `nextSlotWalksTheSeasonAndWrapsToNextYear`

### Requirement: A reminder fires with the app closed

The app's start SHALL keep the season's job when it is due or already planned
(`ReminderScheduler.ensureNext`), and the job SHALL plan the next slot when it runs
(`ReminderScheduler.scheduleNext`), so a reminder fires whether or not the app's process is
alive at its time.

#### Scenario: the process is started for the due job
- **WHEN** 25 November's 10:00 job is due and the app starts at 10:01 **THEN** that job is kept as the only one
- **WHEN** the job plans the next one at 10:01 **THEN** it replaces itself with 1 December at 10:00
- **WHEN** the job planned at start runs through WorkManager **THEN** one new job is planned after it
- *Verifies:* `ReminderSchedulerTest.theAppsStartKeepsTheReminderThatIsDue`, `ReminderSchedulerTest.theJobItselfMovesTheChainOn`,
  `ReminderChainTest.theJobPlannedAtStartRunsAndPlansTheNextOne`

### Requirement: The job shows a reminder only on its day and while it applies

A job that runs on another day than the one it was planned for (the phone was off) SHALL show
nothing. The door reminder SHALL show while that day's door is closed and not once it is
opened. A tap on an advent reminder SHALL open the app on the advent tab.

A reminder about yesterday, or about a door already opened, is noise.

#### Scenario: the job runs
- **WHEN** yesterday's afternoon job runs today **THEN** no notification shows
- **WHEN** today's afternoon job runs with the door closed **THEN** the door reminder shows and its tap carries the advent flag
- **WHEN** it runs again once the door is opened **THEN** nothing shows
- **WHEN** the app is opened with the advent flag **THEN** the advent calendar shows
- *Verifies:* `ReminderWorkerTest.aLateJobShowsNothingAndTheDoorReminderOnlyWhileTheDoorIsClosed`,
  `AdventFromNotificationTest.anAdventReminderOpensTheAdventTab`

### Requirement: Reminders are asked for once

On Android 13 and later, with no notification permission yet, the countdown SHALL show a card
asking whether to remind. Its answer (or a denial of the permission) SHALL be stored, and the card
SHALL not show again.

Asking in context, once, is what makes people say yes; asking again after a no is nagging.

#### Scenario: the reminder card
- **WHEN** the app starts with no permission and no answer **THEN** the card shows; after "No" the answer is stored and the card goes
- *Verifies:* `modesAdventAboutAndCarols`

### Requirement: Reminders can be turned on or tuned from About

About SHALL say whether reminders are on. A tap SHALL ask for the permission when that is what is missing, and
open the app's notification settings when they are on, when they are off in those settings, or when Android no
longer shows its question. A question swiped away without an answer SHALL open nothing: it can be asked again.

"No, thanks" on the card was final: nothing in the app led back.

#### Scenario: the row
- **WHEN** reminders are on and the row is tapped **THEN** the app's notification settings open; **WHEN** the permission is missing **THEN** Android asks for it
- **WHEN** the question is swiped away, or answered **THEN** the settings do not open; **WHEN** the "no" comes with no question on screen (in under 0.4 s, or twice in a row) **THEN** they do
- *Verifies:* `aQuestionSwipedAwayIsNotARefusal`, `aQuestionAndroidNoLongerShowsLeadsToTheSettings`,
  `onASlowPhoneTheSecondSilenceLeadsToTheSettings`, `anAnswerIsNeverASilence`, `withRemindersOnTheRowOpensTheirSettings`, `withoutThePermissionTheRowAsksForIt`,
  `aboutWithReminders`, `aboutWithRemindersLandscape`
