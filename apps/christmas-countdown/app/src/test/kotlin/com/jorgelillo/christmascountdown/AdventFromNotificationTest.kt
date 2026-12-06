package com.jorgelillo.christmascountdown

import android.content.Intent
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.christmascountdown.reminders.SeasonNotifications
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A tap on an advent reminder opens the app on the advent tab. One test per class: the app's
 * DataStore file can only be open once per process.
 */
@RunWith(AndroidJUnit4::class)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class AdventFromNotificationTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    @Test
    fun anAdventReminderOpensTheAdventTab() {
        val app = ApplicationProvider.getApplicationContext<ChristmasCountdownApplication>()
        val intent = Intent(app, MainActivity::class.java).putExtra(SeasonNotifications.EXTRA_OPEN_ADVENT, true)
        ActivityScenario.launch<MainActivity>(intent).use {
            // Snow and the ticking clock never let the screen go idle: time moves only when a step says so.
            compose.mainClock.autoAdvance = false
            val title = app.getString(R.string.advent_title)
            compose.waitUntil(TIMEOUT) {
                compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)
                compose.onAllNodesWithText(title).fetchSemanticsNodes().isNotEmpty()
            }
            compose.onAllNodesWithText(title).onFirst().assertIsDisplayed()
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L
        const val FRAME_STEP_MILLIS = 1_000L
    }
}
