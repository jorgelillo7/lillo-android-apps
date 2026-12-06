package com.jorgelillo.slipper.ui

import android.app.Application
import androidx.activity.ComponentActivity
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.lifecycle.ViewModelProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.ui.game.GameScreen
import com.jorgelillo.slipper.ui.game.RunState
import com.jorgelillo.slipper.ui.theme.KitchenLight
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** A run waits when the window loses focus, and the tap that resumes it is not a jump. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class RunPauseTest {
    @get:Rule
    val compose = createAndroidComposeRule<ComponentActivity>()

    private fun advance(frames: Int) = repeat(frames) { compose.mainClock.advanceTimeBy(FRAME_MILLIS) }

    private fun paused() = compose.onAllNodes(hasTestTag("paused")).fetchSemanticsNodes().isNotEmpty()

    private fun run() = ViewModelProvider(compose.activity)["run-$SEED", RunState::class.java]

    private fun setWindowFocus(focused: Boolean) {
        compose.runOnUiThread {
            val decor = compose.activity.window.decorView
            decor.viewTreeObserver.javaClass.getDeclaredMethod("dispatchOnWindowFocusChange", Boolean::class.java)
                .apply { isAccessible = true }
                .invoke(decor.viewTreeObserver, focused)
        }
        advance(2)
    }

    private fun startRun() {
        compose.mainClock.autoAdvance = false
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameScreen(
                    seed = SEED,
                    target = null,
                    daily = false,
                    skin = SlipperSkin.CLASSIC,
                    muted = true,
                    sounds = null,
                    onCatch = {}
                )
            }
        }
        advance(10)
        setWindowFocus(true)
    }

    /**
     * The notification shade or a system dialog takes window focus without pausing the activity: the
     * run must wait for a tap there too, or the kid keeps running unseen.
     */
    @Test
    fun aRunWaitsWhenTheWindowLosesFocus() {
        startRun()
        assertTrue(!paused(), "running before the focus goes")
        val before = run().world!!.time
        assertTrue(before > 0.0, "the run is going")

        setWindowFocus(false)
        assertTrue(paused(), "paused once the focus goes")
        val frozen = run().world!!.time
        advance(30)
        assertEquals(frozen, run().world!!.time, "the run does not move while it waits")
    }

    /** The tap that brings the run back only resumes it: the kid is still on the floor right after it. */
    @Test
    fun theTapThatResumesARunDoesNotJump() {
        startRun()
        setWindowFocus(false)
        assertTrue(paused())

        compose.onNodeWithTag("game").performClick()
        advance(2)
        assertTrue(!paused(), "running again")
        assertEquals(0.0, run().world!!.kid.vy, "no jump from the resuming tap")
    }

    private companion object {
        const val SEED = 1L
        const val FRAME_MILLIS = 16L
    }
}
