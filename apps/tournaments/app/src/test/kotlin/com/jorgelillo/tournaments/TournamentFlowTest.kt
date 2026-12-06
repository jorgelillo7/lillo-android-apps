package com.jorgelillo.tournaments

import android.content.Intent
import android.net.Uri
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.platform.JsonStoreRule
import com.jorgelillo.core.screenshottesting.tapTag
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Share
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.util.ReflectionHelpers
import org.robolectric.util.ReflectionHelpers.ClassParameter

/**
 * Whole journeys through the real MainActivity on the JVM, like tools/smoke_test.sh on an emulator
 * but in seconds: a 4-player knockout from new tournament to champion, and a link with a newer copy
 * of a tournament opened from a chat, turned down once and accepted the second time. Each test
 * starts from an empty library ([JsonStoreRule]).
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class TournamentFlowTest {
    @get:Rule(order = 0)
    val stores = JsonStoreRule()

    @get:Rule(order = 1)
    val compose = createAndroidComposeRule<MainActivity>()

    private fun tap(tag: String) = compose.tapTag(tag, TIMEOUT)

    private fun saved(): Library =
        runBlocking { (compose.activity.application as TournamentsApplication).repository.state.first() }

    /** The link opened from a chat while the app is running. */
    private fun open(link: String) {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(link))
        compose.activity.runOnUiThread {
            ReflectionHelpers.callInstanceMethod<Unit>(
                compose.activity,
                "onNewIntent",
                ClassParameter.from(Intent::class.java, intent)
            )
        }
        compose.waitUntilExactlyOneExists(hasTestTag("replace_dialog"), TIMEOUT)
    }

    /** Seed order for 4 players: slot 0 = seeds 1-4, slot 1 = seeds 2-3. */
    private fun result(match: String, winner: String) {
        val played = saved().tournaments.sumOf { t -> t.matches.count { it.winsA + it.winsB > 0 } }
        tap(match)
        tap(winner)
        tap("score_1")
        tap("save")
        // The sheet animates away and the result is saved to disk off the UI thread: tapping the next
        // match before both land can hit the closing sheet (a flaky timeout on CI).
        compose.waitUntilDoesNotExist(hasTestTag("save"), TIMEOUT)
        compose.waitUntil(TIMEOUT) {
            saved().tournaments.sumOf { t -> t.matches.count { it.winsA + it.winsB > 0 } } >
                played
        }
    }

    private fun newCup() {
        tap("new")
        compose.onNodeWithTag("name").performTextInput("Smoke cup")
        compose.onNodeWithTag("player").performTextInput("Ann,Bob,Cat,Dan")
        compose.onNodeWithTag("player").performImeAction()
        tap("start")
        compose.waitUntil(TIMEOUT) { saved().tournaments.isNotEmpty() }
    }

    @Test
    fun aKnockoutFromNewTournamentToChampion() {
        newCup()

        tap("tab_matches")
        result("match_elimination_1_0", "winner_a")
        result("match_elimination_1_1", "winner_b")
        result("match_elimination_2_0", "winner_a")

        compose.waitUntilExactlyOneExists(hasTestTag("champion"), TIMEOUT)
        val cup = saved().tournaments.single()
        assertEquals("Smoke cup", cup.name)
        assertEquals(listOf("Ann", "Bob", "Cat", "Dan"), cup.players.map { it.name })
        assertTrue(cup.isOver)
    }

    @Test
    fun aNewerCopyFromALinkReplacesTheTournamentOnlyWhenConfirmed() {
        newCup()
        val cup = saved().tournaments.single()

        val newer = Share.link(cup.copy(name = "Final", revision = cup.revision + 1))
        open(newer)
        tap("replace_keep")
        compose.waitUntilDoesNotExist(hasTestTag("replace_dialog"), TIMEOUT)
        assertEquals(cup, saved().tournaments.single())

        open(newer)
        tap("replace_confirm")
        compose.waitUntil(TIMEOUT) { saved().tournaments.single().name == "Final" }
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
