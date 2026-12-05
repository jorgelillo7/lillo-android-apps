package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.ui.setup.NewTournamentScreen
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Setting up a tournament: the players' list and what Start hands over. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class NewTournamentScreenTest {
    @get:Rule
    val compose = createComposeRule()

    @Test
    fun aPastedListAddsEveryoneOnceAndStartCreatesTheTournament() {
        var created: Tournament? = null
        compose.setContent {
            LilloTheme(ArenaDark) {
                NewTournamentScreen(Library(), newId = { "t1" }, onCreate = { created = it }, onBack = {})
            }
        }
        compose.onNodeWithTag("player").performTextInput("Ann, Bob;Cat, ann")
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithText("ann is already in", useUnmergedTree = true).assertExists()

        compose.onNodeWithTag("start").performClick()
        assertEquals(listOf("Ann", "Bob", "Cat"), created?.players?.map { it.name })
        assertEquals("t1", created?.id)
    }
}
