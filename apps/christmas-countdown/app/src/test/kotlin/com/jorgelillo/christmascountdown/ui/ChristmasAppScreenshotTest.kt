package com.jorgelillo.christmascountdown.ui

import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.christmascountdown.TestChristmasCountdownApplication
import com.jorgelillo.christmascountdown.ui.theme.ChristmasDark
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.captureLightDark
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** The whole app as people see it: the title bar, the tabs, the snow and the first run's reminder card. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = TestChristmasCountdownApplication::class)
class ChristmasAppScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private fun app(name: String, dark: Boolean) = compose.captureLightDark(
        name,
        dark,
        { isDark, screen -> LilloTheme(if (isDark) ChristmasDark else ChristmasLight) { screen() } },
        beforeCapture = {
            // The stored settings arrive from disk: the card shows once they say nobody answered it.
            waitUntil(10_000) {
                mainClock.advanceTimeByFrame()
                onAllNodesWithTag("reminders_no").fetchSemanticsNodes().isNotEmpty()
            }
            mainClock.advanceTimeByFrame()
        }
    ) { ChristmasApp(ApplicationProvider.getApplicationContext<TestChristmasCountdownApplication>()) }

    @Test
    fun appPortrait() = app("app", dark = true)

    @Test
    fun appPortraitLight() = app("app", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun appLandscape() = app("app_landscape", dark = true)
}
