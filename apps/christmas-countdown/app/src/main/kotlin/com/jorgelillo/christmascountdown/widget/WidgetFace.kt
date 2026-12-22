package com.jorgelillo.christmascountdown.widget

import android.content.res.Resources
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.AdventCalendar
import com.jorgelillo.christmascountdown.domain.CountdownState
import java.time.LocalDate

/** What the widget shows: a big value and the label under it. */
internal data class WidgetFace(val value: String, val label: String)

/**
 * Days or sleeps by mode. On Christmas Eve the time mode shows the hours left, rounded up so it
 * never reads 0 before midnight; the widget refreshes every 30 minutes, so nothing finer.
 */
internal fun widgetFace(resources: Resources, state: CountdownState, sleepsMode: Boolean): WidgetFace = when (state) {
    CountdownState.ChristmasDay -> WidgetFace("🎄", resources.getString(R.string.widget_christmas))

    is CountdownState.Counting -> {
        val time = state.timeLeft
        when {
            sleepsMode -> count(resources, R.plurals.sleeps_left, state.sleeps.toInt())

            time.days > 0 -> count(resources, R.plurals.widget_days, time.days.toInt())

            else -> {
                val partHour = time.minutes > 0 || time.seconds > 0
                count(resources, R.plurals.widget_hours, (time.hours + if (partHour) 1 else 0).coerceAtLeast(1))
            }
        }
    }
}

private fun count(resources: Resources, plural: Int, count: Int) =
    WidgetFace(count.toString(), resources.getQuantityString(plural, count))

/** Today's door while it waits to be opened (1 to 24 December); null once opened and out of the season. */
internal fun waitingDoor(today: LocalDate, openedDoors: Set<Int>): Int? =
    today.dayOfMonth.takeIf { AdventCalendar.canOpen(it, today) && it !in openedDoors }
