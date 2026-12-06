package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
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
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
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

    private fun setup(onCreate: (Tournament) -> Unit) = compose.setContent {
        LilloTheme(ArenaDark) { NewTournamentScreen(Library(), newId = { "t1" }, onCreate = onCreate, onBack = {}) }
    }

    /** A pasted list past the limit adds who fits and says how many were left out. */
    @Test
    fun aPastedListPastSixtyFourSaysHowManyWereLeftOut() {
        var created: Tournament? = null
        setup { created = it }
        // The field takes 200 characters at a time: two pastes.
        compose.onNodeWithTag("player").performTextInput((1..40).joinToString(",") { "P$it" })
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithTag("player").performTextInput((41..66).joinToString(",") { "P$it" })
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithText("2 left out: a tournament takes up to 64 players", useUnmergedTree = true).assertExists()
        compose.onNodeWithTag("start").performClick()
        assertEquals(64, created?.players?.size)
    }

    /**
     * Rounds and top cut set for eight players, then four removed: the screen shows what Start
     * creates, the rounds a field of four can play and no cut (a top 4 of four cuts nobody).
     */
    @Test
    fun theRoundsAndCutShownFitTheFieldAsItIsNow() {
        var created: Tournament? = null
        setup { created = it }
        compose.onNodeWithTag("player").performTextInput((1..8).joinToString(",") { "P$it" })
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithTag("format_1").performClick()
        compose.onNodeWithTag("rounds_more").performClick()
        compose.onNodeWithTag("rounds_more").performClick()
        compose.onNodeWithTag("rounds").assertTextEquals("5")
        compose.onNodeWithTag("cut_2").performClick()
        (5..8).forEach {
            compose.onNode(hasScrollToIndexAction()).performScrollToNode(hasContentDescription("Remove P$it"))
            compose.onNodeWithContentDescription("Remove P$it").performClick()
        }
        compose.onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag("rounds"))
        compose.onNodeWithTag("rounds").assertTextEquals("3")
        compose.onNodeWithTag("cut_0").assertIsSelected()
        compose.onNodeWithTag("rounds_more").performClick()
        compose.onNodeWithTag("rounds").assertTextEquals("3")
        compose.onNodeWithTag("start").performClick()
        assertEquals(3, created?.swissRounds)
        assertEquals(0, created?.topCut)
    }
}
