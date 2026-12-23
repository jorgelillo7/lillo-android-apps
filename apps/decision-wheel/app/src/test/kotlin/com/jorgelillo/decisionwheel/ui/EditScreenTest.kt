package com.jorgelillo.decisionwheel.ui

import android.app.Application
import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotFocused
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextClearance
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.compose.ui.unit.dp
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.designsystem.R as CoreR
import com.jorgelillo.core.screenshottesting.FoldTester
import com.jorgelillo.core.screenshottesting.FoldableSizes
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.edit.EditScreen
import com.jorgelillo.decisionwheel.ui.theme.WheelLight
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Editing a wheel: what it takes to save one, and deleting it. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class EditScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private var saved: Wheel? = null
    private var deleted = false
    private var left = false
    private lateinit var back: OnBackPressedDispatcher

    private fun show(initial: Wheel = Wheel("w", "", emptyList()), isNew: Boolean = true) = compose.setContent {
        back = LocalOnBackPressedDispatcherOwner.current!!.onBackPressedDispatcher
        LilloTheme(WheelLight) {
            EditScreen(initial, isNew, onSave = { saved = it }, onDelete = { deleted = true }, onBack = { left = true })
        }
    }

    private fun add(option: String) {
        compose.onNodeWithTag("new_option").performTextInput(option)
        compose.onNodeWithTag("new_option").performImeAction()
    }

    @Test
    fun anOptionLeftInTheFieldIsSavedWithoutTappingAdd() {
        show()
        compose.onNodeWithTag("name").performTextInput("Lunch")
        add("Pizza")
        compose.onNodeWithTag("new_option").performTextInput("Sushi")

        compose.onNodeWithTag("save").assertIsEnabled().performClick()
        assertEquals(listOf("Pizza", "Sushi"), saved!!.options)
    }

    @Test
    fun aPastedListGoesStraightIn() {
        show()
        compose.onNodeWithTag("name").performTextInput("Turns")
        compose.onNodeWithTag("new_option").performTextInput("Ana\nLuis\nMarta")
        listOf("Ana", "Luis", "Marta").forEach { compose.onNodeWithText(it).assertExists() }
        compose.onNodeWithTag("new_option").performTextInput("Eva, Hugo")
        compose.onNodeWithTag("save").performClick()
        assertEquals(listOf("Ana", "Luis", "Marta", "Eva", "Hugo"), saved!!.options)
    }

    @Test
    fun anOptionIsChangedInItsPlaceAndKeepsItsChances() {
        show(Wheel("w", "Lunch", listOf("Pizza", "Sushi")), isNew = false)
        repeat(2) { compose.onNodeWithTag("chances_1").performClick() }
        compose.onNodeWithTag("option_1").performClick()
        compose.onNodeWithTag("option_text").performTextReplacement("Ramen")
        compose.onNodeWithTag("option_text").performImeAction()
        compose.onNodeWithText("Ramen").assertExists()
        compose.onNodeWithTag("save").performClick()
        assertEquals(Wheel("w", "Lunch", listOf("Pizza", "Ramen"), chances = mapOf("Ramen" to 3)), saved)

        // Changed again and saved without Done; three taps come back to one chance.
        repeat(1) { compose.onNodeWithTag("chances_1").performClick() }
        compose.onNodeWithTag("option_0").performClick()
        compose.onNodeWithTag("option_text").performTextReplacement("Pasta")
        compose.onNodeWithTag("save").performClick()
        assertEquals(Wheel("w", "Lunch", listOf("Pasta", "Ramen")), saved)
    }

    /** Sideways, with a keyboard's height taken away: the last option is still seen while it is changed. */
    @Test
    @Config(qualifiers = "w891dp-h200dp-land")
    fun theOptionBeingChangedIsSeenInLittleRoom() {
        show(Wheel("w", "Lunch", ('A'..'H').map { "Option $it" }), isNew = false)
        compose.onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag("option_7"))
        compose.onNodeWithTag("option_7").performClick()
        compose.onNodeWithTag("option_text").assertIsDisplayed().assertHeightIsAtLeast(48.dp)
        compose.onNodeWithTag("name").assertDoesNotExist()
    }

    /** The row being changed scrolls away and back: the focus stays where the user is typing by then. */
    @Test
    @Config(qualifiers = "w420dp-h420dp")
    fun theOptionBeingChangedTakesTheFocusOnlyWhenTapped() {
        show(Wheel("w", "Lunch", ('A'..'P').map { "Option $it" }), isNew = false)
        val list = compose.onNode(hasScrollToIndexAction())
        list.performScrollToNode(hasTestTag("option_12"))
        compose.onNodeWithTag("option_12").performClick()
        compose.onNodeWithTag("option_text").assertIsFocused()

        list.performScrollToNode(hasTestTag("new_option"))
        compose.onNodeWithTag("new_option").performClick()
        compose.onNodeWithTag("option_text").assertDoesNotExist()
        list.performScrollToNode(hasTestTag("option_text"))
        compose.onNodeWithTag("option_text").assertIsNotFocused()
    }

    /** A fold or a turn recreates the screen: the field being typed in has the focus again, and only that one. */
    @Test
    fun theOptionBeingChangedKeepsTheFocusWhenThePhoneIsFolded() {
        val fold = FoldTester(compose)
        fold.setContent {
            LilloTheme(WheelLight) {
                EditScreen(Wheel("w", "Lunch", listOf("Pizza", "Sushi")), false, onSave = {
                }, onDelete = {}, onBack = {})
            }
        }
        compose.onNodeWithTag("option_1").performClick()
        compose.onNodeWithTag("option_text").performTextReplacement("Ramen")
        listOf(FoldableSizes.InnerSquare, FoldableSizes.OuterSideways).forEach { size ->
            fold.to(size)
            compose.onNodeWithTag("option_text").assertIsFocused().assertTextContains("Ramen")
        }

        compose.onNodeWithTag("new_option").performClick()
        fold.to(FoldableSizes.Outer)
        compose.onNodeWithTag("option_text").assertIsNotFocused().assertTextContains("Ramen")
    }

    @Test
    fun changingOnlyTheChancesAsksBeforeLeaving() {
        show(Wheel("w", "Lunch", listOf("Pizza", "Sushi")), isNew = false)
        compose.onNodeWithTag("chances_0").performClick()
        compose.onNodeWithTag("back").performClick()
        compose.onNodeWithTag("discard").assertExists()
        assertFalse(left)
    }

    @Test
    fun aNameAndTwoDistinctOptionsAreNeeded() {
        show()
        add("Pizza")
        add("  Pizza ")
        compose.onAllNodesWithText("Pizza").assertCountEquals(1)
        compose.onNodeWithTag("save").assertIsNotEnabled()

        compose.onNodeWithTag("name").performTextInput("Lunch")
        compose.onNodeWithTag("save").assertIsNotEnabled()
        add("Sushi")
        compose.onNodeWithTag("save").assertIsEnabled()

        compose.onNodeWithTag("name").performTextClearance()
        compose.onNodeWithTag("save").assertIsNotEnabled()
    }

    @Test
    fun backWithSomethingTypedAsksBeforeDroppingIt() {
        show()
        compose.onNodeWithTag("new_option").performTextInput("Pizza")
        compose.runOnIdle { back.onBackPressed() }
        compose.onNodeWithTag("discard_cancel").performClick()
        assertFalse(left)
        compose.onNodeWithTag("back").performClick()
        compose.onNodeWithTag("discard").performClick()
        assertTrue(left)
    }

    @Test
    fun backWithNothingTypedLeavesAtOnce() {
        show(Wheel("w", "Lunch", listOf("Pizza", "Sushi")), isNew = false)
        compose.onNodeWithTag("back").performClick()
        assertTrue(left)
    }

    @Test
    fun deletingAsksFirst() {
        show(Wheel("w", "Lunch", listOf("Pizza", "Sushi")), isNew = false)
        val cancel = ApplicationProvider.getApplicationContext<Application>().getString(CoreR.string.lillo_cancel)

        compose.onNodeWithTag("delete").performClick()
        compose.onNodeWithText(cancel).performClick()
        assertFalse(deleted)

        compose.onNodeWithTag("delete").performClick()
        compose.onNodeWithTag("delete_confirm").performClick()
        assertTrue(deleted)
    }
}
