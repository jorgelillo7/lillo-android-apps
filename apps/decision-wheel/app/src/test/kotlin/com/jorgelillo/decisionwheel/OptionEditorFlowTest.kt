package com.jorgelillo.decisionwheel

import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.unit.dp
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.tapTag
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

/** Typing in the editor through the real activity: the phone turned half-way, the keyboard over the list. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class OptionEditorFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun openEditor() {
        compose.tapTag("wheel_preset-eat-out", TIMEOUT)
        compose.tapTag("edit", TIMEOUT)
    }

    private fun turn(side: String) {
        RuntimeEnvironment.setQualifiers(side)
        compose.activityRule.scenario.recreate()
        compose.waitForIdle()
    }

    private fun keyboard(height: Int) {
        compose.runOnUiThread {
            val pixels = (height * compose.activity.resources.displayMetrics.density).toInt()
            val insets = WindowInsetsCompat.Builder()
                .setInsets(WindowInsetsCompat.Type.ime(), Insets.of(0, 0, 0, pixels))
                .setVisible(WindowInsetsCompat.Type.ime(), height > 0)
                .build()
            ViewCompat.dispatchApplyWindowInsets(compose.activity.window.decorView, insets)
        }
        compose.mainClock.advanceTimeBy(1_000)
        compose.waitForIdle()
    }

    private fun assertWholeAbove(tag: String, keyboard: Int) {
        val field = compose.onNodeWithTag(tag).getUnclippedBoundsInRoot()
        // The window, not onRoot(): the caret's handle is a root of its own.
        val window = with(compose.density) { compose.activity.window.decorView.height.toDp() }
        assertTrue(field.top >= 48.dp, "$tag starts at ${field.top}, under the title")
        assertTrue(field.bottom <= window - keyboard.dp + 0.5.dp, "$tag ends at ${field.bottom} of $window")
    }

    /** The option is far enough down that the list, sideways, does not show its row at first. */
    @Test
    fun anOptionBeingTypedKeepsTheFocusWhenThePhoneIsTurnedAndBack() {
        openEditor()
        compose.onNodeWithTag("option_5").performClick()
        val before = compose.onNodeWithTag("option_text").fetchSemanticsNode()
            .config[SemanticsProperties.EditableText].text
        compose.onNodeWithTag("option_text").performTextInput("one")

        turn("+land")
        compose.onNodeWithTag("option_text").assertIsFocused().performTextInput("two")
        turn("+port")
        compose.onNodeWithTag("option_text").assertIsFocused().performTextInput("three")
        compose.onNodeWithTag("option_text").assertTextEquals("${before}onetwothree")
    }

    @Test
    fun theNewOptionKeepsTheFocusWhenThePhoneIsTurned() {
        openEditor()
        compose.onNodeWithTag("new_option").performClick()
        compose.onNodeWithTag("new_option").performTextInput("Ra")
        turn("+land")
        compose.onNodeWithTag("new_option").assertIsFocused().performTextInput("men")
        assertEquals(
            "Ramen",
            compose.onNodeWithTag("new_option").fetchSemanticsNode().config[SemanticsProperties.EditableText].text
        )
    }

    @Test
    fun theCaretOpensAfterTheText() {
        openEditor()
        compose.onNodeWithTag("option_0").performClick()
        val field = compose.onNodeWithTag("option_text").fetchSemanticsNode().config
        val length = field[SemanticsProperties.EditableText].length
        assertTrue(length > 0)
        assertEquals(TextRange(length), field[SemanticsProperties.TextSelectionRange])
    }

    @Test
    @Config(qualifiers = "+land")
    fun theFieldBeingTypedInIsWholeAboveTheKeyboard() {
        openEditor()
        listOf("name", "new_option", "option_5").forEach { tag ->
            compose.onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag(tag))
            compose.onNodeWithTag(tag).performClick()
            keyboard(KEYBOARD_DP)
            assertWholeAbove(if (tag == "option_5") "option_text" else tag, KEYBOARD_DP)
            keyboard(0)
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L

        /** Gboard with its suggestions, sideways. */
        const val KEYBOARD_DP = 240
    }
}
