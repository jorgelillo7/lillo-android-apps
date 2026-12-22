package com.jorgelillo.christmascountdown

import android.os.Looper
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import java.time.Duration
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The advent tab open while the day changes. */
@RunWith(AndroidJUnit4::class)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class AdventAtMidnightTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun waitForDoor(description: Int, door: Int) {
        val label = compose.activity.getString(description, door)
        compose.waitUntil(10_000) {
            // Two clocks: Compose's frames, and the main thread's, where the countdown ticks.
            shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(1))
            compose.mainClock.advanceTimeBy(1_000)
            compose.onAllNodesWithContentDescription(label).fetchSemanticsNodes().isNotEmpty()
        }
    }

    @Test
    fun theNewDoorOpensAtMidnightWithTheAppOnScreen() {
        compose.mainClock.autoAdvance = false
        compose.mainClock.advanceTimeBy(1_000)
        compose.onNodeWithTag("tab_advent").performClick()
        waitForDoor(R.string.advent_door_openable, 1)
        waitForDoor(R.string.advent_door_locked, 2)

        val app = compose.activity.application as TestChristmasCountdownApplication
        app.clock = app.clock.toLocalDate().plusDays(1).atStartOfDay(app.clock.zone)

        waitForDoor(R.string.advent_door_openable, 2)
    }
}
