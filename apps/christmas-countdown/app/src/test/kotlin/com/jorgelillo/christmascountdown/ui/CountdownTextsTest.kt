package com.jorgelillo.christmascountdown.ui

import android.app.Application
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.christmascountdown.domain.ChristmasCountdown
import com.jorgelillo.christmascountdown.ui.countdown.CountdownScreen
import com.jorgelillo.christmascountdown.ui.countdown.CountdownUiState
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import java.time.ZoneId
import java.time.ZonedDateTime
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** What the countdown says in its last days, on screen and to a screen reader. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class CountdownTextsTest {
    @get:Rule
    val compose = createComposeRule()

    private fun december(day: Int, sleeps: Boolean = false) = compose.setContent {
        val now = ZonedDateTime.of(2026, 12, day, 10, 0, 0, 0, ZoneId.of("Europe/Madrid"))
        LilloTheme(ChristmasLight) {
            CountdownScreen(CountdownUiState(ChristmasCountdown.stateAt(now), sleeps), onSleepsModeChange = {})
        }
    }

    @Test
    fun theLastWholeDayIsOneDay() {
        december(23)
        compose.onNodeWithText("Day").assertIsDisplayed()
        compose.onNodeWithText("Days").assertDoesNotExist()
    }

    @Test
    @Config(qualifiers = "es")
    fun theLastWholeDayIsOneDayInSpanish() {
        december(23)
        compose.onNodeWithText("Día").assertIsDisplayed()
    }

    @Test
    fun theMoonsAreNotReadOneByOne() {
        december(11, sleeps = true)
        compose.onNodeWithText("14").assertIsDisplayed()
        compose.onNodeWithText("🌙", substring = true).assertDoesNotExist()
    }
}
