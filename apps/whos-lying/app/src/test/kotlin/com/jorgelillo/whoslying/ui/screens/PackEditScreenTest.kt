package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTextClearance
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
    private var deletions = 0
    private var saved: WordPack? = null
    private var left = false

    private fun show() = compose.setContent {
        back = LocalOnBackPressedDispatcherOwner.current!!.onBackPressedDispatcher
        LilloTheme(NeonLight) {
            PackEditScreen(
                WordPack("c", "Class 3B", "🏫", listOf(Entry("Desk"), Entry("Chalk"), Entry("Bell")), custom = true),
                isNew = false,
                onSave = { saved = it },
                onDelete = { deletions++ },
                onBack = { left = true }
            )
        }
    }

    @Test
    fun deletingAPackAsksFirst() {
        show()
        compose.onNodeWithTag("delete_pack").performClick()
        compose.onNodeWithTag("delete_pack_confirm_cancel").performClick()
        assertEquals(0, deletions)
        compose.onNodeWithTag("delete_pack").performClick()
        compose.onNodeWithTag("delete_pack_confirm").performClick()
        assertEquals(1, deletions)
    }

    @Test
    fun aDoubleTapOnDeleteDeletesOnce() {
        show()
        compose.onNodeWithTag("delete_pack").performClick()
        compose.waitForIdle()
        // Both taps land before the dialog has gone.
        compose.mainClock.autoAdvance = false
        repeat(2) { compose.onNodeWithTag("delete_pack_confirm").performSemanticsAction(SemanticsActions.OnClick) }
        compose.mainClock.autoAdvance = true
        compose.waitForIdle()
        assertEquals(1, deletions)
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
    fun aPackKeepsTheEmojiItsOwnerTypes() {
        show()
        compose.onNodeWithTag("pack_emoji").performTextInput("👩🏽‍🏫")
        compose.onNodeWithTag("save_pack").performClick()
        assertEquals("👩🏽‍🏫", saved!!.emoji)
        compose.onNodeWithTag("pack_emoji").performTextClearance()
        compose.onNodeWithTag("save_pack").performClick()
        assertEquals("📝", saved!!.emoji, "none picked")
    }

    @Test
    fun theEmojiFieldHoldsOneWholeCharacter() {
        assertEquals("🎉", newestCharacter("🏫🎉", before = "🏫"))
        assertEquals("🎉", newestCharacter("🎉🏫", before = "🏫"))
        assertEquals("A", newestCharacter("🏫abc", before = "🏫"))
        assertEquals("", newestCharacter("", before = "🏫"))
        // Over the old one, or beside it, when one starts like the other.
        assertEquals("👩🏽‍🏫", newestCharacter("👩🏽‍🏫", before = "👩"))
        assertEquals("👩", newestCharacter("👩", before = "👩🏽‍🏫"))
        assertEquals("👩🏽‍🏫", newestCharacter("👩👩🏽‍🏫", before = "👩"))
        assertEquals("👩", newestCharacter("👩👩", before = "👩"))
        // Longer than a link carries: England's flag is 14 units, a run of combining marks is not an emoji.
        assertEquals("🏫", newestCharacter("🏫e" + "\u0301".repeat(20), before = "🏫"))
    }

    @Test
    fun aCutNameKeepsWholeEmoji() {
        assertEquals("Ana", "Ana".capped(20))
        assertEquals("a".repeat(20), "a".repeat(25).capped(20))
        assertEquals("a".repeat(19), ("a".repeat(19) + "🏫").capped(20))
    }
}
