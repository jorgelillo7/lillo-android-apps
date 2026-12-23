package com.jorgelillo.slipper

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.lifecycle.Lifecycle
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import com.jorgelillo.core.screenshottesting.shown
import com.jorgelillo.slipper.data.Saved
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** A run of the day that starts before midnight and ends after it, through the real MainActivity. */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = TestSlipperApplication::class)
class DailyAtMidnightFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private val app get() = compose.activity.application as TestSlipperApplication

    private fun saved(): Saved = runBlocking { app.store.state.first() }

    /**
     * A run of the day counts for the day it started on, whatever the clock says when the kid is caught:
     * its score belongs to that day's run, not to the one the new day brings. The result compares it with
     * that day's best, so beating the first run's score of 1 reads as a new record.
     */
    @Test
    fun aRunOfTheDayCaughtAfterMidnightCountsForTheDayItStartedOn() {
        val started = TestSlipperApplication.START_DAY
        compose.mainClock.autoAdvance = false
        compose.advanceUntilShown("daily", TIMEOUT, FRAME_STEP_MILLIS)
        runBlocking { app.store.update { it.copy(dailyDay = started, dailyBest = 1) } }
        compose.onNodeWithTag("daily").performClick()
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)

        app.day = started + 1

        compose.advanceUntilShown("final_score", TIMEOUT, FRAME_STEP_MILLIS)
        compose.onNodeWithTag("verdict").assertTextEquals(compose.activity.getString(R.string.new_record))
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 1
        }
        assertEquals(started, saved().dailyDay)
        assertTrue(saved().dailyBest(started) > 0)
        assertEquals(0, saved().dailyBest(started + 1))
    }

    /** The home left open past midnight, or found again the next day, is the new day's. */
    @Test
    fun theHomeMovesOnToTheNewDayWhenTheAppComesBack() {
        val started = TestSlipperApplication.START_DAY
        runBlocking { app.store.update { it.copy(runs = 1, dailyDay = started, dailyBest = 500) } }
        compose.waitUntil(TIMEOUT) { compose.shown("errands") && !compose.shown("daily_not_played") }

        app.day = started + 1
        compose.activityRule.scenario.moveToState(Lifecycle.State.STARTED)
        compose.activityRule.scenario.moveToState(Lifecycle.State.RESUMED)
        compose.waitUntil(TIMEOUT) { compose.shown("daily_not_played") }
    }

    /** The date goes back a day: the same run of the day, played already, and a better score is its record. */
    @Test
    fun afterTheDateGoesBackTheRunOfTheDayIsStillTheOnePlayed() {
        val played = TestSlipperApplication.START_DAY + 1
        compose.mainClock.autoAdvance = false
        compose.advanceUntilShown("daily", TIMEOUT, FRAME_STEP_MILLIS)
        runBlocking { app.store.update { it.copy(runs = 1, dailyDay = played, dailyBest = 1, dailyStreak = 3) } }
        // The stored state reaches the home: the run counts as played although the date is the day before.
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            compose.shown("errands")
        }
        assertFalse(compose.shown("daily_not_played"))

        compose.onNodeWithTag("daily").performClick()
        compose.advanceUntilShown("final_score", TIMEOUT, FRAME_STEP_MILLIS)
        compose.onNodeWithTag("verdict").assertTextEquals(compose.activity.getString(R.string.new_record))
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 2
        }
        assertEquals(played, saved().dailyDay)
        assertEquals(3, saved().dailyStreak)
        assertTrue(saved().dailyBest(TestSlipperApplication.START_DAY) > 1)
    }

    /** An ordinary run begun just before midnight does the errands of the day it was begun on. */
    @Test
    fun aRunBegunBeforeMidnightIsJudgedByThatDaysErrands() {
        val started = TestSlipperApplication.START_DAY
        compose.mainClock.autoAdvance = false
        compose.advanceUntilShown("play", TIMEOUT, FRAME_STEP_MILLIS)
        runBlocking { app.store.update { it.copy(runs = 1) } }
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
        compose.onNodeWithTag("play").performClick()
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
        app.day = started + 1
        compose.advanceUntilShown("final_score", TIMEOUT, FRAME_STEP_MILLIS)
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 2
        }
        assertEquals(started, saved().errandsDay)
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
