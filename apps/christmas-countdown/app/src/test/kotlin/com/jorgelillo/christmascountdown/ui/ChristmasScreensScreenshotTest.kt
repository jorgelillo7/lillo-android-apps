package com.jorgelillo.christmascountdown.ui

import android.app.Application
import androidx.compose.runtime.Composable
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.AdventCalendar
import com.jorgelillo.christmascountdown.domain.AdventDoor
import com.jorgelillo.christmascountdown.domain.AdventPlan
import com.jorgelillo.christmascountdown.domain.ChristmasCountdown
import com.jorgelillo.christmascountdown.ui.advent.AdventScreen
import com.jorgelillo.christmascountdown.ui.advent.AdventUiState
import com.jorgelillo.christmascountdown.ui.countdown.CountdownScreen
import com.jorgelillo.christmascountdown.ui.countdown.CountdownUiState
import com.jorgelillo.christmascountdown.ui.theme.ChristmasDark
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.lookName
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Fixed dates, so the countdown and the calendar look the same every day the tests run. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: the app's own onCreate (channels, WorkManager) has no place in a screenshot.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class ChristmasScreensScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private val october = ZonedDateTime.of(2026, 10, 21, 18, 30, 0, 0, ZoneId.of("Europe/Madrid"))
    private val december18 = LocalDate.of(2026, 12, 18)

    private fun shot(name: String, dark: Boolean, content: @Composable () -> Unit) =
        compose.captureLightDark(name, dark, { isDark, screen ->
            LilloTheme(if (isDark) ChristmasDark else ChristmasLight) { GradientBackground { screen() } }
        }, content = content)

    private fun countdown(name: String, dark: Boolean = true, sleeps: Boolean = false) = shot(name, dark) {
        CountdownScreen(
            CountdownUiState(ChristmasCountdown.stateAt(october), sleepsMode = sleeps),
            onSleepsModeChange = {}
        )
    }

    private val christmasDay = ZonedDateTime.of(2026, 12, 25, 9, 0, 0, 0, ZoneId.of("Europe/Madrid"))

    private fun christmasDay(name: String, dark: Boolean = true) = shot(name, dark) {
        CountdownScreen(CountdownUiState(ChristmasCountdown.stateAt(christmasDay)), onSleepsModeChange = {})
    }

    @Composable
    private fun Advent(today: LocalDate = december18, opened: Int = 14) {
        val state = AdventUiState(
            unlockedDoors = AdventCalendar.unlockedDoors(today),
            doorOrder = AdventCalendar.doorOrder(2026),
            plan = AdventPlan.forYear(2026),
            openedDoors = (1..opened).toSet()
        )
        AdventScreen(state, canOpen = { it <= today.dayOfMonth }, onOpen = {})
    }

    private fun advent(name: String, dark: Boolean = true) = shot(name, dark) { Advent() }

    /** The dialog of the last open door whose content is [behind], over the calendar. */
    private fun door(name: String, dark: Boolean, behind: (AdventDoor) -> Boolean) {
        val door = AdventPlan.forYear(2026).filter { (day, content) -> day <= 23 && behind(content) }.keys.max()
        val label = ApplicationProvider.getApplicationContext<Application>()
            .getString(R.string.advent_door_opened, door)
        compose.captureScreenWithSheet(lookName(name, dark), {
            onNodeWithContentDescription(label).performScrollTo().performClick()
        }) {
            LilloTheme(if (dark) ChristmasDark else ChristmasLight) {
                GradientBackground { Advent(LocalDate.of(2026, 12, 23), opened = 23) }
            }
        }
    }

    @Test
    fun activityDoorPortraitLight() = door("door_activity", dark = false) { it is AdventDoor.Activity }

    @Test
    fun songDoorPortrait() = door("door_song", dark = true) { it is AdventDoor.Song }

    @Test
    @Config(qualifiers = "+land")
    fun songDoorLandscapeLight() = door("door_song_landscape", dark = false) { it is AdventDoor.Song }

    @Test
    fun countdownPortrait() = countdown("countdown")

    @Test
    fun countdownPortraitLight() = countdown("countdown", dark = false)

    @Test
    fun sleepsPortrait() = countdown("sleeps", sleeps = true)

    @Test
    fun sleepsPortraitLight() = countdown("sleeps", dark = false, sleeps = true)

    @Test
    @Config(qualifiers = "+land")
    fun countdownLandscape() = countdown("countdown_landscape")

    @Test
    @Config(qualifiers = "+land")
    fun countdownLandscapeLight() = countdown("countdown_landscape", dark = false)

    // The countdown is the screen people open the app for: it must still read with the largest text.
    @Test
    @Config(fontScale = 2f)
    fun countdownLargestFont() = countdown("countdown_large_font", dark = false)

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun countdownLandscapeLargestFont() = countdown("countdown_landscape_large_font", dark = false)

    @Test
    fun christmasDayPortrait() = christmasDay("christmas_day")

    @Test
    @Config(qualifiers = "+land")
    fun christmasDayLandscapeLight() = christmasDay("christmas_day_landscape", dark = false)

    @Test
    fun adventPortrait() = advent("advent")

    @Test
    fun adventPortraitLight() = advent("advent", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun adventLandscape() = advent("advent_landscape")

    @Test
    @Config(qualifiers = "+land")
    fun adventLandscapeLight() = advent("advent_landscape", dark = false)
}
