package com.jorgelillo.decisionwheel

import android.content.Intent
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.decisionwheel.data.Shortcuts
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A launcher shortcut opens its wheel ready to spin; one to a wheel deleted since stays on the
 * home. One test per class: the app's DataStore file can only be open once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class ShortcutFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private fun launch(wheelId: String): ActivityScenario<MainActivity> = ActivityScenario.launch(
        Intent(ApplicationProvider.getApplicationContext(), MainActivity::class.java)
            .putExtra(Shortcuts.EXTRA_WHEEL_ID, wheelId)
    )

    @Test
    fun aShortcutOpensItsWheelAndOneToADeletedWheelStaysHome() {
        launch("preset-dinner").use {
            compose.waitUntilExactlyOneExists(hasTestTag("spin"), TIMEOUT)
        }
        launch("deleted-wheel").use {
            compose.waitUntilExactlyOneExists(hasTestTag("wheel_preset-dinner"), TIMEOUT)
            compose.onNodeWithTag("spin").assertDoesNotExist()
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
