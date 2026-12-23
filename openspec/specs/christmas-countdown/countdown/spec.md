# Capability: countdown

A live countdown to the next Christmas with real time left.

- **Source:** `apps/christmas-countdown/domain/` (the countdown rules),
  `apps/christmas-countdown/app/` (modes, share text, widget, snow)
- **Verified by:** `apps/christmas-countdown/domain/src/test/` (`ChristmasCountdownTest`),
  `apps/christmas-countdown/app/src/test/` (`CountdownFlowTest`, `ShareAndWidgetTextTest`,
  `SnowfallTest`, `CountdownTextsTest`, `ChristmasAppScreenshotTest`)

---

### Requirement: The countdown is real time to the next Christmas

The countdown SHALL target 25 December and report days, hours, minutes and seconds left
and the nights ("sleeps") left. Christmas Day SHALL be its own state for the whole day,
and after it the target SHALL roll over to the next year. The hour gained or lost at a
daylight-saving change between now and Christmas SHALL be part of the time left.

A countdown that ignored the clock change would be an hour off for the children counting.

#### Scenario: edges of the year
- **WHEN** it is 2 October 2026 at 12:00 **THEN** 83 days and 12 hours are left, 84 sleeps, with 25 December 2026 as target
- **WHEN** it is 24 December at 23:59:59 **THEN** one second and one sleep are left
- **WHEN** it is 25 December at 00:00 or at 23:59:59 **THEN** the state is Christmas Day
- **WHEN** it is 26 December 2026 **THEN** 364 days and 364 sleeps are left, with 25 December 2027 as target
- **WHEN** it is 2 October 2026 at 18:00 in Madrid **THEN** 83 days and 7 hours are left, with the clock-change hour counted
- *Verifies:* `countsDownWithinTheSameYear`, `lastSecondBeforeChristmas`,
  `christmasDayLastsAllDay`, `rollsOverToNextYearAfterChristmas`,
  `includesTheDaylightSavingHour`

### Requirement: The last days read well, aloud too

The word under the number SHALL be singular with one whole day left. The row of moons in sleeps
mode SHALL be silent to a screen reader: the number already says how many.

#### Scenario: the last days
- **WHEN** it is 23 December at 10:00 in time mode **THEN** the screen says "Day" ("Día" in Spanish), not "Days"
- **WHEN** 14 sleeps are left in sleeps mode **THEN** the number is read and no moon is
- *Verifies:* `theLastWholeDayIsOneDay`, `theLastWholeDayIsOneDayInSpanish`, `theMoonsAreNotReadOneByOne`

### Requirement: Sideways, the whole countdown is on screen

On a short screen the tabs, the carols, sharing and About SHALL sit in a rail at the side, with no title
bar nor bottom bar, so the number, the clock, the date and the mode fit without scrolling. Turning the phone SHALL
keep the tab and an open door. With the largest text on a small phone the hours, minutes and seconds SHALL
shrink rather than break their labels.

The two bars took half of a phone's height, and the hours, minutes and seconds were cut off.

#### Scenario: a landscape phone
- **WHEN** the app is shown on a landscape phone, with the reminder card **THEN** the seconds and About are on screen
- **WHEN** a door is open and the phone is turned sideways and back **THEN** it is still open
- *Verifies:* `anOpenDoorIsStillOpenOnceThePhoneIsTurned`, `appLandscapeLight`, `appLandscape`, `appLandscapeLargestFont`, `appSmallLandscapeLargestFont`,
  `appSmallLandscapeLargestFontSpanish`

### Requirement: The app offers its modes

The user SHALL be able to switch between the sleeps mode and the time mode (stored),
open the advent calendar and its about screen and come back, and turn the music on and
off (stored).

#### Scenario: the modes
- **WHEN** the user taps the sleeps mode, then the time mode **THEN** the sleeps setting is stored on, then off
- **WHEN** the user opens the advent tab, then the about screen, and goes back to the countdown **THEN** the advent calendar's title, the about screen's title and the countdown's modes are shown in turn
- **WHEN** the music is switched on and off **THEN** the music setting is stored on, then off
- *Verifies:* `modesAdventAboutAndCarols`

### Requirement: The shared text and the widget say the time left in the mode on screen

The shared message SHALL follow the mode: in time mode the days and hours ("Christmas in 81
days and 15 hours!"), the days or the hours alone when the other is zero, and "less than an
hour" in the last hour; in sleeps mode the sleeps; on Christmas Day a greeting. The home-screen
widget SHALL show the days left in time mode and the sleeps in sleeps mode; on Christmas Eve in
time mode, when no whole day is left, it SHALL show the hours left rounded up, never 0 days;
on Christmas Day a tree and a greeting. Switching the mode in the app SHALL reach the widget at
once, also within the 45 seconds in which Glance keeps an earlier update's session open.

Christmas Eve is the day the widget is looked at most; "0 days to go" all that day says nothing.

#### Scenario: share text and widget
- **WHEN** the countdown is shared on 4 October at 10:00, on 23 December at 00:00, and on Christmas Eve at 22:30 and 23:30 **THEN** the text says 81 days and 15 hours, 2 days, 1 hour, and less than an hour
- **WHEN** it is shared in sleeps mode on Christmas Eve, or on Christmas Day **THEN** it says 1 sleep, or Merry Christmas
- **WHEN** the widget is drawn on 6 December at 10:00 **THEN** it shows 18 days to go, or 19 sleeps left in sleeps mode
- **WHEN** the widget is drawn on Christmas Eve at 10:30 and 23:30 in time mode **THEN** it shows 14 hours and 1 hour to go; in sleeps mode, 1 sleep left
- **WHEN** the widget is drawn on Christmas Day **THEN** it shows the tree and Merry Christmas
- *Verifies:* `theSharedMessageFollowsTheModeAndTheTimeLeft`, `theWidgetShowsDaysOrSleepsAndTheHoursOnChristmasEve`

> **GAP — unverified.** That a mode switched within an open Glance session reaches the widget has no
> test here: it needs a launcher with the widget placed.

### Requirement: The countdown is shared as a picture

Share SHALL send a square picture with the tree, the number on screen (days or sleeps by the mode; the hours,
rounded up, once no whole day is left) and the app's name, with the shared message as its text. On Christmas
Day it SHALL say Merry Christmas instead of a number.

Pictures are what people post in their chats and statuses.

#### Scenario: the picture
- **WHEN** Share is tapped on 1 December **THEN** a PNG of 1080 by 1080 goes out with "Christmas in 23 days and 14 hours! 🎄" and the store link
- **WHEN** the picture is made on 6, 23, 24 (in both modes) and 25 December **THEN** it says 18 days, 1 day, 14 hours or 1 sleep, and Merry Christmas
- *Verifies:* `shareSendsThePictureWithTheMessage`, `thePictureSaysTheNumberOnScreen`, `shareCard`,
  `shareCardChristmasDay`, `shareCardSleepsInSpanish`

### Requirement: The widget says today's door waits

From 1 to 24 December, while today's door is closed, the widget SHALL say "🎁 Door N" over the count, and a
tap SHALL open the advent tab. Once it is opened the widget SHALL go back to the tree and the countdown.

#### Scenario: the door that waits
- **WHEN** it is 22 December and doors 1 to 21 are opened **THEN** door 22 waits; opened, none does, nor on 30 November or 25 December
- **WHEN** a door is opened in the app **THEN** the widget is updated
- *Verifies:* `theWidgetSaysWhichDoorWaits`, `AdventViewModelTest.opensOnlyUnlockedDoorsKeepsThemForTheYearAndFollowsTheDay`

> **GAP — unverified.** How the widget looks and what its tap opens have no test here: they need a launcher.

### Requirement: The snow honours "Remove animations"

The falling snow behind every screen SHALL stay still when the phone's "Remove animations"
is on, and fall otherwise.

People who turn motion off for comfort must not get a screen that never stops moving.

#### Scenario: snow and the animator scale
- **WHEN** two seconds pass with animations on **THEN** the snow has moved
- **WHEN** two seconds pass with "Remove animations" on **THEN** the snow is drawn exactly the same
- *Verifies:* `snowFalls`, `snowStaysStillWithRemoveAnimationsOn`
