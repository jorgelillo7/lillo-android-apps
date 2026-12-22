package com.jorgelillo.christmascountdown

import android.media.AudioManager
import android.os.Looper
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The carols left on, and the app opened again while something else plays. */
@RunWith(AndroidJUnit4::class)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class CarolsButtonTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app = ApplicationProvider.getApplicationContext<TestChristmasCountdownApplication>()
    private val audio = shadowOf(app.getSystemService(AudioManager::class.java))

    private fun waitForButton(description: Int) = compose.waitUntil(10_000) {
        compose.mainClock.advanceTimeBy(1_000)
        compose.onAllNodesWithContentDescription(app.getString(description)).fetchSemanticsNodes().isNotEmpty()
    }

    private fun tap(description: Int) {
        waitForButton(description)
        compose.onNodeWithContentDescription(app.getString(description)).performClick()
        compose.mainClock.advanceTimeBy(1_000)
    }

    private fun carolsLeftOn() {
        runBlocking { app.settings.setMusicEnabled(true) }
        compose.mainClock.autoAdvance = false
    }

    @Test
    fun openedOverOtherMusicOneTapStartsTheCarolsAndTurningThePhoneKeepsThem() {
        carolsLeftOn()
        audio.setIsMusicActive(true)
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            waitForButton(R.string.action_music_on)
            repeat(5) { compose.mainClock.advanceTimeBy(1_000) }
            assertFalse(app.musicPlayer.isOn.value, "the other music goes on")

            tap(R.string.action_music_on)
            waitForButton(R.string.action_music_off)

            scenario.recreate()
            waitForButton(R.string.action_music_off)
            assertTrue(app.musicPlayer.isOn.value)

            // Another player takes over, then one tap brings them back.
            scenario.onActivity {
                audio.lastAudioFocusRequest.listener.onAudioFocusChange(AudioManager.AUDIOFOCUS_LOSS)
            }
            tap(R.string.action_music_on)
            waitForButton(R.string.action_music_off)

            tap(R.string.action_music_off)
            assertFalse(app.musicPlayer.isOn.value)
            compose.waitUntil(10_000) {
                // The setting is written through the main thread.
                shadowOf(Looper.getMainLooper()).idle()
                runBlocking { !app.settings.musicEnabled.first() }
            }
        }
    }

    @Test
    fun openedInSilenceTheCarolsStartAndLeavingTheAppStopsThem() {
        carolsLeftOn()
        ActivityScenario.launch(MainActivity::class.java).use { waitForButton(R.string.action_music_off) }
        assertFalse(app.musicPlayer.isOn.value)
    }
}
