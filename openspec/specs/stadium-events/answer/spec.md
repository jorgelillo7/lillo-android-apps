# Capability: answer

"¿Hay jaleo?": one answer, in big letters, to whether tomorrow is busy around the
Metropolitano stadium (and today, on an event day), and what the next busy days are.

- **Source:** `apps/stadium-events/domain/` (`Jaleo`, `Feed`),
  `apps/stadium-events/app/` (`JaleoViewModel`, the texts, `widget/JaleoWidget`)
- **Verified by:** `apps/stadium-events/domain/src/test/` (`JaleoTest`),
  `apps/stadium-events/app/src/test/` (`JaleoTextsTest`, `JaleoViewModelTest`,
  `JaleoFlowTest`, `JaleoThemeTest`, `JaleoScreenshotTest`, `JaleoScreenTest`, `JaleoWidgetTest`)

---

### Requirement: Tomorrow is busy, calm or maybe

An event dated tomorrow SHALL make it a busy day with that event, a day with no event SHALL
be calm (carrying its date), and an event whose day is not fixed (`either`) SHALL make a busy
day marked `maybe`. A fixed event SHALL beat a maybe, and among events the biggest SHALL
win: a concert beats a match and a maybe. Every night of a tour SHALL be busy. The busy
period SHALL start two hours before the event's start time (21:00 → 19:00, 18:30 → 16:30),
and have no start when the time is missing or is "por confirmar".

An elderly neighbour deciding whether to drive needs a definite answer, with the doubt
stated rather than hidden.

#### Scenario: the answer
- **WHEN** a Viking FK match is on 25 November and it is the 24th **THEN** the answer is busy with that event, dated the 25th and not a maybe
- **WHEN** the date is the 25th and nothing is on the 26th **THEN** the answer is calm, dated the 26th
- **WHEN** only an unfixed Betis match is on 4 or 5 December and it is 4 December **THEN** the answer is busy and a maybe
- **WHEN** a maybe, a match and a concert fall on the same day **THEN** the concert is the busy event
- **WHEN** only a maybe and a match fall on the same day, in either order **THEN** the match is the busy event and the answer is not a maybe
- **WHEN** it is the day before the second night of a tour **THEN** the answer is busy
- **WHEN** the start is "21:00", "18:30", null or "por confirmar" **THEN** busy-from is "19:00", "16:30", none and none
- *Verifies:* `aMatchTomorrowIsABusyDay`, `nothingTomorrowIsACalmDay`,
  `anUnfixedDayIsAMaybe`, `aFixedEventBeatsAMaybeAndTheBiggestWins`, `aFixedMatchBeatsAMaybeOnItsOwn`,
  `everyNightOfATourIsBusy`, `busyFromIsTwoHoursBeforeTheStart`

### Requirement: Today is answered too

On a busy day, the screen SHALL show today's answer ("Hoy, domingo 15") above tomorrow's and
ask "¿Hay jaleo?" instead of "¿Hay jaleo mañana?", and the widget SHALL show today's answer
("Hoy") instead of tomorrow's. On a calm day only tomorrow is answered. Today and tomorrow
SHALL be answered by the same rule (`Jaleo.on`). On the widget, today's event SHALL give way
three hours after its start (`OVER_HOURS_AFTER_START`), counted on the date and time so a late
start stays until the hours are past; an event with no usable start time SHALL stay all day, and
an event that is over SHALL not hide a later one the same day.

Tapping the morning's "Hoy hay jaleo" reminder used to land on tomorrow's answer. A widget that
still says "Hoy · Partido · 14:00" at 20:00, when the evening's reminder has just announced
tomorrow's concert, contradicts it.

#### Scenario: the event day
- **WHEN** the date is an event day **THEN** today's answer is that event, the widget answers today, and tomorrow is answered as usual; **WHEN** today is calm **THEN** only tomorrow is answered and the widget answers tomorrow
- *Verifies:* `JaleoTest.todayAndTomorrowAreAnsweredByTheSameRule`, `JaleoTest.theWidgetAnswersTodayWhileTodayIsBusyElseTomorrow`, `JaleoViewModelTest.theEventDayAnswersTodayToo`, `JaleoViewModelTest.aCalmTodayIsNotAnswered`,
  `JaleoScreenshotTest.busyToday`, `JaleoScreenshotTest.busyTodayLandscape`

#### Scenario: the widget moves on after today's event
- **WHEN** a 14:00 match is today and a concert tomorrow **THEN** the widget answers the match until 16:59 and the concert from 17:00; **WHEN** a 21:00 match is today **THEN** it is still today's at 23:59; **WHEN** the start is 22:00 **THEN** it stays until midnight; **WHEN** the start is missing or unreadable **THEN** it stays all day; **WHEN** a 12:00 and a 20:00 event are today **THEN** at 16:00 the 20:00 one is the answer
- *Verifies:* `JaleoTest.theWidgetMovesOnAboutThreeHoursAfterTodaysStart`, `JaleoTest.aLateStartStaysTodaysAnswerUntilMidnight`,
  `JaleoTest.anEventWithNoUsableStartTimeStaysTodaysAnswerAllDay`, `JaleoTest.anOverEventDoesNotHideALaterOneTheSameDay`,
  `JaleoWidgetTest.aBusyTomorrowAndThenTodayUntilAboutThreeHoursAfterTheStart`

### Requirement: The widget says the answer in a few words

Before the first download the widget SHALL say "Abre la app"; after it, "Mañana" or "Hoy" with
"Día tranquilo", the kind and time ("Partido · 21:00") and the short title, or "Puede haber
partido" for an unfixed day, on the answer's colour (green, amber or coral).

#### Scenario: the widget's states
- **WHEN** nothing was downloaded yet, tomorrow is calm, tomorrow is the Viking match, or tomorrow is the unfixed Betis match **THEN** the widget reads "Open the app", "Tomorrow · Quiet day", "Tomorrow · Match · 21:00 · Atlético – Viking FK (Champions)" on coral, and "Tomorrow · Maybe a match" on amber
- *Verifies:* `JaleoWidgetTest.beforeTheFirstDownloadItAsksToOpenTheApp`, `JaleoWidgetTest.aQuietTomorrowIsCalm`,
  `JaleoWidgetTest.aBusyTomorrowAndThenTodayUntilAboutThreeHoursAfterTheStart`, `JaleoWidgetTest.anUnfixedMatchIsAMaybe`

#### Scenario: words for every event
- **WHEN** an unfixed event is a match, a final, a concert or anything else **THEN** the widget says "Maybe a match", "a final", "a concert" or "an event"
- **WHEN** the feed's time is no time of day ("por confirmar") **THEN** only the kind shows; "21:00" shows as it is
- *Verifies:* `JaleoTextsTest.aMaybeReadsRightForEveryKindOfEvent`, `JaleoTextsTest.aTimeThatIsNoTimeOfDayIsNotShown`,
  `JaleoTest.onlyATimeOfDayIsShownAsOne`

#### Scenario: the largest font
- **WHEN** the phone's font is at 200 % **THEN** the widget's text grows 1.2 times at most, so the day, the answer ("Maybe a match" too) and the event all fit, and the screen's answer, today and reminders-off cards cut nothing off
- *Verifies:* `JaleoWidgetTest.busyLargeFont`, `JaleoWidgetTest.maybeLargeFont`, `JaleoWidgetTest.calmLargeFont`, `JaleoScreenshotTest.busyLargeFont`,
  `JaleoScreenshotTest.busyLargeFontLandscape`, `JaleoScreenshotTest.todayLargeFont`, `JaleoScreenshotTest.todayLargeFontLandscape`,
  `JaleoScreenshotTest.remindersOffLargeFont`, `JaleoScreenshotTest.remindersOffLargeFontLandscape`

### Requirement: The next busy days are few and skip tomorrow and the past

The list of upcoming days SHALL leave out tomorrow's date and past events, be ordered by
date, carry the maybe flag, and hold at most three entries by default. A tour with a night
tomorrow SHALL stay listed from its next night; tomorrow's unfixed match SHALL be left out
whole, as the answer card already names both days. Titles SHALL be
shortened: "A vs B" becomes "A – B" with "Atlético de Madrid" as "Atlético", and a leading year is dropped.

#### Scenario: the list
- **WHEN** a concert, a past event, the Betis match and tomorrow's Viking match are listed **THEN** the upcoming are the Betis match (5 December, maybe) and the concert, in that order
- **WHEN** nine events are listed **THEN** three are returned
- **WHEN** titles are shortened **THEN** "Atlético de Madrid vs Viking FK" is "Atlético – Viking FK", "España vs Inglaterra" is "España – Inglaterra", "Harry Styles" is unchanged and "2027 UEFA Champions League Final" is "UEFA Champions League Final"
- **WHEN** a tour plays 30 and 31 July and 2 August **THEN** on 29 July the list shows 31 July and on 30 July it shows 2 August; **WHEN** tomorrow is an unfixed match **THEN** it is not listed
- *Verifies:* `upcomingSkipsTomorrowsEventAndThePast`, `upcomingIsShort`, `shortTitles`, `aToursLaterNightsStayListedWhenOneIsTomorrow`

### Requirement: The texts say what, when and from when

The reminder text SHALL give the kind, time, title, competition, and the time traffic
rises with the places affected; the evening reminder's title and the tomorrow and today labels
SHALL name the weekday and day. An unfixed match
SHALL read "El sábado 5 o domingo 6: el día aún no está confirmado" and its row "día por confirmar"
with both dates, a tour SHALL show its days count, and the last check SHALL read "hoy a las 8:05" the same day
and "el 24 nov a las 8:05" later.

#### Scenario: texts
- **WHEN** tomorrow's busy answer is the Viking match **THEN** the notification reads "Partido · 21:00 · Atlético – Viking FK (Champions). Más gente y tráfico desde las 19:00 aprox. por Canillejas, Las Rosas, Coslada y la M-40." and the label is "Mañana, miércoles 25"
- **WHEN** the match is unfixed **THEN** the hint, the row's date and its description read as above
- **WHEN** a four-day tour is listed **THEN** it reads "Concierto · Karol G · 4 días"
- **WHEN** the last check was at 08:05 on the 24th **THEN** it reads "Revisado hoy a las 8:05" that day and "Revisado el 24 nov a las 8:05" the next
- **WHEN** Spain play England on Sunday 15 at 20:45 **THEN** the evening's title is "Mañana, domingo 15, hay jaleo en el Metropolitano", the morning's "Hoy hay jaleo en el Metropolitano", the text "Partido · 20:45 · España – Inglaterra (Nations League). Más gente y tráfico desde las 18:45 aprox. por Canillejas, Las Rosas, Coslada y la M-40." and the label "Hoy, domingo 15"
- **WHEN** a match has no start time and no competition **THEN** it reads "Partido", the title alone, and the notification says "Más gente y tráfico de lo normal por la zona del estadio."
- *Verifies:* `theReminderSaysWhatWhenAndFromWhen`, `anUnfixedMatchShowsBothDays`,
  `aTourCountsItsNights`, `checkedTodayOrOnADay`, `theEveningTitleNamesTheDayAndTheMorningOneSaysToday`,
  `aMatchWithNoTimeAndNoCompetitionReadsCleanly`

### Requirement: The first open answers tomorrow

The first open SHALL download the events and show tomorrow's answer and the next busy days with
nothing to set up, and the About sheet SHALL open from the screen and close back to it.

#### Scenario: the first open
- **WHEN** the app is opened for the first time **THEN** it shows the busy answer, the Viking match, the Betis match and the Champions League final rows, stores the fetch time, and the about screen opens and closes back to the answer
- *Verifies:* `firstOpenAnswersTomorrowAndShowsWhatsNext`

### Requirement: The answers follow the date

Back in the app on a new day, today's and tomorrow's answers SHALL move on to the new date.


#### Scenario: a new day
- **WHEN** the app was left on the day before the match and the user comes back on the match day **THEN** today answers the match and tomorrow is calm
- *Verifies:* `JaleoViewModelTest.backInTheAppOnANewDayTheAnswersMoveOn`

### Requirement: The widget is offered until one is placed

While no widget of the app is on the home screen, the screen SHALL offer it: with a button when the
launcher accepts requests, always with the way to add it by hand. A request the launcher drops SHALL
keep the offer, and a widget added by hand SHALL be noticed at the next check, which runs on every return to the app.

#### Scenario: the widget offer
- **WHEN** the launcher refuses requests **THEN** no request is made and the way by hand stays; **WHEN** it accepts and places the widget **THEN** the offer goes; **WHEN** it drops the request **THEN** the offer stays; **WHEN** the widget is added by hand **THEN** the next check sees it
- *Verifies:* `JaleoViewModelTest.aLauncherThatRefusesRequestsStillGetsTheWidgetOfferedByHand`,
  `JaleoViewModelTest.aLauncherThatAcceptsIsAskedAndTheOfferGoesOnceTheWidgetIsPlaced`,
  `JaleoViewModelTest.aRequestTheLauncherDropsSilentlyKeepsTheOffer`,
  `JaleoViewModelTest.aWidgetAddedByHandIsNoticedOnReturningToTheApp`,
  `JaleoScreenshotTest.widgetOffered`, `JaleoScreenshotTest.widgetOfferedLandscape`,
  `JaleoScreenshotTest.widgetByHand`, `JaleoScreenshotTest.widgetByHandLandscape`

### Requirement: The look follows the phone unless the user picks one

The app SHALL show its light look on a phone in light mode and its dark look in dark mode, and
the look picked in About → Appearance SHALL win over the phone's mode, the answer and list
colours included. The home-screen widget SHALL follow the phone's mode: the answer colours
with dark text on a light phone, and deep tones of them with light text and an edge in the
answer colour on a dark one (a widget cannot read the in-app choice). On Android 11 and older, where the
widget's text colour is fixed when it is drawn, the background SHALL be fixed with it, so text and
background always match and the look follows the phone at the next update.

#### Scenario: the look
- **WHEN** the phone is light and nothing is picked **THEN** the light colours show
- **WHEN** the phone is light and "Dark" is picked **THEN** the dark colours show
- **WHEN** the widget is busy, on the biggest day or calm **THEN** it shows its light look on a light phone and its dark look on a dark phone
- **WHEN** the phone runs Android 11 or older **THEN** a dark phone gets the dark background picked in code and a light one the light background; **WHEN** it runs Android 12 or later **THEN** the background is left to the launcher
- *Verifies:* `aLightPhoneShowsTheLightLookByDefault`, `theChosenDarkLookWinsOverALightPhone`,
  `JaleoWidgetTest.busyLight`, `JaleoWidgetTest.busyDark`, `JaleoWidgetTest.biggestLight`, `JaleoWidgetTest.biggestDark`,
  `JaleoWidgetTest.calmLight`, `JaleoWidgetTest.calmDark`, `JaleoWidgetTest.anOldDarkPhoneGetsTheDarkBackgroundFixedWithTheText`,
  `JaleoWidgetTest.anOldLightPhoneGetsTheLightBackground`, `JaleoWidgetTest.aNewDarkPhoneLeavesTheBackgroundToTheLauncher`

### Requirement: An old copy does not promise a quiet day

A copy of the events over 48 hours old (`Jaleo.TRUSTED_MILLIS`) may lack what was announced since, and
a wrong "no" is this app's worst answer. On a quiet day from such a copy the answer itself SHALL
doubt ("Creemos que no", "Probably not"), and the card SHALL say when it was last checked and that
something may be new, with a button to try again. The widget SHALL doubt too ("¿Día tranquilo?") and
say since when it was not checked, and one row high it SHALL say "Sin revisar". The day of the check
SHALL carry its month once a week has passed. A copy dated over a day ahead (the clock was wrong
when it was downloaded) SHALL count as old, here and for downloading again. A busy day SHALL
read the same whatever the copy's age.

#### Scenario: a stale copy
- **WHEN** the copy is 48 hours old **THEN** a quiet day is flat; one hour later the widget says "Quiet day?", "Not checked since Tue 24" (one row high, "Not checked") and the card "PROBABLY not", "Last checked on Tue 24: something may have been announced since"; two weeks later the widget says "since 12 Nov"
- **WHEN** the copy is dated five days ahead **THEN** the app downloads again; up to a day ahead it is trusted
- **WHEN** "Try again" on the card is tapped **THEN** a download starts, and once it works the day is flat again
- **WHEN** the day is busy **THEN** neither the card nor the widget says anything of the copy's age
- *Verifies:* `aCopyIsTrustedForTwoDays`, `anOldCopyDoesNotPromiseAQuietDay`, `aCopyOverTwoDaysOldIsStaleUntilADownloadWorks`,
  `aCopyDatedDaysAheadIsDownloadedAgain`, `theLastCheckNamesItsMonthOnceAWeekHasPassed`, `staleSpanish`, `oneRowHighStale`,
  `aQuietDayFromAnOldCopySaysWhenItWasChecked`, `aBusyDayFromAnOldCopyIsStillBusy`, `staleCopy`, `staleCopyDark`,
  `staleCopyLandscape`, `staleCopyLargeFont`

### Requirement: An upcoming day can be told to someone

A tap on one of the next busy days SHALL open what is known of it, a button that sends it as a
message, and, when the feed has one, a button to its page on the stadium's or the club's site. The
address comes from a download: anything but https on those two sites SHALL offer no button.

#### Scenario: telling someone
- **WHEN** the Racing match is sent **THEN** the message reads "Sábado 9 de enero. Partido · 14:00 · Atlético – Racing (LaLiga). Más gente y tráfico desde las 12:00…"; an unfixed one reads "Sáb 5 o dom 6 dic. Partido · Atlético – Betis (LaLiga) · día por confirmar", and a tour "Jueves 24 de junio. Concierto · Karol G · 4 días. …"
- **WHEN** a day is tapped and then "Tell someone" **THEN** the sheet closes and the message goes to the share sheet
- **WHEN** the event has an official page **THEN** its button opens it; **WHEN** the address is http, another site, a look-alike or missing **THEN** there is no button
- *Verifies:* `theMessageToSendSaysTheDayAndTheRest`, `aTourToldToSomeoneKeepsItsDays`, `aTapOnAnUpcomingDayOffersToTellSomeone`,
  `anUpcomingDayWithAnOfficialPageOpensIt`, `onlyTheTwoOfficialSitesAreOpened`, `eventSheet`, `eventSheetDark`,
  `eventSheetLandscape`, `eventSheetLargeFont`

### Requirement: The widget fits one row and shows itself in the picker

One row high, the widget SHALL show the day and the answer, a line each and whole (the time beside the day, "Match?" for a
maybe), at one size whatever the phone's font; from two rows up, the event too. The launcher's widget
picker SHALL show the widget as it looks on a quiet day, in the phone's language, not the app's icon.

#### Scenario: one row, and the picker
- **WHEN** the widget is at its smallest, 110 × 60 dp **THEN** it reads "Tomorrow · 21:00" and "Match", "Mañana" and "¿Partido?", "Mañana" and "Día tranquilo", or "Mañana · 21:00" and "Partido" with the font at 200 %, with nothing cut
- **WHEN** the picker draws the preview **THEN** it looks like the widget on a quiet day, by day and by night
- *Verifies:* `oneRowHigh`, `oneRowHighLargeFont`, `oneRowHighCalm`, `oneRowHighMaybe`, `preview`, `previewDark`, `calmSpanish`
