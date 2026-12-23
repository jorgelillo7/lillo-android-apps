package com.jorgelillo.decisionwheel.ui

import android.app.Application
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTouchInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.shown
import com.jorgelillo.decisionwheel.domain.AppState
import com.jorgelillo.decisionwheel.domain.Decision
import com.jorgelillo.decisionwheel.domain.DecisionEngine
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.theme.WheelLight
import com.jorgelillo.decisionwheel.ui.wheel.WheelDegrees
import com.jorgelillo.decisionwheel.ui.wheel.WheelScreen
import kotlin.math.cos
import kotlin.math.sin
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The result card always names the slice under the pointer: whatever moves the slices takes it away. */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class WheelResultTest {
    @get:Rule
    val compose = createComposeRule()

    private val food = Wheel("food", "Food", listOf("Pizza", "Sushi", "Tacos", "Burger"))
    private var state by mutableStateOf(AppState(wheels = listOf(food)))
    private var onWheel by mutableStateOf(true)
    private var ticks = 0
    private val shared = mutableListOf<String>()
    private val accepted = mutableListOf<String>()

    /** The wheel screen; leaving it keeps its saved state, as navigation does on the way to Edit. */
    private fun show() = compose.setContent {
        val saved = rememberSaveableStateHolder()
        LilloTheme(WheelLight) {
            if (onWheel) {
                saved.SaveableStateProvider("food") {
                    WheelScreen(
                        wheel = state.wheel("food")!!,
                        state = state,
                        onBack = {},
                        onEdit = {},
                        onAccept = { accepted += it },
                        onShare = { shared += it },
                        onClearHistory = { state = state.copy(history = emptyList()) },
                        onTick = { ticks++ },
                        onToggleFavorite = {}
                    )
                }
            } else {
                Text("Editing")
            }
        }
    }

    private fun spinToAResult(): String {
        compose.onNodeWithTag("spin").performClick()
        compose.waitUntilExactlyOneExists(hasTestTag("accept"), TIMEOUT)
        return compose.onNodeWithTag("result").fetchSemanticsNode().config[SemanticsProperties.Text].single().text
    }

    private fun wheelDegrees(): Float =
        compose.onNode(SemanticsMatcher.keyIsDefined(WheelDegrees)).fetchSemanticsNode().config[WheelDegrees]

    private fun noResult() = compose.onNodeWithTag("accept").assertDoesNotExist()

    @Test
    fun aSlowDragTurnsTheWheelWithoutTickingAndTakesTheResultAway() {
        show()
        spinToAResult()
        val before = wheelDegrees()
        val ticksBefore = ticks

        // A quarter turn clockwise in three seconds: well under a fling, so no new spin starts.
        compose.onNode(SemanticsMatcher.keyIsDefined(WheelDegrees)).performTouchInput {
            val radius = width * 0.3f
            fun at(degrees: Double) = Offset(
                center.x + radius * cos(Math.toRadians(degrees)).toFloat(),
                center.y + radius * sin(Math.toRadians(degrees)).toFloat()
            )
            down(at(-90.0))
            for (step in 1..60) {
                advanceEventTime(50)
                moveTo(at(-90.0 + step * 1.5))
            }
            up()
        }
        compose.waitForIdle()

        assertNotEquals(before, wheelDegrees())
        assertEquals(ticksBefore, ticks)
        noResult()
        compose.onNodeWithTag("spin").assertIsEnabled()
    }

    @Test
    fun clearingTheVetoesTakesTheResultAway() {
        show()
        compose.onNodeWithText("Burger").performClick()
        spinToAResult()
        compose.onNodeWithTag("veto_reset").performClick()
        noResult()
    }

    @Test
    fun aResultSurvivesATripAwayUnlessTheOptionsChanged() {
        show()
        compose.onNodeWithText("Burger").performClick()
        val winner = spinToAResult()

        onWheel = false
        compose.waitForIdle()
        onWheel = true
        compose.waitForIdle()
        compose.onNodeWithTag("accept").assertExists()

        // Edited while away: the winner and the vetoed option are gone from the wheel.
        onWheel = false
        compose.waitForIdle()
        state = state.copy(wheels = listOf(food.copy(options = food.options - winner - "Burger")))
        onWheel = true
        compose.waitForIdle()
        noResult()
        compose.onNodeWithTag("veto_reset").assertDoesNotExist()
    }

    @Test
    fun clearingTheHistoryTakesTheResultAwayAndWaitsForTheSpin() {
        val yesterday = System.currentTimeMillis() - 24 * 60 * 60 * 1000L
        state = state.copy(history = listOf(Decision("food", "Pizza", yesterday)))
        show()

        compose.mainClock.autoAdvance = false
        compose.onNodeWithTag("spin").performClick()
        compose.mainClock.advanceTimeBy(400)
        compose.onNodeWithTag("history").assertIsNotEnabled()
        compose.mainClock.autoAdvance = true
        compose.waitUntilExactlyOneExists(hasTestTag("accept"), TIMEOUT)

        compose.onNodeWithTag("history").performClick()
        compose.onNodeWithTag("history_clear").performClick()
        compose.waitForIdle()
        noResult()
    }

    /**
     * A spin ticks the sound as the pointer passes slices, but never faster than about 40 a second:
     * more would blur into a buzz and flood the sound pool.
     */
    @Test
    fun aSpinTicksWithTheSoundOnNoFasterThanAboutFortyASecond() {
        show()
        val start = System.nanoTime()
        spinToAResult()
        val elapsedMillis = (System.nanoTime() - start) / 1_000_000

        assertTrue(ticks >= 1, "a spin ticks")
        assertTrue(ticks <= elapsedMillis / 25 + 1, "$ticks ticks in $elapsedMillis ms")
    }

    @Test
    fun withTheSoundOffASpinNeverTicksTheSound() {
        state = state.copy(soundOn = false)
        show()
        spinToAResult()
        assertEquals(0, ticks)
    }

    private fun recentlyAcceptedChips(avoidRepeats: Boolean): Boolean {
        val now = System.currentTimeMillis()
        state = state.copy(avoidRepeats = avoidRepeats, history = listOf(Decision("food", "Pizza", now - 60_000)))
        show()
        return compose.onAllNodes(hasText("Pizza \u23F1")).fetchSemanticsNodes().isNotEmpty()
    }

    /** With "avoid repeats" on, a result accepted a minute ago shows its chip as recent and the hint explains it. */
    @Test
    fun avoidRepeatsMarksARecentResultAsLessLikely() {
        assertTrue(recentlyAcceptedChips(avoidRepeats = true))
        compose.onNodeWithText("\u23F1 Picked recently: smaller slice, less chance").assertExists()
    }

    @Test
    fun withAvoidRepeatsOffNothingIsMarkedRecent() {
        assertEquals(false, recentlyAcceptedChips(avoidRepeats = false))
        compose.onNodeWithText("\u23F1 Picked recently: smaller slice, less chance").assertDoesNotExist()
    }

    /** What a screen reader says: the result when the wheel stops, and what each chip's looks mean. */
    @Test
    fun theResultAndTheChipsStatesAreSpoken() {
        val now = System.currentTimeMillis()
        state = state.copy(history = listOf(Decision("food", "Pizza", now - 60_000)))
        show()
        compose.onNodeWithContentDescription("Pizza, picked recently").assertIsOn()
        compose.onNodeWithText("Burger").performClick()
        compose.onNodeWithText("Burger").assertIsOff()
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.StateDescription, "Left out"))

        val winner = spinToAResult()
        compose.onNodeWithContentDescription("It's decided! $winner")
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite))
    }

    /** Turn order: each winner is taken out and the wheel spins again, down to the last one. */
    @Test
    fun takingTheWinnerOutSpinsAmongTheRestUntilOneIsLeft() {
        state = state.copy(wheels = listOf(food.copy(options = listOf("Pizza", "Sushi", "Tacos"))))
        show()
        val first = spinToAResult()
        compose.onNodeWithTag("remove_again").performClick()
        compose.waitUntil(TIMEOUT) { compose.shown("accept") && result() != first }
        val second = result()
        compose.onNodeWithText(first).assertIsOff()
        assertPointerOn(second, setOf(first))

        compose.onNodeWithTag("remove_again").performClick()
        compose.waitUntil(TIMEOUT) { compose.shown("accept") && result() != second }
        assertEquals(setOf("Pizza", "Sushi", "Tacos") - first - second, setOf(result()))
        compose.onNodeWithTag("again").assertDoesNotExist()
        compose.onNodeWithTag("remove_again").assertDoesNotExist()
        compose.onNodeWithTag("accept").performClick()
        noResult()
    }

    private fun result() =
        compose.onNodeWithTag("result").fetchSemanticsNode().config[SemanticsProperties.Text].single().text

    private fun assertPointerOn(option: String, vetoed: Set<String>) {
        val weights = DecisionEngine.weights(state.wheels.single().options, vetoed, emptyList(), 0L, true)
        val segments = DecisionEngine.segments(weights)
        assertEquals(option, DecisionEngine.segmentAtPointer(segments, wheelDegrees().toDouble())!!.option)
    }

    @Test
    fun anAcceptedResultCanBeShared() {
        show()
        val winner = spinToAResult()
        compose.onNodeWithTag("accept").performClick()
        compose.onNodeWithText("Share").performClick()
        compose.waitForIdle()
        assertEquals(listOf(winner), shared)
    }

    private fun tapTwice(tag: String) {
        compose.mainClock.autoAdvance = false
        // The second tap lands on the card while it fades.
        repeat(2) {
            compose.onNodeWithTag(tag).performSemanticsAction(SemanticsActions.OnClick)
            compose.mainClock.advanceTimeByFrame()
        }
        compose.mainClock.autoAdvance = true
        compose.waitForIdle()
    }

    @Test
    fun aDoubleTapOnTheCardCountsOnce() {
        show()
        val first = spinToAResult()
        tapTwice("accept")
        assertEquals(listOf(first), accepted)

        val second = spinToAResult()
        tapTwice("remove_again")
        compose.waitUntil(TIMEOUT) { compose.shown("accept") }
        compose.onNodeWithText(second).assertIsOff()
        assertPointerOn(result(), setOf(second))
    }

    /** Its message goes with a result: Share never sends the one before. */
    @Test
    fun shareSendsTheLastResultAccepted() {
        show()
        spinToAResult()
        compose.onNodeWithTag("accept").performClick()
        compose.waitUntilExactlyOneExists(hasText("Share"), TIMEOUT)
        // Gone with the spin's first second, long before its own ten are up.
        compose.mainClock.autoAdvance = false
        compose.onNodeWithTag("spin").performClick()
        compose.mainClock.advanceTimeBy(1_000)
        compose.onNodeWithText("Share").assertDoesNotExist()
        compose.mainClock.autoAdvance = true
        compose.waitUntilExactlyOneExists(hasTestTag("accept"), TIMEOUT)
        val second = result()
        compose.onNodeWithTag("accept").performClick()
        compose.waitUntilExactlyOneExists(hasText("Share"), TIMEOUT)
        compose.onNodeWithText("Share").performClick()
        compose.waitForIdle()
        assertEquals(listOf(second), shared)
    }

    /** More chances are not a penalty, and a recent result among them still is. */
    @Test
    fun onlyARecentResultIsMarkedWhateverItsChances() {
        val now = System.currentTimeMillis()
        state = state.copy(
            wheels = listOf(food.copy(chances = mapOf("Pizza" to 3, "Sushi" to 2))),
            history = listOf(Decision("food", "Pizza", now - 60_000))
        )
        show()
        compose.onNodeWithContentDescription("Pizza, picked recently").assertExists()
        compose.onNodeWithContentDescription("Sushi, picked recently").assertDoesNotExist()
    }

    @Test
    fun aWheelWithOneOptionLeftCannotSpin() {
        show()
        listOf("Pizza", "Sushi", "Tacos").forEach { compose.onNodeWithText(it).performClick() }
        compose.onNodeWithTag("spin").assertIsNotEnabled()
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
