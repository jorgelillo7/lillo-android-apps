package com.jorgelillo.slipper

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The first run ever through the real MainActivity: it is the lesson, whose slippers are not the
 * seed's, so its result offers no "Challenge a friend"; the next run's result does. One test per
 * class: the DataStore file opens once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], qualifiers = RobolectricDeviceQualifiers.Pixel7)
class LessonFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

    private fun advanceUntil(condition: () -> Boolean) = compose.waitUntil(TIMEOUT) {
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
        condition()
    }

    @Test
    fun theLessonRunOffersNoChallengeButTheNextRunDoes() {
        compose.mainClock.autoAdvance = false
        advanceUntil { shown("play") }
        compose.onNodeWithTag("play").performClick()
        advanceUntil { shown("final_score") }
        assertFalse(shown("challenge_friend"), "the lesson's slippers are not the seed's")

        compose.onNodeWithTag("retry").performClick()
        advanceUntil { !shown("final_score") }
        advanceUntil { shown("final_score") }
        assertTrue(shown("challenge_friend"), "an ordinary run can be sent to a friend")
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
