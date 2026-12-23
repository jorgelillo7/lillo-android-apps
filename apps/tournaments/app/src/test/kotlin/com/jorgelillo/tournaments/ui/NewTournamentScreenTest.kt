package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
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
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.setup.NewTournamentScreen
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import kotlin.test.assertEquals
import kotlin.test.assertTrue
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

    /** A league needs no settings of its own: every round it has, and no knockout. */
    @Test
    fun aLeagueIsCreatedWithAllItsRoundsAndNoCut() {
        var created: Tournament? = null
        setup { created = it }
        compose.onNodeWithTag("player").performTextInput("Ann, Bob, Cat, Dan, Eve, Fay")
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithTag("format_2").performClick()
        compose.onNodeWithTag("rounds").assertDoesNotExist()
        compose.onNodeWithTag("start").performClick()
        assertEquals(true, created?.isLeague)
        assertEquals(5, created?.swissRounds)
    }

    @Test
    fun playingAgainStartsWithTheSamePeopleAndSettings() {
        val before = Tournaments.create(
            "old",
            "Old",
            20_000,
            (1..8).map { "P$it" },
            Format.SWISS,
            bestOf = 5,
            game = "Chess",
            swissRounds = 4,
            topCut = 4
        )
        var created: Tournament? = null
        compose.setContent {
            LilloTheme(ArenaDark) {
                NewTournamentScreen(
                    Library(listOf(before)),
                    newId = { "t1" },
                    onCreate = { created = it },
                    onBack = {},
                    from = before
                )
            }
        }
        compose.onNodeWithTag("start").performClick()
        val again = created!!
        assertEquals(before.players.map { it.name }, again.players.map { it.name })
        assertEquals(listOf("t1", "Chess"), listOf(again.id, again.game))
        assertEquals(listOf(5, 4, 4), listOf(again.bestOf, again.swissRounds, again.topCut))
        assertTrue(again.name != before.name, "a tournament of its own")
    }

    /** The app never makes two players with one name, but a crafted link can. */
    @Test
    fun playingAgainAfterALinkWithRepeatedNamesHasEachOnce() {
        val odd = Tournaments.create("x", "Odd", 20_000, listOf("Ann", "Bob", "Cat"), Format.ELIMINATION)
            .let { t -> t.copy(players = t.players.map { if (it.id == 2) it.copy(name = "Ann") else it }) }
        var created: Tournament? = null
        compose.setContent {
            LilloTheme(ArenaDark) {
                NewTournamentScreen(
                    Library(listOf(odd)),
                    newId = { "t1" },
                    onCreate = { created = it },
                    onBack = {},
                    from = odd
                )
            }
        }
        compose.onNodeWithTag("start").performClick()
        assertEquals(listOf("Ann", "Cat"), created?.players?.map { it.name })
    }

    /** What the − and + of the rounds do, said for a screen reader. */
    @Test
    fun theRoundsButtonsSayWhatTheyChange() {
        setup {}
        compose.onNodeWithTag("player").performTextInput("Ann, Bob, Cat, Dan, Eve, Fay")
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithTag("format_1").performClick()
        compose.onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag("rounds_more"))
        compose.onNodeWithContentDescription("One round more").performClick()
        compose.onNodeWithTag("rounds").assertTextEquals("4")
        compose.onNodeWithContentDescription("One round less").performClick()
        compose.onNodeWithTag("rounds").assertTextEquals("3")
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

    private fun played(game: String, vararg names: String) =
        Tournaments.create("p$game", "Old", 20_000, names.toList(), Format.ELIMINATION, game = game)

    private fun setupWith(library: Library, onCreate: (Tournament) -> Unit) = compose.setContent {
        LilloTheme(ArenaDark) { NewTournamentScreen(library, newId = { "t1" }, onCreate = onCreate, onBack = {}) }
    }

    /** Names used before are one tap away, and a name already in the list is not offered again. */
    @Test
    fun namesUsedBeforeAreOfferedAsChipsUntilTheyAreInTheList() {
        var created: Tournament? = null
        setupWith(Library(listOf(played("Magic", "Ann", "Bob")))) { created = it }
        compose.onNodeWithText("+ Ann").assertExists()
        compose.onNodeWithText("+ Bob").assertExists()
        compose.onNodeWithText("+ Ann").performClick()
        compose.onNodeWithText("+ Ann").assertDoesNotExist()
        compose.onNodeWithText("+ Bob").performClick()
        compose.onNodeWithTag("start").performClick()
        assertEquals(listOf("Ann", "Bob"), created?.players?.map { it.name })
    }

    /** Games played before come ahead of the suggestions; tapping one fills the game, tapping it again clears it. */
    @Test
    fun gamesPlayedBeforeAreChipsThatFillTheGameAndTapAgainClearsIt() {
        var created: Tournament? = null
        setupWith(Library(listOf(played("Zelda", "Ann", "Bob")))) { created = it }
        compose.onNodeWithTag("player").performTextInput("Ann, Bob")
        compose.onNodeWithTag("player").performImeAction()
        compose.onNode(hasText("Zelda") and !hasSetTextAction()).performClick()
        compose.onNodeWithTag("start").performClick()
        assertEquals("Zelda", created?.game)

        compose.onNode(hasText("Zelda") and !hasSetTextAction()).performClick()
        compose.onNodeWithTag("start").performClick()
        assertEquals("", created?.game)
    }

    /** Five or more players on a knockout of eight say how many go straight to round 2 (byes). */
    @Test
    fun aKnockoutThatIsNotAPowerOfTwoSaysHowManyGetABye() {
        setup {}
        compose.onNodeWithTag("player").performTextInput("A, B, C, D, E")
        compose.onNodeWithTag("player").performImeAction()
        compose.onNodeWithText("3 players go straight to round 2 (bye)", useUnmergedTree = true).assertExists()
    }

    private fun openDate() {
        compose.onNodeWithTag("date").performClick()
        compose.onNodeWithTag("date_ok").assertExists()
    }

    /** The date picker opens on the day shown; Ok with nothing changed keeps it, and Cancel never changes it. */
    @Test
    fun theDatePickerKeepsTheDayWhenOkedUntouchedOrCancelled() {
        var created: Tournament? = null
        setup { created = it }
        compose.onNodeWithTag("player").performTextInput("Ann, Bob")
        compose.onNodeWithTag("player").performImeAction()
        val before = today()

        openDate()
        compose.onNodeWithText("Cancel").performClick()
        compose.onNodeWithTag("date_ok").assertDoesNotExist()
        openDate()
        compose.onNodeWithTag("date_ok").performClick()
        compose.onNodeWithTag("date_ok").assertDoesNotExist()
        compose.onNodeWithTag("start").performClick()
        assertTrue(created?.epochDay in before..today(), "still today: ${created?.epochDay}")
    }
}
