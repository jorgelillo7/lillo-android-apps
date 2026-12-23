package com.jorgelillo.stadiumevents.ui

import android.app.Application
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.platform.UriHandler
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertTextContains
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
import kotlin.test.assertTrue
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

    private var retried = 0
    private val shared = mutableListOf<String>()
    private val opened = mutableListOf<String>()

    private fun show(state: JaleoUiState, remindersOff: Boolean = false, onTurnOn: () -> Unit = {}) =
        compose.setContent {
            val browser = object : UriHandler {
                override fun openUri(uri: String) {
                    opened += uri
                }
            }
            CompositionLocalProvider(LocalUriHandler provides browser) {
                Screen(state, remindersOff, onTurnOn)
            }
        }

    @Composable
    private fun Screen(state: JaleoUiState, remindersOff: Boolean, onTurnOn: () -> Unit) =
        LilloTheme(JaleoLight, JaleoDark) {
            JaleoScreen(
                state,
                LightPalette,
                onAbout = {},
                onRetry = { retried++ },
                onShare = { shared += it },
                remindersOff = remindersOff,
                onTurnOnReminders = onTurnOn
            )
        }

    /** A quiet day from an old copy says when it was checked and checks again at a tap; a fresh one is flat. */
    @Test
    fun aQuietDayFromAnOldCopySaysWhenItWasChecked() {
        show(state(calmDay).copy(stale = true))
        compose.onNodeWithTag("stale").assertTextContains("Last checked on", substring = true)
        compose.onNodeWithText("PROBABLY not").assertExists()
        compose.onNodeWithText("NO, a quiet day").assertDoesNotExist()
        compose.onNodeWithTag("check_again").performScrollTo().performClick()
        assertEquals(1, retried)
    }

    @Test
    fun aBusyDayFromAnOldCopyIsStillBusy() {
        show(state().copy(stale = true))
        compose.onNodeWithTag("stale").assertDoesNotExist()
    }

    @Test
    fun aTapOnAnUpcomingDayOffersToTellSomeone() {
        show(state())
        val day = state().upcoming.first()
        compose.onNodeWithTag("upcoming_${day.event.id}").performScrollTo().performClick()
        compose.onNodeWithTag("official_page").assertDoesNotExist()
        compose.onNodeWithTag("share_event").performClick()
        assertTrue("Atlético – Betis" in shared.single(), shared.single())
        compose.onNodeWithTag("share_event").assertDoesNotExist()
    }

    @Test
    fun anUpcomingDayWithAnOfficialPageOpensIt() {
        val page = "https://www.riyadhairmetropolitano.com/eventos/betis"
        val state = state()
        val first = state.upcoming.first()
        show(state.copy(upcoming = listOf(first.copy(event = first.event.copy(url = page)))))
        compose.onNodeWithTag("upcoming_${first.event.id}").performScrollTo().performClick()
        compose.onNodeWithTag("official_page").performClick()
        assertEquals(listOf(page), opened)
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
