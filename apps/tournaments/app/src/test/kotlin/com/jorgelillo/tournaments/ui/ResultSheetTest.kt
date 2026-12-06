package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Match
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.tournament.ResultSheet
import kotlin.random.Random
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The result sheet offers only the scores a best-of length allows. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class ResultSheetTest {
    @get:Rule
    val compose = createComposeRule()

    private fun open(t: Tournament, match: Match = Tournaments.pending(t).first()) {
        compose.setContent {
            LilloTheme(ArenaDark) { ResultSheet(t, match, { _, _, _, _ -> }, {}, {}) }
        }
    }

    private fun knockout(bestOf: Int) =
        Tournaments.create("t", "Cup", 0, listOf("Ann", "Bob"), Format.ELIMINATION, bestOf = bestOf, random = Random(1))

    /** Each chip is tagged with the loser's games: `score_k` reads [labels]`[k]`, and no chip follows. */
    private fun assertScores(vararg labels: String) {
        labels.forEachIndexed { k, label ->
            compose.onNodeWithTag("score_$k").assertTextEquals(label)
        }
        compose.onNodeWithTag("score_${labels.size}").assertDoesNotExist()
    }

    @Test
    fun theScoresOfferedFollowTheBestOf() {
        open(knockout(5))
        compose.onNodeWithTag("winner_a").performClick()
        assertScores("3 - 0", "3 - 1", "3 - 2")
        compose.onNodeWithTag("draw").assertDoesNotExist()
    }

    @Test
    fun bestOfThreeOffersTwoScores() {
        open(knockout(3))
        compose.onNodeWithTag("winner_b").performClick()
        assertScores("2 - 0", "2 - 1")
    }

    @Test
    fun bestOfOneHasNoScoreToPick() {
        open(knockout(1))
        compose.onNodeWithTag("winner_a").performClick()
        compose.onNodeWithTag("score_0").assertDoesNotExist()
    }

    @Test
    fun aSwissDrawOffersLevelScoresOnly() {
        val league = Tournaments.create(
            "s",
            "League",
            0,
            listOf("Ann", "Bob", "Cat", "Dan"),
            Format.SWISS,
            bestOf = 3,
            random = Random(1)
        )
        open(league)
        compose.onNodeWithTag("draw").performClick()
        assertScores("0 - 0", "1 - 1")
    }

    /**
     * A knockout semifinal whose final has a score: a new score with the same winner clears
     * nothing, so the warning shows only once the other player is picked; until then the sheet says
     * that clearing the result clears the final.
     */
    @Test
    fun theClearsWhatFollowedWarningShowsOnlyWhenTheWinnerChanges() {
        var t = Tournaments.create(
            "t",
            "Cup",
            0,
            listOf("Ann", "Bob", "Cat", "Dan"),
            Format.ELIMINATION,
            random = Random(1)
        )
        t.round(Stage.ELIMINATION, 1).forEach { t = Tournaments.record(t, it, 2, 0) }
        t = Tournaments.record(t, t.round(Stage.ELIMINATION, 2).single(), 2, 1)
        open(t, t.round(Stage.ELIMINATION, 1).first())
        compose.onNodeWithTag("resets_later").assertDoesNotExist()
        compose.onNodeWithTag("clear_resets_later").assertExists()
        compose.onNodeWithTag("score_1").performClick()
        compose.onNodeWithTag("resets_later").assertDoesNotExist()
        compose.onNodeWithTag("winner_b").performClick()
        compose.onNodeWithTag("resets_later").assertExists()
        compose.onNodeWithTag("clear_resets_later").assertDoesNotExist()
    }

    private fun swissWithItsCut(): Tournament {
        var t = Tournaments.create(
            "s",
            "League",
            0,
            (1..8).map { "P$it" },
            Format.SWISS,
            topCut = 4,
            random = Random(1)
        )
        while (true) {
            t = Tournaments.pending(t).fold(t) { acc, m -> Tournaments.record(acc, m, 2, 0) }
            if (!Tournaments.canPairNextRound(t)) break
            t = Tournaments.pairNextRound(t)
        }
        return Tournaments.startTopCut(t)
    }

    /** A Swiss result edited after the top cut started says what happens to the cut. */
    @Test
    fun aSwissResultAfterTheCutStartedSaysItSeedsTheCutAgain() {
        val t = swissWithItsCut()
        open(t, t.round(Stage.SWISS, 1).first())
        compose.onNodeWithTag("cut_warning")
            .assertTextEquals("The top cut has started: changing this result seeds it again from the new standings.")
    }

    @Test
    fun aSwissResultAfterTheCutHasResultsSaysTheCutStays() {
        val cut = swissWithItsCut()
        val t = Tournaments.record(cut, cut.round(Stage.ELIMINATION, 1).first(), 2, 0)
        open(t, t.round(Stage.SWISS, 1).first())
        compose.onNodeWithTag("cut_warning")
            .assertTextEquals("The top cut already has results: it stays as it is, whatever this result becomes.")
    }
}
