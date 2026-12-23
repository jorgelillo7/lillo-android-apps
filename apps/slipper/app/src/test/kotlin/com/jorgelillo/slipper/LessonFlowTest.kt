package com.jorgelillo.slipper

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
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

/**
 * The first run ever through the real MainActivity: it is the lesson, whose slippers are not the
 * seed's, so its result offers no "Challenge a friend"; the next run's result does.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class LessonFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun advanceUntil(condition: () -> Boolean) = compose.waitUntil(TIMEOUT) {
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
        condition()
    }

    @Test
    fun theLessonRunOffersNoChallengeButTheNextRunDoes() {
        compose.mainClock.autoAdvance = false
        advanceUntil { compose.shown("play") }
        compose.onNodeWithTag("play").performClick()
        advanceUntil { compose.shown("final_score") }
        assertFalse(compose.shown("challenge_friend"), "the lesson's slippers are not the seed's")

        compose.onNodeWithTag("retry").performClick()
        advanceUntil { !compose.shown("final_score") }
        advanceUntil { compose.shown("final_score") }
        // A run that beats the lesson is a record and goes as a picture; either way it carries the link.
        assertTrue(
            compose.shown("challenge_friend") || compose.shown("share_daily"),
            "an ordinary run can be sent to a friend"
        )
    }

    private fun back() {
        compose.runOnUiThread { compose.activity.onBackPressedDispatcher.onBackPressed() }
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
    }

    private fun saved(): Saved = runBlocking {
        (compose.activity.application as SlipperApplication).store.state.first()
    }

    /** Leaving the first run too soon must not cost the player the only run that teaches. */
    @Test
    fun aLessonLeftFromThePauseIsOfferedAgain() {
        compose.mainClock.autoAdvance = false
        advanceUntil { compose.shown("play") }
        compose.onNodeWithTag("play").performClick()
        advanceUntil { compose.shown("score") }
        compose.mainClock.advanceTimeBy(1_000)
        back()
        back()
        advanceUntil { compose.shown("play") && !compose.shown("score") }
        advanceUntil { saved().best > 0 }
        assertEquals(0, saved().runs, "not a run yet")

        compose.onNodeWithTag("play").performClick()
        advanceUntil { compose.shown("final_score") }
        assertFalse(compose.shown("challenge_friend"), "the lesson again")
        advanceUntil { saved().runs == 1 }
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
