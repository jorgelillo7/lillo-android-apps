package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.home.HomeScreen
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import kotlin.random.Random
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The home: the summary of what is running and who won last, and the empty home waiting for a first one. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class HomeScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private fun show(library: Library) = compose.setContent {
        LilloTheme(ArenaDark) { HomeScreen(library, {}, {}, {}, {}, {}) }
    }

    private fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

    private val running: Tournament = Tournaments.create(
        "r",
        "Friday cup",
        20_000,
        listOf("Ann", "Bob", "Cat", "Dan"),
        Format.ELIMINATION,
        random = Random(1)
    )

    private val finished: Tournament = run {
        val cup = Tournaments.create(
            "f",
            "Old cup",
            19_000,
            listOf("Eve", "Fay"),
            Format.ELIMINATION,
            random = Random(1)
        )
        Tournaments.record(cup, cup.round(Stage.ELIMINATION, 1).single(), 2, 0)
    }

    /** With nothing played, the home invites a first tournament and offers neither stats nor cards. */
    @Test
    fun theEmptyHomeInvitesTheFirstTournament() {
        show(Library())
        assertTrue(shown("hero_first"))
        assertTrue(shown("new"))
        assertEquals(false, shown("stats"), "no hall of fame without tournaments")
        assertEquals(false, shown("hero_next") || shown("hero_champion"))
    }

    /** What to play next: the running tournament and how many of its matches are waiting. */
    @Test
    fun theSummaryNamesTheNextTournamentAndItsPendingMatches() {
        show(Library(listOf(running)))
        compose.onNodeWithTag("hero_next").assertTextContains("Friday cup", substring = true)
        compose.onNodeWithTag("hero_next").assertTextContains("2 matches to play", substring = true)
        assertEquals(false, shown("hero_first"))
        assertEquals(false, shown("hero_champion"), "nobody has won yet")
        assertTrue(shown("stats"))
    }

    @Test
    fun theSummaryNamesTheLastChampion() {
        show(Library(listOf(running, finished)))
        val champion = finished.player(finished.champion)!!.name
        compose.onNodeWithTag("hero_champion").assertTextContains(champion, substring = true)
        assertTrue(shown("tournament_r") && shown("tournament_f"), "both are listed")
    }

    @Test
    fun aSharedTitleIsCountedOnTheSummaryAndNamedOnTheCard() {
        val league = Tournaments.create("s", "League", 19_000, listOf("Gus", "Hal"), Format.SWISS, random = Random(1))
        show(Library(listOf(Tournaments.record(league, Tournaments.pending(league).first(), 1, 1, draw = true))))
        compose.onNodeWithTag("hero_champion").assertTextContains("Last title, shared by 2", substring = true)
        val card = compose.onNodeWithTag("tournament_s").fetchSemanticsNode()
            .config[SemanticsProperties.Text].joinToString()
        assertTrue("Shared title: " in card && "Gus" in card && "Hal" in card, card)
    }

    @Test
    fun withEverythingFinishedNothingIsNextAndTheChampionShows() {
        show(Library(listOf(finished)))
        assertEquals(false, shown("hero_next"))
        assertTrue(shown("hero_champion"))
    }
}
