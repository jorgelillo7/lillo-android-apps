package com.jorgelillo.slipper.ui

import android.app.Application
import androidx.activity.ComponentActivity
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.ViewModelStoreOwner
import androidx.lifecycle.viewmodel.compose.LocalViewModelStoreOwner
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.game.GameScreen
import com.jorgelillo.slipper.ui.game.RunState
import com.jorgelillo.slipper.ui.theme.KitchenLight
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** What makes a run wait, what the tap that resumes it does, and how it is left. */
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

    /** The moments of a run it was left at. */
    private val left = mutableListOf<World>()

    /** Back once: the screen's own handling, or the activity's when it has none. */
    private fun back() {
        compose.runOnUiThread { compose.activity.onBackPressedDispatcher.onBackPressed() }
        advance(2)
    }

    @Composable
    private fun Screen() = LilloTheme(KitchenLight) {
        GameScreen(
            seed = SEED,
            target = null,
            daily = false,
            skin = SlipperSkin.CLASSIC,
            muted = true,
            sounds = null,
            onLeave = { left += it },
            onCatch = {}
        )
    }

    private fun startRun() {
        compose.mainClock.autoAdvance = false
        compose.setContent { Screen() }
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

    /** An edge swipe during a run is easily an accident: the first back only pauses it. */
    @Test
    fun backPausesTheRunAndASecondOneLeavesItOnce() {
        startRun()
        back()
        assertTrue(paused(), "the first back pauses")
        assertTrue(left.isEmpty(), "and leaves nothing")
        val waiting = run().world!!
        assertTrue(waiting.time > 0.0)

        back()
        assertEquals(listOf(waiting), left.toList(), "the second one leaves the run as it stood")
        back()
        assertEquals(1, left.size, "a third one does not leave it again")

        compose.onNodeWithTag("game").performClick()
        advance(30)
        assertTrue(paused(), "a tap while it fades out does not set it running")
        assertEquals(waiting, run().world)
    }

    @Test
    fun aRunResumedAfterBackPausesAgainOnTheNextBack() {
        startRun()
        back()
        compose.onNodeWithTag("game").performClick()
        advance(2)
        assertTrue(!paused())
        back()
        assertTrue(paused())
        assertTrue(left.isEmpty())
    }

    /**
     * The system closed the app in the background: the screen comes back with its saved state and no
     * run in memory. It must not start one that is already moving.
     */
    @Test
    fun aRunLostWithTheProcessWaitsAtItsStart() {
        compose.mainClock.autoAdvance = false
        var process by mutableStateOf<ViewModelStoreOwner?>(emptyProcess())
        compose.setContent {
            // Keeps the screen's saved state while it is gone, as the system does; its ViewModels die with their owner.
            val saved = rememberSaveableStateHolder()
            process?.let { owner ->
                CompositionLocalProvider(LocalViewModelStoreOwner provides owner) {
                    saved.SaveableStateProvider("run") { Screen() }
                }
            }
        }
        advance(10)
        assertTrue(!paused(), "a new run starts moving")

        for (next in listOf(null, emptyProcess())) {
            compose.runOnUiThread { process = next }
            compose.waitForIdle() // the change reaches the composition; the clock then moves on
            advance(30)
        }
        assertTrue(paused(), "waiting for a tap")
        compose.onNodeWithTag("score").assertTextEquals("0")
        compose.onNodeWithTag("game").performClick()
        advance(30)
        assertTrue(!paused(), "a tap starts it")
    }

    private fun emptyProcess() = object : ViewModelStoreOwner {
        override val viewModelStore = ViewModelStore()
    }

    private companion object {
        const val SEED = 1L
        const val FRAME_MILLIS = 16L
    }
}
