package com.jorgelillo.stadiumevents.ui

import android.app.Application
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.stadiumevents.SampleFeed
import com.jorgelillo.stadiumevents.domain.AppState
import com.jorgelillo.stadiumevents.ui.theme.JaleoDark
import com.jorgelillo.stadiumevents.ui.theme.JaleoLight
import com.jorgelillo.stadiumevents.ui.theme.LightPalette
import java.time.LocalDate
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** What the screen does with the reminders off and while "Try again" is downloading. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class JaleoScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private val today = LocalDate.of(2026, 11, 24)
    private val calmDay = today.plusDays(3)

    private fun state(day: LocalDate = today, fetched: Boolean = true) =
        JaleoUiState.from(AppState(SampleFeed.feed(today), fetchedAt = if (fetched) 1L else null), day)

    private fun show(state: JaleoUiState, remindersOff: Boolean = false, onTurnOn: () -> Unit = {}) =
        compose.setContent {
            LilloTheme(JaleoLight, JaleoDark) {
                JaleoScreen(
                    state,
                    LightPalette,
                    onAbout = {},
                    onRetry = {},
                    remindersOff = remindersOff,
                    onTurnOnReminders = onTurnOn
                )
            }
        }

    @Test
    fun withTheRemindersOffTheCalmDaySaysSoAndOpensTheSettings() {
        var opened = 0
        show(state(calmDay), remindersOff = true, onTurnOn = { opened++ })
        compose.onNodeWithText("Reminders are off: we can't let you know the evening before").assertExists()
        compose.onNodeWithText("We'll let you know the evening before if there is").assertDoesNotExist()
        compose.onNodeWithTag("reminders_on").performScrollTo().performClick()
        assertEquals(1, opened)
    }

    @Test
    fun withTheRemindersOnTheCalmDayPromisesTheReminder() {
        show(state(calmDay))
        compose.onNodeWithText("We'll let you know the evening before if there is").assertExists()
        compose.onNodeWithTag("reminders_on").assertDoesNotExist()
    }

    @Test
    fun tryAgainWithACopyIsDisabledAndSaysItIsLookingWhileItDownloads() {
        show(state().copy(offline = true, refreshing = true))
        compose.onNodeWithTag("retry").performScrollTo().assertIsNotEnabled()
        compose.onNodeWithText("Looking for events…").assertExists()
        compose.onNodeWithText("No connection: we'll try again later").assertDoesNotExist()
    }

    @Test
    fun tryAgainOnTheFirstOpenIsDisabledAndSaysItIsLookingWhileItDownloads() {
        show(state(fetched = false).copy(offline = true, refreshing = true))
        compose.onNodeWithTag("retry").assertIsNotEnabled()
        compose.onNodeWithText("Looking for events…").assertExists()
    }

    @Test
    fun offlineAndIdleTryAgainIsThere() {
        show(state().copy(offline = true))
        compose.onNodeWithTag("retry").performScrollTo().assertIsEnabled()
        compose.onNodeWithText("No connection: we'll try again later").assertExists()
    }
}
