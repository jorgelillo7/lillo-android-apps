package com.jorgelillo.tournaments.ui

import android.app.Application
import android.content.Context
import android.content.Intent
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.isEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.core.content.FileProvider
import androidx.core.content.IntentCompat
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.tournament.TournamentScreen
import kotlin.random.Random
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.CompletableDeferred
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows
import org.robolectric.annotation.Config

/** The tournament screen's "more" menu: redraw, unpair, export and delete. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class TournamentMenuTest {
    @get:Rule
    val compose = createComposeRule()

    /** FileProvider keeps the cache folder of the first test that used it: each test has its own. */
    @Before
    fun forgetTheProvidersFolders() {
        val cache = FileProvider::class.java.getDeclaredField("sCache").apply { isAccessible = true }
        (cache.get(null) as MutableMap<*, *>).clear()
    }

    private val changes = mutableListOf<(Tournament) -> Tournament>()
    private var deleted = 0

    private fun open(t: Tournament, exportImage: (suspend (Context, Tournament) -> Unit)? = null) {
        compose.setContent {
            LilloTheme(ArenaDark) {
                if (exportImage == null) {
                    TournamentScreen(t, onChange = { changes += it }, onDelete = { deleted++ }, onBack = {})
                } else {
                    TournamentScreen(
                        t,
                        onChange = { changes += it },
                        onDelete = { deleted++ },
                        onBack = {},
                        exportImage = exportImage
                    )
                }
            }
        }
        compose.onNodeWithTag("menu").performClick()
    }

    private fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

    private val knockout = Tournaments.create(
        "k",
        "Cup",
        0,
        listOf("Ann", "Bob", "Cat", "Dan", "Eve", "Fay", "Gus", "Hal"),
        Format.ELIMINATION,
        random = Random(1)
    )

    private fun played(t: Tournament, stage: Stage, round: Int): Tournament =
        t.round(stage, round).filter { it.a != null && it.b != null }.fold(t) { acc, m ->
            Tournaments.record(acc, m, 2, 0)
        }

    /** A Swiss of four with the second round paired and, when [withResult], one of its results in. */
    private fun swissInRoundTwo(withResult: Boolean): Tournament {
        val first = Tournaments.create(
            "s",
            "League",
            0,
            listOf("Ann", "Bob", "Cat", "Dan"),
            Format.SWISS,
            swissRounds = 3,
            random = Random(1)
        )
        val second = Tournaments.pairNextRound(played(first, Stage.SWISS, 1), Random(2))
        return if (withResult) Tournaments.record(second, second.round(Stage.SWISS, 2).first(), 2, 0) else second
    }

    /** Drawing again is only fair before anyone has played: with a result in, it is not on offer. */
    @Test
    fun theRedrawIsOfferedOnlyBeforeAnyResultAndDrawsAgain() {
        open(knockout)
        assertTrue(shown("redraw_menu"))
        compose.onNodeWithTag("redraw_menu").performClick()
        val redrawn = changes.single()(knockout)
        assertEquals(knockout.revision + 1, redrawn.revision)
        assertEquals(knockout.players, redrawn.players)
    }

    /** Someone leaves halfway: a tap on their name in the table, and a question before it happens. */
    @Test
    fun aPlayerLeavesFromTheStandingsAfterAQuestion() {
        val t = played(swissInRoundTwo(withResult = false).let(Tournaments::unpairLastRound), Stage.SWISS, 1)
        compose.setContent {
            LilloTheme(ArenaDark) { TournamentScreen(t, onChange = { changes += it }, onDelete = {}, onBack = {}) }
        }
        compose.onNodeWithTag("tab_standings").performClick()
        compose.onNodeWithTag("standing_3").performClick()
        compose.onNodeWithTag("who_plays_cancel").performClick()
        assertTrue(changes.isEmpty())
        compose.onNodeWithTag("standing_3").performClick()
        compose.onNodeWithTag("who_plays").performClick()
        val left = changes.single()(t)
        assertEquals(listOf(3), left.dropped)
    }

    @Test
    fun withAResultInThereIsNoRedraw() {
        open(played(knockout, Stage.ELIMINATION, 1))
        assertEquals(false, shown("redraw_menu"))
    }

    /** The last Swiss round can be taken back while none of its results is in, and only then. */
    @Test
    fun theLastSwissRoundCanBeUnpairedUntilAResultIsIn() {
        val paired = swissInRoundTwo(withResult = false)
        open(paired)
        assertTrue(shown("unpair_menu"))
        compose.onNodeWithTag("unpair_menu").performClick()
        val undone = changes.single()(paired)
        assertEquals(emptyList(), undone.round(Stage.SWISS, 2))
        assertEquals(paired.round(Stage.SWISS, 1), undone.round(Stage.SWISS, 1))
    }

    @Test
    fun withAResultInTheRoundThereIsNoUnpair() {
        open(swissInRoundTwo(withResult = true))
        assertEquals(false, shown("unpair_menu"))
    }

    @Test
    fun theFirstRoundCannotBeUnpaired() {
        open(Tournaments.create("s", "League", 0, listOf("Ann", "Bob", "Cat"), Format.SWISS, random = Random(1)))
        assertEquals(false, shown("unpair_menu"))
    }

    /** Deleting loses the tournament for good, so it asks first, and "Cancel" leaves everything as it is. */
    @Test
    fun deletingAsksFirstAndCancelKeepsTheTournament() {
        open(knockout)
        compose.onNodeWithTag("delete").performClick()
        assertTrue(shown("delete_ok"))
        compose.onNodeWithText("Delete \u201CCup\u201D?").assertExists()
        compose.onNodeWithText("Cancel").performClick()
        assertEquals(false, shown("delete_ok"))
        assertEquals(0, deleted)
    }

    @Test
    fun confirmingTheDeleteDeletesOnce() {
        open(knockout)
        compose.onNodeWithTag("delete").performClick()
        compose.onNodeWithTag("delete_ok").performClick()
        assertEquals(1, deleted)
        assertEquals(false, shown("delete_ok"))
    }

    private fun startedChooser(): Intent? =
        Shadows.shadowOf(ApplicationProvider.getApplicationContext<Application>()).peekNextStartedActivity()

    private fun sentIntent(): Intent {
        val chooser = Shadows.shadowOf(ApplicationProvider.getApplicationContext<Application>()).nextStartedActivity
        return IntentCompat.getParcelableExtra(chooser, Intent.EXTRA_INTENT, Intent::class.java)!!
    }

    /** The bracket goes out as a PNG named for the tournament, drawn off the main thread. */
    @Test
    fun exportingTheImageSharesAPngOfTheBracket() {
        open(knockout)
        compose.onNodeWithTag("export_image").performClick()
        compose.waitUntil(EXPORT_TIMEOUT) { startedChooser() != null }
        val send = sentIntent()
        assertEquals("image/png", send.type)
        assertEquals("Cup", send.getStringExtra(Intent.EXTRA_SUBJECT))
        val app = ApplicationProvider.getApplicationContext<Application>()
        assertTrue(app.cacheDir.resolve("shared/tournament.png").length() > 0, "the picture is written")
    }

    /**
     * Two exports at once would rewrite the one shared file while the first share sheet has it open: while
     * one runs, the menu entry is off and a second tap starts nothing; once it ends the entry works again.
     */
    @Test
    fun aSecondTapWhileAnExportRunsDoesNothing() {
        val release = CompletableDeferred<Unit>()
        var started = 0
        open(knockout) { _, _ ->
            started++
            release.await()
        }
        compose.onNodeWithTag("export_image").performClick()
        compose.waitUntil(EXPORT_TIMEOUT) { started == 1 }

        compose.onNodeWithTag("menu").performClick()
        compose.onNodeWithTag("export_image").assertIsNotEnabled().performClick()
        compose.waitForIdle()
        assertEquals(1, started)

        release.complete(Unit)
        compose.waitUntil(EXPORT_TIMEOUT) {
            compose.onAllNodes(hasTestTag("export_image") and isEnabled()).fetchSemanticsNodes().isNotEmpty()
        }
        compose.onNodeWithTag("export_image").performClick()
        compose.waitUntil(EXPORT_TIMEOUT) { started == 2 }
    }

    /** Before a bracket exists, a Swiss exports its standings table as the picture. */
    @Test
    fun aSwissWithNoBracketYetExportsItsStandingsAsAPng() {
        open(swissInRoundTwo(withResult = false))
        compose.onNodeWithTag("export_image").performClick()
        compose.waitUntil(EXPORT_TIMEOUT) { startedChooser() != null }
        assertEquals("image/png", sentIntent().type)
    }

    @Test
    fun exportingTheCsvSharesOneRowPerMatchDrawn() {
        open(knockout)
        compose.onNodeWithTag("export_csv").performClick()
        val send = sentIntent()
        assertEquals("text/csv", send.type)
        val app = ApplicationProvider.getApplicationContext<Application>()
        val rows = app.cacheDir.resolve("shared/tournament.csv").readLines()
        assertTrue(rows.first().startsWith("tournament,game,"), "a header first")
        assertEquals(1 + knockout.matches.count { it.a != null || it.b != null }, rows.size, "one row per match drawn")
        assertTrue(rows.drop(1).all { it.startsWith("Cup,") })
    }

    private companion object {
        const val EXPORT_TIMEOUT = 10_000L
    }
}
