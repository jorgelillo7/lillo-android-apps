package com.jorgelillo.slipper

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import com.jorgelillo.core.screenshottesting.shown
import com.jorgelillo.slipper.data.Saved
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A whole run through the real MainActivity on the JVM: play, get caught (no taps: the kid runs
 * into furniture and slippers until the grandma closes the gap), the result, and the next run. The game asks for a frame every frame, so
 * the test moves Compose's clock itself.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = TestSlipperApplication::class)
class SlipperFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun saved(): Saved = runBlocking {
        (compose.activity.application as SlipperApplication).store.state.first()
    }

    private fun advanceUntilShown(tag: String) = compose.advanceUntilShown(tag, TIMEOUT, FRAME_STEP_MILLIS)

    private fun tap(tag: String) {
        advanceUntilShown(tag)
        compose.onNodeWithTag(tag).performClick()
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
    }

    @Test
    fun aRunEndsCaughtAndTheNextOneStarts() {
        compose.mainClock.autoAdvance = false
        tap("play")
        advanceUntilShown("final_score")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 1
        }
        assertTrue(saved().best > 0)

        tap("retry")
        // The previous result fades out first: wait for it to go, then for the next one.
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            !compose.shown("final_score")
        }
        advanceUntilShown("final_score")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 2
        }

        // The run of the day, from home: its best is kept for today.
        tap("home")
        // Let the result fade out first: a tap during the transition goes nowhere.
        compose.mainClock.advanceTimeBy(1_000)
        tap("daily")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 3
        }
        assertTrue(saved().dailyBest(TestSlipperApplication.START_DAY) > 0)
    }

    private fun back() {
        compose.runOnUiThread { compose.activity.onBackPressedDispatcher.onBackPressed() }
        compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
    }

    @Test
    fun backPausesARunAndASecondOneGoesHomeCountingIt() {
        compose.mainClock.autoAdvance = false
        tap("play")
        advanceUntilShown("score")
        compose.mainClock.advanceTimeBy(1_000)
        back()
        assertTrue(compose.shown("paused"))
        assertEquals(0, saved().runs, "still going")

        back()
        advanceUntilShown("play")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            saved().runs == 1
        }
        assertEquals(0, saved().best, "a run left halfway sets no best")
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
