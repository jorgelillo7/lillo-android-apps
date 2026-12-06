package com.jorgelillo.whoslying

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.lifecycle.ViewModelProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.tapTag
import com.jorgelillo.whoslying.ui.GameViewModel
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The welcome note on first launch, through the real MainActivity: when "don't show again" is kept. */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class WelcomeNoteFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun tap(tag: String) = compose.tapTag(tag, TIMEOUT)

    private fun viewModel(): GameViewModel {
        val activity = compose.activity
        val factory = GameViewModel.factory((activity.application as WhosLyingApplication).repository, "en")
        return ViewModelProvider(activity, factory)["game-en", GameViewModel::class.java]
    }

    private fun noteShown() = compose.onAllNodes(hasTestTag("welcome_ok")).fetchSemanticsNodes().isNotEmpty()

    /**
     * The checkbox starts ticked, so closing the note with Ok keeps it closed on every later start:
     * a note shown on every launch would only teach the group to dismiss it unread.
     */
    @Test
    fun theWelcomeNoteIsRememberedWhenClosedWithTheBoxTickedByDefault() {
        compose.waitUntil(TIMEOUT) { noteShown() }
        assertFalse(viewModel().saved.value?.welcomeSeen ?: true, "not seen before it is closed")
        tap("welcome_ok")
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.welcomeSeen == true }
        assertFalse(noteShown())
    }

    /** Unticking the box closes the note for now only: it is not marked seen, so a later start shows it again. */
    @Test
    fun theWelcomeNoteIsNotMarkedSeenWhenTheBoxIsUntickedBeforeClosing() {
        compose.waitUntil(TIMEOUT) { noteShown() }
        tap("welcome_dont_show")
        tap("welcome_ok")
        compose.waitUntil(TIMEOUT) { !noteShown() && playShown() }
        assertEquals(false, viewModel().saved.value?.welcomeSeen)
        compose.waitForIdle()
        assertEquals(false, viewModel().saved.value?.welcomeSeen)
    }

    private fun playShown() = compose.onAllNodes(hasTestTag("play")).fetchSemanticsNodes().isNotEmpty()

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
