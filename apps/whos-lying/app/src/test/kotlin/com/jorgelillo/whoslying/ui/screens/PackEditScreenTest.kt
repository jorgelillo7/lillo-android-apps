package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.whoslying.domain.Entry
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.theme.NeonLight
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The pack editor never loses a group's words on a single tap or swipe, and keeps to what can be shared. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class PackEditScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private lateinit var back: OnBackPressedDispatcher
    private var deleted = false
    private var left = false

    private fun show() = compose.setContent {
        back = LocalOnBackPressedDispatcherOwner.current!!.onBackPressedDispatcher
        LilloTheme(NeonLight) {
            PackEditScreen(
                WordPack("c", "Class 3B", "🏫", listOf(Entry("Desk"), Entry("Chalk"), Entry("Bell")), custom = true),
                isNew = false,
                onSave = {},
                onDelete = { deleted = true },
                onBack = { left = true }
            )
        }
    }

    @Test
    fun deletingAPackAsksFirst() {
        show()
        compose.onNodeWithTag("delete_pack").performClick()
        compose.onNodeWithTag("delete_pack_confirm_cancel").performClick()
        assertFalse(deleted)
        compose.onNodeWithTag("delete_pack").performClick()
        compose.onNodeWithTag("delete_pack_confirm").performClick()
        assertTrue(deleted)
    }

    @Test
    fun backWithWordsTypedAsksBeforeDroppingThem() {
        show()
        compose.onNodeWithTag("pack_words").performTextInput("Window\n")
        compose.runOnIdle { back.onBackPressed() }
        compose.onNodeWithTag("discard_cancel").performClick()
        assertFalse(left)
        compose.runOnIdle { back.onBackPressed() }
        compose.onNodeWithTag("discard").performClick()
        assertTrue(left)
    }

    @Test
    fun aNameStopsAtTheLongestALinkTakesAndALongWordIsPointedOut() {
        show()
        compose.onNodeWithTag("pack_name").performTextReplacement("n".repeat(39) + "🏫")
        compose.onNodeWithTag("pack_name").assertTextContains("n".repeat(39))
        compose.onNodeWithTag("pack_words").performTextReplacement("Desk\nChalk\n" + "x".repeat(61))
        compose.onNodeWithTag("pack_help")
            .assertTextEquals("1 word or similar word is over 60 characters: this pack can't be shared.")
    }

    @Test
    fun aCutNameKeepsWholeEmoji() {
        assertEquals("Ana", "Ana".capped(20))
        assertEquals("a".repeat(20), "a".repeat(25).capped(20))
        assertEquals("a".repeat(19), ("a".repeat(19) + "🏫").capped(20))
    }
}
