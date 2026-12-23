# Capability: advent-calendar

Twenty-four doors, one unlocking each day of December, behind them a different activity
or song every year, in an order that is the same for everyone within a year.

- **Source:** `apps/christmas-countdown/domain/` (`AdventCalendar`, `AdventPlan`),
  `apps/christmas-countdown/app/` (`AdventViewModel`, `AdventScreen`, `SettingsRepository`)
- **Verified by:** `apps/christmas-countdown/domain/src/test/` (`AdventCalendarTest`,
  `AdventPlanTest`), `apps/christmas-countdown/app/src/test/` (`AdventDoorsTest`,
  `AdventViewModelTest`, `AdventAtMidnightTest`, `StoredStateTest`, `ChristmasScreensScreenshotTest`)

---

### Requirement: One door a day in December

No door SHALL be unlocked outside December, door N SHALL be openable on December N and
doors beyond today SHALL stay closed (door 0 is never a door), and all 24 SHALL be open from
Christmas Eve to the end of December.

#### Scenario: opening
- **WHEN** it is 30 November or 1 January **THEN** zero doors are unlocked, and 2 October is not in the advent season
- **WHEN** it is 5 December **THEN** 5 doors are unlocked; door 5 can be opened and door 6 and door 0 cannot
- **WHEN** it is 24 or 31 December **THEN** 24 doors are unlocked
- *Verifies:* `lockedOutsideDecember`, `oneDoorPerDayInDecember`,
  `allDoorsOpenFromChristmasEve`

### Requirement: Every door shows its day

Each door in the grid SHALL show its day number whatever its state, and SHALL show its state
apart from the number: a lock on a locked door, the berry colour on a door that can be opened
now, a gift on a door already opened, a star on one whose plan was done. Its spoken label SHALL name the day and the state.

In a shuffled grid, a door without its number cannot be found again.

#### Scenario: door states
- **WHEN** door 1 is opened, door 2 opened and its plan done, door 3 can be opened and door 4 is locked **THEN** each
  door shows its number and is labelled opened, done, ready or locked with that number
- **WHEN** the grid of 18 December is drawn with doors 1 to 14 opened **THEN** the opened
  doors carry the gift, doors 15 to 18 the berry colour and the rest the lock, in both looks
- *Verifies:* `everyDoorShowsItsDayNumberInEveryState`, `ChristmasScreensScreenshotTest.adventPortrait`,
  `ChristmasScreensScreenshotTest.adventPortraitLight`

### Requirement: An opened door stays open for the year, and the calendar follows the day

Only a door that can be opened today SHALL be stored as opened. Opened doors SHALL be kept
per year: they stay opened on the following days and a new year starts with every door
closed. When the app comes back on a new day, or is on screen at midnight, the calendar SHALL
move on to that day without a restart.

A door a child opened yesterday must still show as opened this morning.

#### Scenario: opening and coming back
- **WHEN** it is 5 December and doors 6 and 5 are opened **THEN** only door 5 is stored as opened
- **WHEN** the app comes back on 6 December **THEN** six doors are unlocked and door 5 is still opened
- **WHEN** the app comes back on 2 January **THEN** no door is unlocked and none is opened
- **WHEN** midnight comes with the advent tab on screen **THEN** the new day's door can be opened
- *Verifies:* `AdventViewModelTest.opensOnlyUnlockedDoorsKeepsThemForTheYearAndFollowsTheDay`,
  `AdventAtMidnightTest.theNewDoorOpensAtMidnightWithTheAppOnScreen`

### Requirement: A plan can be marked as done

An opened door SHALL offer "We did it", which marks its plan as done for that year and can be undone. The
grid SHALL show a star on it, and its header how many of the 24 are done once there is one. Marks SHALL be
stored apart from the opened doors, under `advent_done_<year>`, and a locked door SHALL take none.

A child opens every door; doing what it says is what the family remembers.

#### Scenario: doing the plans
- **WHEN** door 5's plan is marked, unmarked and marked again, and locked door 6's marked **THEN** only 5 is done; a new year starts with none
- **WHEN** one plan is done **THEN** the header reads "1 of 24 plans done ⭐"
- **WHEN** settings of a version without marks are read **THEN** none is done; the key of this version reads back and leaves the opened doors as they were
- *Verifies:* `AdventViewModelTest.opensOnlyUnlockedDoorsKeepsThemForTheYearAndFollowsTheDay`,
  `everyDoorShowsItsDayNumberInEveryState`, `ChristmasScreensScreenshotTest.adventWithPlansDone`,
  `ChristmasScreensScreenshotTest.doneDoorPortrait`,
  `StoredStateTest.settingsAndOpenedDoorsWrittenByReleasedVersionsStillRead`

### Requirement: An update keeps the settings and the opened doors

The settings SHALL stay in the DataStore file `settings`, under the keys released versions
wrote: `sleeps_mode`, `music_enabled` and `reminder_prompt_dismissed` (booleans) and
`advent_opened_<year>` and `advent_done_<year>` (sets of door numbers as text).

Renaming the file or a key in December would close every door a child had opened. A damaged file
SHALL be set aside whole beside it, and the app SHALL start with every door closed.

#### Scenario: the released format
- **WHEN** the raw keys of a released version are written to the `settings` file **THEN** the modes, the reminder answer and each year's opened doors read back, and a year with none reads empty
- **WHEN** the `settings` file is damaged **THEN** no door is opened, a door opened next is stored, and the damaged file is kept as `.unreadable.1`
- *Verifies:* `StoredStateTest.settingsAndOpenedDoorsWrittenByReleasedVersionsStillRead`,
  `StoredStateTest.aDamagedSettingsFileIsSetAsideAndTheAppStillStarts`

### Requirement: The layout shuffles each year and a published year never changes

The order of the doors SHALL be a permutation of 1 to 24 for each year, stable within a
year and different between years, and the order for 2026 SHALL be exactly the published
one (22, 19, 9, 16, …, 11), so what a child already opened stays where it was.

A reshuffle after release would put different things behind doors a family had already
opened.

#### Scenario: shuffle and stability
- **WHEN** the order is built for each year from 2026 to 2040 **THEN** sorted it is 1 to 24
- **WHEN** it is built twice for 2026 **THEN** it is equal, and 2027's differs
- **WHEN** 2026's order is built **THEN** it equals the published list
- *Verifies:* `doorOrderIsAShuffleOfAllDoors`,
  `doorOrderIsStableWithinAYearAndChangesBetweenYears`,
  `doorOrderForAPublishedYearNeverChanges`

### Requirement: What is behind the doors follows the plan

For each tested year every door 1 to 24 SHALL hold something and nothing SHALL repeat.
Door 24 SHALL always be the Christmas Eve activity. Each year SHALL have two or three songs,
all between the 8th and the 23rd, and each other activity SHALL sit in a day of its own
block. The plan SHALL differ between years, every activity SHALL come out within the first
three years, activities of one block SHALL be used within one of each other, and the plan for 2026 SHALL be exactly the published one. A year's plan
SHALL be stable, and a year before the first one SHALL get the first year's plan. Each activity and song
SHALL have the first year it can come out in (`since`), and one that joins later SHALL leave every calendar
before that year exactly as it was, then come out as often as the others.

#### Scenario: the plan
- **WHEN** each tested year's plan is built **THEN** it has doors 1 to 24, with no repeated content
- **WHEN** door 24 of each tested year is read **THEN** it is the Christmas Eve activity
- **WHEN** songs and activities are checked **THEN** each year has two or three songs, all on days 8 to 23, and every activity sits in its block's days
- **WHEN** 2026 and 2027 are compared **THEN** the plans differ, across 2026 to 2028 every activity appears, and over thirteen years the uses of the activities within a block differ by at most one
- **WHEN** 2026's plan is listed **THEN** it equals the published sequence
- **WHEN** the calendars of 2026 to 2040 are built **THEN** they are the ones phones computed before entries had a first year
- **WHEN** an activity and a song join in 2029 **THEN** 2026 to 2028 are the same as if they never did, and from 2029 the activity comes out as often as its block's others, give or take one
- **WHEN** a plan is built twice, and for 2020 **THEN** it is equal, and 2020 gets 2026's
- *Verifies:* `everyDoorHasSomethingAndNothingRepeatsInAYear`,
  `christmasEveIsAlwaysDoor24`,
  `activitiesStayInTheirBlockAndSongsBetweenThe8thAndThe23rd`,
  `theCalendarChangesEveryYearAndEverythingComesRound`, `the2026CalendarNeverChanges`,
  `thePoolOfTodayGivesTheSameCalendarsAsEver`, `aLaterEntryLeavesTheYearsBeforeItAlone`,
  `aYearsPlanIsStable`
