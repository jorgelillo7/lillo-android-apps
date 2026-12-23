package com.jorgelillo.christmascountdown.ui

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performScrollTo
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.christmascountdown.TestChristmasCountdownApplication
import com.jorgelillo.christmascountdown.ui.about.AboutSheet
import com.jorgelillo.christmascountdown.ui.theme.ChristmasDark
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.lookName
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

    private fun app(name: String, dark: Boolean, scrollTo: String? = null) = compose.captureLightDark(
        name,
        dark,
        { isDark, screen -> LilloTheme(if (isDark) ChristmasDark else ChristmasLight) { screen() } },
        beforeCapture = {
            // The stored settings arrive from disk: the card shows once they say nobody answered it.
            waitUntil(10_000) {
                mainClock.advanceTimeByFrame()
                onAllNodesWithTag("reminders_no").fetchSemanticsNodes().isNotEmpty()
            }
            // Down to the hours, minutes and seconds, which start below the fold.
            if (scrollTo != null) {
                mainClock.autoAdvance = true
                onNodeWithText(scrollTo).performScrollTo()
                mainClock.autoAdvance = false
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

    /** Sideways everything of the countdown is on screen: number, clock, mode and date. */
    @Test
    @Config(qualifiers = "+land")
    fun appLandscapeLight() {
        app("app_landscape", dark = false)
        compose.onNodeWithText("Sec", ignoreCase = true).assertIsDisplayed()
        compose.onNodeWithTag("about").assertIsDisplayed()
    }

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun appLandscapeLargestFont() = app("app_landscape_large_font", dark = true)

    /** A small phone sideways with the largest text: the least room there is. */
    @Test
    @Config(qualifiers = "w640dp-h360dp-land-xhdpi", fontScale = 2f)
    fun appSmallLandscapeLargestFont() = app("app_small_landscape_large_font", dark = false, scrollTo = "HOURS")

    @Test
    @Config(qualifiers = "+es-w640dp-h360dp-land-xhdpi", fontScale = 2f)
    fun appSmallLandscapeLargestFontSpanish() =
        app("app_small_landscape_large_font_es", dark = true, scrollTo = "HORAS")

    @Test
    fun aboutWithReminders() = about("about", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun aboutWithRemindersLandscape() = about("about_landscape", dark = true)

    private fun about(name: String, dark: Boolean) = compose.captureScreenWithSheet(lookName(name, dark)) {
        LilloTheme(if (dark) ChristmasDark else ChristmasLight) {
            AboutSheet(remindersOn = false, onReminders = {}, onDismiss = {})
        }
    }

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun appOnASquareInnerScreen() = app("app_fold_square", dark = true)

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER)
    fun appOnAFoldsOuterScreen() = app("app_fold_outer", dark = true)

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun appOnAFoldsOuterScreenSideways() = app("app_fold_outer_land", dark = true)
}
