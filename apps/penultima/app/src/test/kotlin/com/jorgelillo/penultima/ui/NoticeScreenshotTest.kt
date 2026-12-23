package com.jorgelillo.penultima.ui

import androidx.compose.ui.test.junit4.createComposeRule
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.captureScreenshot
import com.jorgelillo.penultima.Notice
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** The app's own two screens, in its one look. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class NoticeScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private fun shot(name: String, notice: Notice, store: Boolean = false) = compose.captureScreenshot(name) {
        LilloTheme(PenultimaStyle) { NoticeScreen(notice, onTryAgain = {}, onGetChrome = if (store) ({}) else null) }
    }

    @Test fun offline() = shot("notice_offline", Notice.Offline)

    @Test
    @Config(qualifiers = "+land")
    fun offlineLandscape() = shot("notice_offline_landscape", Notice.Offline)

    @Test fun noBrowser() = shot("notice_no_browser", Notice.NoBrowser, store = true)

    @Test
    @Config(qualifiers = "+land")
    fun noBrowserLandscape() = shot("notice_no_browser_landscape", Notice.NoBrowser, store = true)

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun noBrowserSpanishLargestFont() = shot("notice_no_browser_es_large_font", Notice.NoBrowser, store = true)
}
