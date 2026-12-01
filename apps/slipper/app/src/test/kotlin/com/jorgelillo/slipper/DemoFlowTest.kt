package com.jorgelillo.slipper

import android.content.Intent
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.slipper.domain.Demo
import com.jorgelillo.slipper.domain.Engine
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The store screenshots' demo through the real MainActivity, launched with the debug extra: the
 * fixed run, no lesson, standing still at its first stop on the same score the engine gives, a
 * tap going on to the next, and the run ending once the autopilot lets go. One test per class: the
 * DataStore file opens once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], qualifiers = RobolectricDeviceQualifiers.Pixel7)
class DemoFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

    private fun advanceUntilShown(tag: String) {
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
            shown(tag)
        }
    }

    private fun score(): Int = compose.onNodeWithTag("score").fetchSemanticsNode()
        .config[SemanticsProperties.Text].joinToString("").filter { it.isDigit() }.toInt()

    /** The engine's own run on autopilot, up to the first stop. */
    private fun expectedFirstStop(): Int {
        var w = Engine.start(Demo.SEED)
        while (w.time < Demo.STOPS.first()) w = Engine.step(w, Demo.input(w))
        return w.score
    }

    @Test
    fun theDemoStandsStillAtEachStopAndEndsOnItsOwn() {
        val intent = Intent(ApplicationProvider.getApplicationContext(), MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_DEMO, true)
        ActivityScenario.launch<MainActivity>(intent).use {
            compose.mainClock.autoAdvance = false
            advanceUntilShown("play")
            compose.onNodeWithTag("play").performClick()
            advanceUntilShown("demo_hold_1")
            assertEquals(expectedFirstStop(), score(), "the same picture every time")
            repeat(20) { compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS) }
            assertEquals(expectedFirstStop(), score(), "still while held")

            compose.onNodeWithTag("game").performClick()
            compose.waitUntil(TIMEOUT) {
                compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
                !shown("demo_hold_1")
            }
            repeat(5) { compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS) }
            assertTrue(score() > expectedFirstStop(), "going on after the tap")
            advanceUntilShown("demo_hold_2")
            compose.onNodeWithTag("game").performClick()
            advanceUntilShown("final_score")
        }
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
