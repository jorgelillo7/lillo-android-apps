package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldTester
import com.jorgelillo.core.screenshottesting.FoldableSizes
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.tournament.TournamentScreen
import kotlin.random.Random
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Folded, a tab at a time; unfolded, two panes: what was open or scrolled is still there. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class FoldingTest {
    @get:Rule
    val compose = createComposeRule()

    /** Every match of the first round played: someone can still leave before the next. */
    private fun swiss(players: Int): Tournament = Tournaments.create(
        "swiss",
        "Office ping-pong",
        20_410,
        (1..players).map { "Player $it" },
        Format.SWISS,
        swissRounds = 4,
        random = Random(2)
    ).let { t -> Tournaments.pending(t).fold(t) { played, m -> Tournaments.record(played, m, 2, 0) } }

    private fun folded(t: Tournament) = FoldTester(compose).apply {
        setContent { LilloTheme(ArenaDark) { TournamentScreen(t, {}, {}, {}) } }
    }

    @Test
    fun aQuestionAboutAPlayerIsStillOpenOnceUnfoldedAndBack() {
        val fold = folded(swiss(players = 8))
        compose.onNodeWithTag("tab_standings").performClick()
        compose.onNodeWithTag("standing_3").performClick()
        compose.onNodeWithTag("who_plays").assertExists()
        fold.to(FoldableSizes.InnerSquare)
        compose.onNodeWithTag("who_plays").assertExists()
        fold.to(FoldableSizes.Outer)
        compose.onNodeWithTag("who_plays").assertExists()
    }

    @Test
    fun theMatchesKeepTheirScrollOnceUnfoldedAndBack() {
        val fold = folded(swiss(players = 32))
        val last = "match_swiss_1_15"
        compose.onNodeWithTag(last).assertDoesNotExist()
        compose.onNodeWithTag("matches").performScrollToNode(hasTestTag(last))
        fold.to(FoldableSizes.InnerSquare)
        compose.onNodeWithTag(last).assertExists()
        fold.to(FoldableSizes.Outer)
        compose.onNodeWithTag(last).assertExists()
    }

    /** The first round entered from the bracket: Matches opens at the second, not where it was. */
    @Test
    fun theMatchesOpenAtTheRoundNowPending() {
        val cup = Tournaments.create(
            "cup",
            "Friday Magic",
            20_410,
            (1..16).map { "Player $it" },
            Format.ELIMINATION,
            random = Random(2)
        )
        var t by mutableStateOf(cup)
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(t, {}, {}, {}) } }
        compose.onNodeWithTag("tab_matches").performClick()
        compose.onNodeWithTag("match_elimination_1_0").assertIsDisplayed()

        compose.onNodeWithTag("tab_bracket").performClick()
        t = Tournaments.pending(cup).fold(cup) { played, m -> Tournaments.record(played, m, 2, 0) }
        compose.onNodeWithTag("tab_matches").performClick()
        compose.onNodeWithTag("match_elimination_2_0").assertIsDisplayed()
        compose.onNodeWithTag("match_elimination_1_0").assertDoesNotExist()
    }
}
