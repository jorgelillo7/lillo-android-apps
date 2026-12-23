package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.whoslying.domain.Entry
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.GameSettings
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.theme.NeonDark
import kotlin.random.Random
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The debate's clock is one button with its hint, inside the ring or below it. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class DebateTimerTest {
    @get:Rule
    val compose = createComposeRule()

    private fun theHintPausesAndResumes() {
        val pack = WordPack("places", "Places", "🗺️", listOf(Entry("Beach", listOf("Pool"))))
        val game = Game.deal(listOf("Ana", "Bea", "Carlos"), GameSettings(), pack, pack.entries.first(), Random(3))
        compose.mainClock.autoAdvance = false
        compose.setContent {
            LilloTheme(NeonDark) {
                DebateScreen(game, game.alive.map { it.player }.toSet(), 300, {}, {}, {}, {})
            }
        }
        assertReads("Tap to pause", action = "pause the clock")
        tap("Tap to pause")
        assertReads("Paused · tap to resume", action = "start the clock again")
        tap("Paused · tap to resume")
        assertReads("Tap to pause", action = "pause the clock")
    }

    /** The finger lands on the words themselves, not on the ring. */
    private fun tap(hint: String) {
        compose.onNodeWithText(hint, useUnmergedTree = true).performClick()
        compose.mainClock.advanceTimeBy(100)
    }

    private fun assertReads(hint: String, action: String) {
        val timer = compose.onNodeWithTag("timer").assertTextContains(hint)
        assertEquals(action, timer.fetchSemanticsNode().config.getOrNull(SemanticsActions.OnClick)?.label)
    }

    @Test
    fun theHintInsideTheRingPausesTheClock() = theHintPausesAndResumes()

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun theHintBelowTheRingPausesTheClock() = theHintPausesAndResumes()
}
