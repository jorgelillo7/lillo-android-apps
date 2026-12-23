package com.jorgelillo.stadiumevents.domain

import java.time.LocalDate
import java.time.LocalDateTime
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class JaleoTest {
    private val today = LocalDate.of(2026, 11, 24)

    private fun event(
        id: String,
        vararg days: String,
        either: Boolean = false,
        level: Level = Level.BUSY,
        time: String? = null
    ) = StadiumEvent(id, id, Kind.MATCH, level, days.toList(), either, time)

    private val viking = event("viking", "2026-11-25", time = "21:00")
    private val betis = event("betis", "2026-12-05", "2026-12-06", either = true)
    private val concert = event("karol-g", "2027-06-24", "2027-06-25", level = Level.MAX)

    @Test
    fun aMatchTomorrowIsABusyDay() {
        val answer = assertIs<Day.Busy>(Jaleo.tomorrow(listOf(viking, betis), today))
        assertEquals(viking, answer.event)
        assertEquals(LocalDate.of(2026, 11, 25), answer.date)
        assertEquals(false, answer.maybe)
    }

    @Test
    fun nothingTomorrowIsACalmDay() {
        assertEquals(Day.Calm(LocalDate.of(2026, 11, 26)), Jaleo.tomorrow(listOf(viking), today.plusDays(1)))
    }

    @Test
    fun anUnfixedDayIsAMaybe() {
        val answer = assertIs<Day.Busy>(Jaleo.tomorrow(listOf(betis), LocalDate.of(2026, 12, 4)))
        assertTrue(answer.maybe)
    }

    @Test
    fun aFixedEventBeatsAMaybeAndTheBiggestWins() {
        val maybe = event("maybe", "2027-06-24", "2027-06-25", either = true)
        val match = event("match", "2027-06-24")
        val answer = assertIs<Day.Busy>(Jaleo.tomorrow(listOf(maybe, match, concert), LocalDate.of(2027, 6, 23)))
        assertEquals(concert, answer.event)
    }

    /** With no concert that day, the fixed match still wins over the maybe, in either order. */
    @Test
    fun aFixedMatchBeatsAMaybeOnItsOwn() {
        val maybe = event("maybe", "2027-06-24", "2027-06-25", either = true)
        val match = event("match", "2027-06-24")
        val day = LocalDate.of(2027, 6, 23)
        listOf(listOf(maybe, match), listOf(match, maybe)).forEach { events ->
            val answer = assertIs<Day.Busy>(Jaleo.tomorrow(events, day))
            assertEquals(match, answer.event)
            assertFalse(answer.maybe)
        }
    }

    @Test
    fun everyNightOfATourIsBusy() {
        assertIs<Day.Busy>(Jaleo.tomorrow(listOf(concert), LocalDate.of(2027, 6, 24)))
    }

    @Test
    fun todayAndTomorrowAreAnsweredByTheSameRule() {
        val eventDay = LocalDate.of(2026, 11, 25)
        assertEquals(Jaleo.tomorrow(listOf(viking), today), Jaleo.on(listOf(viking), eventDay))
        assertEquals(Day.Calm(today), Jaleo.on(listOf(viking), today))
    }

    @Test
    fun theWidgetAnswersTodayWhileTodayIsBusyElseTomorrow() {
        val eventDay = LocalDate.of(2026, 11, 25)
        assertEquals(eventDay, Jaleo.headline(listOf(viking), eventDay.atTime(10, 0)).date)
        assertIs<Day.Busy>(Jaleo.headline(listOf(viking), eventDay.atTime(10, 0)))
        assertEquals(eventDay, Jaleo.headline(listOf(viking), today.atTime(10, 0)).date)
        assertEquals(Day.Calm(eventDay.plusDays(2)), Jaleo.headline(listOf(viking), eventDay.plusDays(1).atTime(10, 0)))
    }

    /** A 14:00 match on Saturday and a concert on Sunday: from 17:00 on Saturday the widget answers Sunday. */
    @Test
    fun theWidgetMovesOnAboutThreeHoursAfterTodaysStart() {
        val match = event("match", "2026-12-05", time = "14:00")
        val concert = event("concert", "2026-12-06", level = Level.MAX)
        val events = listOf(match, concert)
        assertEquals(match, assertIs<Day.Busy>(Jaleo.headline(events, at("2026-12-05", "16:59"))).event)
        assertEquals(concert, assertIs<Day.Busy>(Jaleo.headline(events, at("2026-12-05", "17:00"))).event)
        val evening = event("evening", "2026-11-25", time = "20:00")
        assertIs<Day.Busy>(Jaleo.headline(listOf(evening), at("2026-11-25", "22:59")))
        assertEquals(Day.Calm(LocalDate.of(2026, 11, 26)), Jaleo.headline(listOf(evening), at("2026-11-25", "23:00")))
    }

    @Test
    fun aLateStartStaysTodaysAnswerUntilMidnight() {
        val late = event("late", "2026-11-25", time = "22:00")
        assertEquals(late, assertIs<Day.Busy>(Jaleo.headline(listOf(late), at("2026-11-25", "23:59"))).event)
    }

    @Test
    fun anEventWithNoUsableStartTimeStaysTodaysAnswerAllDay() {
        listOf(null, "por c", "99:99").forEach { time ->
            val concert = event("concert", "2026-11-25", time = time)
            val answer = Jaleo.headline(listOf(concert), at("2026-11-25", "23:59"))
            assertEquals(concert, assertIs<Day.Busy>(answer).event, "time $time")
        }
    }

    @Test
    fun anOverEventDoesNotHideALaterOneTheSameDay() {
        val early = event("early", "2026-11-25", time = "12:00")
        val late = event("late", "2026-11-25", time = "20:00")
        assertEquals(late, assertIs<Day.Busy>(Jaleo.headline(listOf(early, late), at("2026-11-25", "16:00"))).event)
    }

    @Test
    fun theJobRunsAtNineAndAtSeven() {
        val day = today.atStartOfDay()
        assertEquals(day.withHour(9), Jaleo.nextSlot(day))
        assertEquals(day.withHour(9), Jaleo.nextSlot(day.withHour(8).withMinute(59)))
        assertEquals(day.withHour(19), Jaleo.nextSlot(day.withHour(9)))
        assertEquals(day.withHour(19), Jaleo.nextSlot(day.withHour(18).withMinute(59)))
        assertEquals(day.plusDays(1).withHour(9), Jaleo.nextSlot(day.withHour(19)))
        assertEquals(day.plusDays(1).withHour(9), Jaleo.nextSlot(day.withHour(23).withMinute(30)))
    }

    private fun at(date: String, time: String) = LocalDateTime.parse("${date}T$time")

    @Test
    fun theEveningBeforeABusyDayRemindsTomorrowOnce() {
        val reminder = assertNotNull(Jaleo.reminder(listOf(viking), at("2026-11-24", "19:00"), remindedFor = null))
        assertFalse(reminder.today)
        assertEquals(LocalDate.of(2026, 11, 25), reminder.day.date)
        assertNotNull(
            Jaleo.reminder(listOf(viking), at("2026-11-24", "23:50"), remindedFor = null),
            "a late evening run"
        )
        assertNull(Jaleo.reminder(listOf(viking), at("2026-11-24", "19:05"), remindedFor = LocalDate.of(2026, 11, 25)))
        assertNull(
            Jaleo.reminder(listOf(viking), at("2026-11-23", "19:00"), remindedFor = null),
            "the day after is calm"
        )
    }

    @Test
    fun theMorningOfABusyDayCatchesUpOnlyWhenTheEveningSaidNothing() {
        val reminder = assertNotNull(Jaleo.reminder(listOf(viking), at("2026-11-25", "09:00"), remindedFor = null))
        assertTrue(reminder.today)
        assertEquals(viking, reminder.day.event)
        assertNotNull(Jaleo.reminder(listOf(viking), at("2026-11-25", "09:00"), remindedFor = today), "an older day")
        assertNull(Jaleo.reminder(listOf(viking), at("2026-11-25", "09:00"), remindedFor = LocalDate.of(2026, 11, 25)))
        assertNull(Jaleo.reminder(listOf(viking), at("2026-11-24", "09:00"), remindedFor = null), "a calm day")
    }

    @Test
    fun nothingSoundsAtNightOrAfterTheStart() {
        listOf("00:00", "03:00", "08:59").forEach {
            assertNull(Jaleo.reminder(listOf(viking), at("2026-11-25", it), remindedFor = null), "at $it")
        }
        val lunch = event("lunch", "2026-11-25", time = "13:00")
        assertNotNull(Jaleo.reminder(listOf(lunch), at("2026-11-25", "12:59"), remindedFor = null))
        assertNull(Jaleo.reminder(listOf(lunch), at("2026-11-25", "13:00"), remindedFor = null))
        val noTime = event("concert", "2026-11-25")
        assertNotNull(Jaleo.reminder(listOf(noTime), at("2026-11-25", "18:30"), remindedFor = null))
    }

    @Test
    fun anUnfixedDayRemindsAsAMaybeInTheMorningToo() {
        val reminder = assertNotNull(Jaleo.reminder(listOf(betis), at("2026-12-05", "09:00"), remindedFor = null))
        assertTrue(reminder.today)
        assertTrue(reminder.day.maybe)
        assertTrue(assertNotNull(Jaleo.reminder(listOf(betis), at("2026-12-04", "19:00"), null)).day.maybe)
    }

    @Test
    fun upcomingSkipsTomorrowsEventAndThePast() {
        val past = event("past", "2026-11-01")
        val upcoming = Jaleo.upcoming(listOf(concert, past, betis, viking), today)
        assertEquals(listOf("betis", "karol-g"), upcoming.map { it.event.id })
        assertEquals(LocalDate.of(2026, 12, 5), upcoming.first().date)
        assertTrue(upcoming.first().maybe)
    }

    /** Harry Styles on 30 and 31 July and 2 August: with one night tomorrow, the later ones stay listed. */
    @Test
    fun aToursLaterNightsStayListedWhenOneIsTomorrow() {
        val tour = event("harry-styles", "2027-07-30", "2027-07-31", "2027-08-02", level = Level.MAX)
        assertEquals(
            listOf(LocalDate.of(2027, 7, 31)),
            Jaleo.upcoming(listOf(tour), LocalDate.of(2027, 7, 29)).map { it.date }
        )
        assertEquals(
            listOf(LocalDate.of(2027, 8, 2)),
            Jaleo.upcoming(listOf(tour), LocalDate.of(2027, 7, 30)).map { it.date }
        )
        assertEquals(
            emptyList(),
            Jaleo.upcoming(listOf(betis), LocalDate.of(2026, 12, 4)),
            "tomorrow's maybe stays out"
        )
    }

    @Test
    fun upcomingIsShort() {
        val many = (1..9).map { event("e$it", "2026-12-%02d".format(it)) }
        assertEquals(3, Jaleo.upcoming(many, today).size)
    }

    @Test
    fun busyFromIsTwoHoursBeforeTheStart() {
        assertEquals("19:00", Jaleo.busyFrom("21:00"))
        assertEquals("16:30", Jaleo.busyFrom("18:30"))
        assertNull(Jaleo.busyFrom(null))
        assertNull(Jaleo.busyFrom("por confirmar"))
    }

    @Test
    fun shortTitles() {
        assertEquals("Atlético – Viking FK", Jaleo.shortTitle("Atlético de Madrid vs Viking FK"))
        assertEquals("España – Inglaterra", Jaleo.shortTitle("España vs Inglaterra"))
        assertEquals("Harry Styles", Jaleo.shortTitle("Harry Styles"))
        assertEquals("UEFA Champions League Final", Jaleo.shortTitle("2027 UEFA Champions League Final"))
    }

    @Test
    fun theFeedIgnoresUnknownFieldsAndValues() {
        val feed = EventFeed.parse(
            """{"version": 1, "sources": [], "future": true, "events": [
              {"id": "a", "title": "A", "kind": "festival", "level": "huge", "days": ["2026-11-25"],
               "either": false, "time": null, "competition": null, "url": "u", "extra": 1}]}"""
        )
        val only = feed.events.single()
        assertEquals(Kind.OTHER, only.kind)
        assertEquals(Level.BUSY, only.level)
        assertEquals(listOf(LocalDate.of(2026, 11, 25)), only.dates)
    }

    /** An excerpt of stadium/events.json as jorgelillo7.github.io's scripts/stadium_events.py writes it. */
    @Test
    fun theFeedTheSitePublishesReadsAsItIs() {
        val feed = EventFeed.parse(
            """
            {
             "version": 1,
             "sources": [
              "https://www.riyadhairmetropolitano.com/",
              "https://www.atleticodemadrid.com/calendario-completo-primer-equipo/"
             ],
             "events": [
              {
               "id": "atletico-vs-betis",
               "title": "Atlético de Madrid vs Betis",
               "kind": "match",
               "level": "busy",
               "days": ["2026-12-06"],
               "either": false,
               "time": "21:00",
               "competition": "LaLiga",
               "url": "https://www.riyadhairmetropolitano.com/eventos/atletico-vs-betis"
              },
              {
               "id": "atletico-vs-racing",
               "title": "Atlético de Madrid vs Racing",
               "kind": "match",
               "level": "busy",
               "days": ["2027-01-09", "2027-01-10"],
               "either": true,
               "time": null,
               "competition": "LaLiga",
               "url": "https://www.riyadhairmetropolitano.com/eventos/atletico-vs-racing"
              },
              {
               "id": "2027-uefa-champions-league-final",
               "title": "2027 UEFA Champions League Final",
               "kind": "final",
               "level": "max",
               "days": ["2027-06-05"],
               "either": false,
               "time": null,
               "competition": null,
               "url": "https://www.riyadhairmetropolitano.com/eventos/2027-uefa-champions-league-final"
              },
              {
               "id": "harry-styles",
               "title": "Harry Styles",
               "kind": "concert",
               "level": "max",
               "days": ["2027-07-30", "2027-07-31", "2027-08-02"],
               "either": false,
               "time": null,
               "competition": null,
               "url": "https://www.riyadhairmetropolitano.com/eventos/harry-styles"
              }
             ]
            }
            """.trimIndent()
        )
        assertEquals(
            listOf(Kind.MATCH, Kind.MATCH, Kind.FINAL, Kind.CONCERT),
            feed.events.map { it.kind }
        )
        assertEquals(listOf(Level.BUSY, Level.BUSY, Level.MAX, Level.MAX), feed.events.map { it.level })

        val betis = assertIs<Day.Busy>(Jaleo.tomorrow(feed.events, LocalDate.of(2026, 12, 5)))
        assertEquals("atletico-vs-betis", betis.event.id)
        assertFalse(betis.maybe)
        assertEquals("19:00", Jaleo.busyFrom(betis.event.time))
        assertEquals("Atlético – Betis", Jaleo.shortTitle(betis.event.title))

        val racing = assertIs<Day.Busy>(Jaleo.tomorrow(feed.events, LocalDate.of(2027, 1, 8)))
        assertTrue(racing.maybe)
        assertNull(Jaleo.busyFrom(racing.event.time))

        val tour = feed.events.last()
        assertEquals(3, tour.dates.size)
        assertIs<Day.Calm>(Jaleo.on(feed.events, LocalDate.of(2027, 8, 1)), "the night off between two concerts")
        assertIs<Day.Busy>(Jaleo.on(feed.events, LocalDate.of(2027, 8, 2)))
    }

    /**
     * A feed written for a newer app may have renamed what this one reads (days, either): reading it
     * as it is would show wrong days, so it is refused and the last good copy stays.
     */
    @Test
    fun aFeedFromANewerVersionIsRefused() {
        assertFailsWith<IllegalArgumentException> { EventFeed.parse("""{"version": 2, "events": []}""") }
    }

    @Test
    fun aFeedAtTheVersionTheAppReadsOrWithNoneIsRead() {
        assertEquals(1, EventFeed.parse("""{"version": 1, "events": []}""").version)
        assertEquals(1, EventFeed.parse("""{"events": []}""").version)
    }

    @Test
    fun anEventThatDoesNotReadIsLeftOutAndTheRestStay() {
        val feed = EventFeed.parse(
            """{"events": [{"id": "a", "title": "A", "days": ["2026-11-25"]}, {"id": "b", "title": "B"}, "c",
              {"id": "d", "title": "D", "days": ["2026-11-27"]}]}"""
        )
        assertEquals(listOf("a", "d"), feed.events.map { it.id })
    }

    /** An empty calendar would answer "quiet" every day: a file with nothing readable is refused instead. */
    @Test
    fun aFeedWithNoReadableEventIsRefused() {
        assertFailsWith<IllegalArgumentException> { EventFeed.parse("""{"events": [{"id": "b", "title": "B"}]}""") }
    }

    @Test
    fun aCopyIsTrustedForTwoDays() {
        val fetched = 1_800_000_000_000L
        assertEquals(false, Jaleo.stale(fetched, fetched + Jaleo.TRUSTED_MILLIS))
        assertEquals(true, Jaleo.stale(fetched, fetched + Jaleo.TRUSTED_MILLIS + 1))
        val day = 24 * 60 * 60 * 1000L
        assertEquals(false, Jaleo.stale(fetched, fetched - day), "a clock set back a little is no old copy")
        assertEquals(true, Jaleo.stale(fetched, fetched - day - 1), "a copy from days ahead says nothing of its age")
        assertEquals(false, Jaleo.stale(null, fetched), "nothing downloaded yet is another matter")
    }

    /** The address comes from a download: a tap opens the stadium's or the club's site and nothing else. */
    @Test
    fun onlyTheTwoOfficialSitesAreOpened() {
        fun page(url: String?) = StadiumEvent("e", "E", days = emptyList(), url = url).officialPage
        for (ok in listOf(
            "https://www.riyadhairmetropolitano.com/eventos/atletico-vs-racing",
            "https://www.atleticodemadrid.com/calendario",
            "https://riyadhairmetropolitano.com/"
        )) {
            assertEquals(ok, page(ok))
        }
        for (bad in listOf(
            null,
            "",
            "u",
            "http://www.riyadhairmetropolitano.com/",
            "https://riyadhairmetropolitano.com.example.com/",
            "https://riyadhairmetropolitano.com@example.com/",
            "https://user@www.riyadhairmetropolitano.com/",
            "intent://www.riyadhairmetropolitano.com/#Intent;end",
            "javascript:alert(1)",
            "https://exa mple.com"
        )) {
            assertEquals(null, page(bad), "$bad")
        }
    }

    @Test
    fun onlyATimeOfDayIsShownAsOne() {
        assertEquals("21:00", Jaleo.shownTime("21:00"))
        assertEquals("9:30", Jaleo.shownTime("9:30"))
        assertEquals(null, Jaleo.shownTime("por c"))
        assertEquals(null, Jaleo.shownTime(null))
    }

    @Test
    fun aFeedLargerThanAnyRealOneIsRefused() {
        val huge = """{"events": [], "padding": "${"x".repeat(EventFeed.MAX_CHARS)}"}"""
        assertFailsWith<IllegalArgumentException> { EventFeed.parse(huge) }
    }

    @Test
    fun everyListAndTextIsCutToWhatTheAppShows() {
        val long = "y".repeat(1_000)
        val one = """{"id": "$long", "title": "$long", "days": [${List(50) { "\"2026-11-25\"" }.joinToString()}],
            "time": "$long", "competition": "$long", "url": "$long", "extra": 1}"""
        val e = EventFeed.parse("""{"events": [$one]}""").events.single()
        assertEquals(EventFeed.MAX_TITLE, e.title.length)
        assertEquals(EventFeed.MAX_ID, e.id.length)
        assertEquals(EventFeed.MAX_DAYS, e.days.size)
        assertEquals(EventFeed.MAX_TIME, e.time!!.length)
        assertEquals(EventFeed.MAX_COMPETITION, e.competition!!.length)
        assertEquals(EventFeed.MAX_URL, e.url!!.length)
    }

    @Test
    fun aRunOfTwoWeeksKeepsEveryNight() {
        val days = (1..14).joinToString { "\"2027-06-%02d\"".format(it) }
        val run = EventFeed.parse("""{"events": [{"id": "run", "title": "Run", "days": [$days]}]}""").events.single()
        assertEquals(14, run.dates.size)
        assertIs<Day.Busy>(Jaleo.on(listOf(run), LocalDate.of(2027, 6, 14)))
    }

    @Test
    fun aFeedWithMoreEventsThanTheAppShowsKeepsTheFirstOnes() {
        val short = """{"id": "e", "title": "t", "days": ["2026-11-25"]}"""
        val feed = EventFeed.parse("""{"events": [${List(EventFeed.MAX_EVENTS + 50) { short }.joinToString()}]}""")
        assertEquals(EventFeed.MAX_EVENTS, feed.events.size)
    }
}
