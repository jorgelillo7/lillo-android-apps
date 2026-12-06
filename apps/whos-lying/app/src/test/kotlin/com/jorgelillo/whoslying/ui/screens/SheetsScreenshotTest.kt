package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.compose.runtime.Composable
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.lookName
import com.jorgelillo.whoslying.ui.theme.NeonDark
import com.jorgelillo.whoslying.ui.theme.NeonLight
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** The sheets over the home screen: settings, the rules, the modes guide and a word report. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class SheetsScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private fun sheet(
        name: String,
        dark: Boolean = true,
        beforeCapture: () -> Unit = {
        },
        content: @Composable () -> Unit
    ) = compose.captureScreenWithSheet(lookName(name, dark), { beforeCapture() }) {
        LilloTheme(if (dark) NeonDark else NeonLight) { content() }
    }

    @Test
    fun settings() = sheet("sheet_settings") { SettingsSheet({}, {}, {}, {}) }

    @Test
    fun settingsLight() = sheet("sheet_settings", dark = false) { SettingsSheet({}, {}, {}, {}) }

    @Test
    fun howToPlay() = sheet("sheet_how_to") { HowToSheet {} }

    @Test
    fun modes() = sheet("sheet_modes") { ModesSheet {} }

    @Test
    fun reportWithAReasonChosen() = sheet("sheet_report", beforeCapture = {
        compose.onNodeWithTag("reason_1").performClick()
    }) { ReportSheet("Beach", "Pool", "places", "en", {}) }
}
