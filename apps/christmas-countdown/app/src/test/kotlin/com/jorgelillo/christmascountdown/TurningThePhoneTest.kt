package com.jorgelillo.christmascountdown

import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

/** The activity recreated in the other layout, bars or rail, keeps what was open. */
@RunWith(AndroidJUnit4::class)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class TurningThePhoneTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private fun advanceUntilShown(tag: String) = compose.advanceUntilShown(tag, 10_000, 500)

    @Test
    fun anOpenDoorIsStillOpenOnceThePhoneIsTurned() {
        val app = ApplicationProvider.getApplicationContext<TestChristmasCountdownApplication>()
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            compose.mainClock.autoAdvance = false
            advanceUntilShown("tab_advent")
            compose.onNodeWithTag("tab_advent").performClick()
            val door = app.getString(R.string.advent_door_openable, 1)
            compose.waitUntil(10_000) {
                compose.mainClock.advanceTimeBy(500)
                compose.onAllNodesWithContentDescription(door).fetchSemanticsNodes().isNotEmpty()
            }
            compose.onNodeWithContentDescription(door).performClick()
            advanceUntilShown("advent_done")

            for (side in listOf("+land", "+port")) {
                RuntimeEnvironment.setQualifiers(side)
                scenario.recreate()
                advanceUntilShown("advent_done")
            }
        }
    }
}
