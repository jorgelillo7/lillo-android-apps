package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Match
import com.jorgelillo.tournaments.domain.Player
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.tournament.MatchList
import com.jorgelillo.tournaments.ui.tournament.rememberMatchListState
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The match list marks a Swiss pairing that repeats an earlier match. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class MatchListTest {
    @get:Rule
    val compose = createComposeRule()

    /** Round 2 replays round 1's first match (an earlier version's fallback): only that card says "Rematch". */
    @Test
    fun aRepeatedSwissPairingIsMarkedAsARematch() {
        fun m(round: Int, slot: Int, a: Int, b: Int) = Match(Stage.SWISS, round, slot, a, b, 2, 0)
        val t = Tournament(
            "t",
            "League",
            epochDay = 0,
            format = Format.SWISS,
            swissRounds = 3,
            players = (1..6).map { Player(it, "P$it") },
            matches = listOf(m(1, 0, 1, 2), m(1, 1, 3, 4), m(1, 2, 5, 6), m(2, 0, 1, 2), m(2, 1, 3, 5), m(2, 2, 4, 6))
        )
        compose.setContent { LilloTheme(ArenaDark) { MatchList(t, rememberMatchListState(t), onEdit = {}) } }
        compose.onAllNodesWithTag("rematch", useUnmergedTree = true).assertCountEquals(1)
        compose.onAllNodes(
            hasTestTag("rematch") and hasAnyAncestor(hasTestTag("match_swiss_2_0")),
            useUnmergedTree = true
        )
            .assertCountEquals(1)
    }
}
