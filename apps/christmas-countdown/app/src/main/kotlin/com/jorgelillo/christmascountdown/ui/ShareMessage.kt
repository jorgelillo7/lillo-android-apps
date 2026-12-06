package com.jorgelillo.christmascountdown.ui

import android.content.res.Resources
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.CountdownState

/** The shared text follows the mode on screen: "81 days and 13 hours" or "82 sleeps". */
internal fun shareMessage(resources: Resources, state: CountdownState, sleepsMode: Boolean): String = when (state) {
    CountdownState.ChristmasDay -> resources.getString(R.string.share_text_christmas)

    is CountdownState.Counting -> if (sleepsMode) {
        val sleeps = state.sleeps.toInt()
        resources.getQuantityString(R.plurals.share_text_sleeps, sleeps, sleeps)
    } else {
        val days = state.timeLeft.days.toInt()
        val hours = state.timeLeft.hours
        val daysText = resources.getQuantityString(R.plurals.share_days, days, days)
        val hoursText = resources.getQuantityString(R.plurals.share_hours, hours, hours)
        when {
            days > 0 && hours > 0 -> resources.getString(R.string.share_text_time_two, daysText, hoursText)
            days > 0 -> resources.getString(R.string.share_text_time_one, daysText)
            hours > 0 -> resources.getString(R.string.share_text_time_one, hoursText)
            else -> resources.getString(R.string.share_text_time_soon)
        }
    }
}
