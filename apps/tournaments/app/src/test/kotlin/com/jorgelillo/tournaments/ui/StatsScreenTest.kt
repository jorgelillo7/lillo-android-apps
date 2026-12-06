package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.stats.StatsScreen
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The hall of fame, across games and narrowed to one. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class StatsScreenTest {
    @get:Rule
    val compose = createComposeRule()

    private fun final(game: String, first: String, second: String): Tournament {
        val cup = Tournaments.create(
            game,
            "$game night",
            20_000,
            listOf(first, second),
            Format.ELIMINATION,
            game = game
        )
        return Tournaments.record(cup, cup.round(Stage.ELIMINATION, 1).single(), 2, 0)
    }

    private val library = Library(listOf(final("Magic", "Ann", "Bob"), final("Chess", "Cat", "Dan")))

    private fun nameShown(name: String) = compose.onAllNodes(hasText(name)).fetchSemanticsNodes().isNotEmpty()

    /** Everyone who played appears with no filter, and the count is of every tournament. */
    @Test
    fun withNoFilterEveryPlayerOfEveryGameIsRanked() {
        compose.setContent { LilloTheme(ArenaDark) { StatsScreen(library) {} } }
        listOf("Ann", "Bob", "Cat", "Dan").forEach { assertTrue(nameShown(it), "$it is ranked") }
        compose.onNodeWithText("2 tournaments").assertExists()
    }

    /** A game's chip narrows the board and the count to that game's tournaments; "All" brings everyone back. */
    @Test
    fun aGameChipNarrowsTheBoardToThatGame() {
        compose.setContent { LilloTheme(ArenaDark) { StatsScreen(library) {} } }
        compose.onNodeWithText("Magic").performClick()
        listOf("Ann", "Bob").forEach { assertTrue(nameShown(it), "$it played Magic") }
        listOf("Cat", "Dan").forEach { assertFalse(nameShown(it), "$it did not play Magic") }
        compose.onNodeWithText("1 tournament").assertExists()

        compose.onNodeWithText("All").performClick()
        assertTrue(nameShown("Cat"))
        compose.onNodeWithText("2 tournaments").assertExists()
    }

    /** With no game recorded anywhere there is nothing to filter by, so no chips are shown. */
    @Test
    fun withNoGamesThereAreNoFilterChips() {
        val bare = Tournaments.create("b", "Bare", 20_000, listOf("Ann", "Bob"), Format.ELIMINATION)
        compose.setContent { LilloTheme(ArenaDark) { StatsScreen(Library(listOf(bare))) {} } }
        compose.onNodeWithText("All").assertDoesNotExist()
    }
}
