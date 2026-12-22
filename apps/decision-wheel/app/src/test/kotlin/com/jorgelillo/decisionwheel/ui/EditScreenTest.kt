package com.jorgelillo.decisionwheel.ui

import android.app.Application
import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextClearance
import androidx.compose.ui.test.performTextInput
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.designsystem.R as CoreR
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
