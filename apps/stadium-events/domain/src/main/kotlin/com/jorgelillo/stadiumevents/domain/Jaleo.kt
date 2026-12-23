package com.jorgelillo.stadiumevents.domain

import java.time.LocalDate
import java.time.LocalDateTime
import java.time.LocalTime
import java.time.format.DateTimeParseException

/** The answer the app gives for one day: is it busy around the stadium? */
sealed interface Day {
    val date: LocalDate

    /** [maybe]: the event is on this day or another, not fixed yet ("sábado o domingo"). */
    data class Busy(override val date: LocalDate, val event: StadiumEvent, val maybe: Boolean) : Day

    data class Calm(override val date: LocalDate) : Day
}

/** A busy day after tomorrow, for the short list under the answer. */
data class UpcomingDay(val event: StadiumEvent, val date: LocalDate, val maybe: Boolean)

/** The two times a day the reminder job runs: the evening before, and the morning as a catch-up. */
enum class Slot(val time: LocalTime) {
    MORNING(LocalTime.of(9, 0)),
    EVENING(LocalTime.of(19, 0))
}

/** A reminder to show: about today (the morning catch-up) or tomorrow (the evening before). */
data class Reminder(val day: Day.Busy, val today: Boolean)

object Jaleo {
    /** How long before the start the area gets busy: a rule of thumb, not traffic data. */
    const val BUSY_HOURS_BEFORE = 2L

    /** How long after the start an event stops being today's answer on the widget: about a match or a concert. */
    const val OVER_HOURS_AFTER_START = 3L

    /** "2027 UEFA Champions League Final": the year is noise next to a date. */
    private val LEADING_YEAR = Regex("^\\d{4}\\s+")

    /** A copy older than this may lack what was announced since: a quiet day is no longer a promise. */
    const val TRUSTED_MILLIS = 48 * 60 * 60 * 1000L

    /** A copy can be dated this far ahead (a time zone, a clock corrected); further, its date says nothing. */
    private const val AHEAD_MILLIS = 24 * 60 * 60 * 1000L

    /** Whether the copy downloaded at [fetchedAt] is over [limit] old at [now] (epoch millis), or dated days ahead. */
    fun olderThan(limit: Long, fetchedAt: Long, now: Long): Boolean = now - fetchedAt !in -AHEAD_MILLIS..limit

    /** Whether the copy downloaded at [fetchedAt] is too old at [now] (epoch millis) to say "quiet" flatly. */
    fun stale(fetchedAt: Long?, now: Long): Boolean = fetchedAt != null && olderThan(TRUSTED_MILLIS, fetchedAt, now)

    /** The answer for [date], the same rule for today and tomorrow. */
    fun on(events: List<StadiumEvent>, date: LocalDate): Day {
        val event = events
            .filter { date in it.dates }
            // A fixed date beats a maybe, and the biggest event wins (a concert over a match).
            .sortedWith(compareBy<StadiumEvent> { it.either }.thenBy { if (it.level == Level.MAX) 0 else 1 })
            .firstOrNull()
        return if (event == null) Day.Calm(date) else Day.Busy(date, event, maybe = event.either)
    }

    fun tomorrow(events: List<StadiumEvent>, today: LocalDate): Day = on(events, today.plusDays(1))

    /**
     * The widget's one answer at [now]: today while today is busy, else tomorrow. Today's event drops
     * out [OVER_HOURS_AFTER_START] hours after its start; one with no start time stays all day.
     */
    fun headline(events: List<StadiumEvent>, now: LocalDateTime): Day {
        val today = now.toLocalDate()
        val notOver = events.filterNot { today in it.dates && over(it, now) }
        return on(notOver, today) as? Day.Busy ?: tomorrow(events, today)
    }

    private fun over(event: StadiumEvent, now: LocalDateTime): Boolean =
        startTime(event.time)?.let { now >= now.toLocalDate().atTime(it).plusHours(OVER_HOURS_AFTER_START) } ?: false

    /** The next run of the reminder job: the first [Slot] strictly after [now]. */
    fun nextSlot(now: LocalDateTime): LocalDateTime = (0L..1L).asSequence()
        .flatMap { days -> Slot.entries.asSequence().map { now.toLocalDate().plusDays(days).atTime(it.time) } }
        .first { it > now }

    /**
     * What the reminder job shows when it runs at [now], decided from the clock and the day already
     * reminded ([remindedFor]), never from when the job was planned, so a late run still does the
     * right thing:
     * - from 19:00, tomorrow if it is busy (the evening before);
     * - from 09:00, today if it is busy and nothing was shown for it yet (the evening reminder did
     *   not arrive: phone off, app installed that morning), unless the event has started;
     * - nothing between 00:00 and 08:59.
     */
    fun reminder(events: List<StadiumEvent>, now: LocalDateTime, remindedFor: LocalDate?): Reminder? {
        val time = now.toLocalTime()
        val today = now.toLocalDate()
        return when {
            time < Slot.MORNING.time -> null

            time < Slot.EVENING.time -> (on(events, today) as? Day.Busy)
                ?.takeIf { remindedFor != today && !started(it.event, time) }
                ?.let { Reminder(it, today = true) }

            else -> (tomorrow(events, today) as? Day.Busy)
                ?.takeIf { remindedFor != it.date }
                ?.let { Reminder(it, today = false) }
        }
    }

    private fun started(event: StadiumEvent, time: LocalTime): Boolean =
        startTime(event.time)?.let { time >= it } ?: false

    private fun startTime(time: String?): LocalTime? = time?.let {
        try {
            LocalTime.parse(it.padStart(5, '0'))
        } catch (_: DateTimeParseException) {
            null
        }
    }

    /**
     * The next busy days after tomorrow, one row per event (its first day after tomorrow), soonest
     * first. Tomorrow's own date is left out, as the answer card already shows it: a tour's later
     * nights stay, and tomorrow's unfixed match is left out whole, since the card names both days.
     */
    fun upcoming(events: List<StadiumEvent>, today: LocalDate, limit: Int = 3): List<UpcomingDay> {
        val shown = (tomorrow(events, today) as? Day.Busy)?.event
        val after = today.plusDays(1)
        return events
            .filterNot { shown != null && shown.either && it.id == shown.id }
            .mapNotNull { event ->
                event.dates.firstOrNull { it > after }?.let { UpcomingDay(event, it, event.either) }
            }
            .sortedBy { it.date }
            .take(limit)
    }

    /** The feed's [time] as it is, or null when it is no time of day ("por confirmar"). */
    fun shownTime(time: String?): String? = time?.takeIf { startTime(it) != null }

    /** "19:00" for a 21:00 start: from when the area gets busy. Null without a start time. */
    fun busyFrom(time: String?): String? = startTime(time)?.minusHours(BUSY_HOURS_BEFORE)?.toString()

    /** "Atlético de Madrid vs Viking FK" → "Atlético – Viking FK": shorter, for big text. */
    fun shortTitle(title: String): String = title
        .replace(LEADING_YEAR, "")
        .replace("Atlético de Madrid", "Atlético")
        .replace(" vs ", " – ")
        .trim()
}
