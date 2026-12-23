package com.jorgelillo.tournaments.ui

import android.app.Application
import android.content.ContextWrapper
import android.content.Intent
import android.graphics.BitmapFactory
import androidx.compose.runtime.Composable
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeContentTestRule
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.github.takahirom.roborazzi.captureRoboImage
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.LilloRoborazziOptions
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.lookName
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Standings
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.home.HomeScreen
import com.jorgelillo.tournaments.ui.setup.EditNamesScreen
import com.jorgelillo.tournaments.ui.setup.NewTournamentScreen
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.theme.ArenaLight
import com.jorgelillo.tournaments.ui.tournament.ResultSheet
import com.jorgelillo.tournaments.ui.tournament.TournamentScreen
import com.jorgelillo.tournaments.ui.tournament.shareImage
import kotlin.random.Random
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Setting up a tournament, entering a result and a Swiss one: matches and standings, also with large fonts. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class SetupAndSwissScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private fun theme(dark: Boolean) = if (dark) ArenaDark else ArenaLight

    /** [steps] taps and types before the capture, with the clock running so the screen follows. */
    private fun shot(
        name: String,
        dark: Boolean = true,
        steps: ComposeContentTestRule.() -> Unit = {},
        content: @Composable () -> Unit
    ) = compose.captureLightDark(name, dark, { isDark, screen -> LilloTheme(theme(isDark), screen) }, beforeCapture = {
        mainClock.autoAdvance = true
        steps()
        waitForIdle()
        mainClock.autoAdvance = false
    }, content = content)

    private fun setup(name: String, format: Format, dark: Boolean = true) = shot(name, dark, steps = {
        fun scrollTo(tag: String) = onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag(tag))
        scrollTo("player")
        onNodeWithTag("player").performTextInput("Ann, Bob, Cat, Dan, Eve")
        onNodeWithTag("player").performImeAction()
        scrollTo("format_1")
        if (format == Format.SWISS) {
            onNodeWithTag("format_1").performClick()
            scrollTo("cut_0")
        }
    }) { NewTournamentScreen(Library(), newId = { "t" }, onCreate = {}, onBack = {}, today = 20_400) }

    @Test fun setupKnockout() = setup("setup_knockout", Format.ELIMINATION)

    @Test
    @Config(qualifiers = "+land")
    fun setupKnockoutLandscape() = setup("setup_knockout_landscape", Format.ELIMINATION)

    @Test fun setupSwiss() = setup("setup_swiss", Format.SWISS)

    @Test fun setupSwissLight() = setup("setup_swiss", Format.SWISS, dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun setupSwissLandscape() = setup("setup_swiss_landscape", Format.SWISS)

    private val names = listOf("Alexandra", "Sam", "Jordan", "Taylor", "Morgan", "Casey")

    /** Six players and a top four: the first round over (one draw), the second half played. */
    private val swiss: Tournament = run {
        var t = Tournaments.create(
            "swiss",
            "Office ping-pong",
            20_410,
            names,
            Format.SWISS,
            swissRounds = 3,
            topCut = 4,
            random = Random(2)
        )
        Tournaments.pending(t).forEachIndexed { i, m ->
            t = if (i == 0) Tournaments.record(t, m, 1, 1, draw = true) else Tournaments.record(t, m, 2, i - 1)
        }
        t = Tournaments.pairNextRound(t, Random(3))
        Tournaments.record(t, Tournaments.pending(t).first(), 2, 1)
    }

    private val cup: Tournament =
        Tournaments.create("cup", "Friday Magic", 20_400, names, Format.ELIMINATION, random = Random(1))

    private fun swissTab(name: String, tab: String, dark: Boolean = true) =
        shot(name, dark, steps = { onNodeWithTag("tab_$tab").performClick() }) { TournamentScreen(swiss, {}, {}, {}) }

    @Test fun swissMatches() = swissTab("swiss_matches", "matches")

    @Test
    @Config(qualifiers = "+land")
    fun swissMatchesLandscape() = swissTab("swiss_matches_landscape", "matches")

    @Test fun standings() = swissTab("standings", "standings")

    @Test fun standingsLight() = swissTab("standings", "standings", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun standingsLandscape() = swissTab("standings_landscape", "standings")

    /** The largest font: the tie-breakers go under the name, and nothing is cut off. */
    @Test
    @Config(fontScale = 2f)
    fun standingsLargeFont() = swissTab("standings_font", "standings")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun standingsLargeFontLandscape() = swissTab("standings_font_landscape", "standings")

    @Test
    @Config(fontScale = 2f)
    fun bracketLargeFont() = shot("bracket_font") { TournamentScreen(cup, {}, {}, {}) }

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun bracketLargeFontLandscape() = shot("bracket_font_landscape") { TournamentScreen(cup, {}, {}, {}) }

    /** Two level on everything at the end: both are champions, and so says the picture that is shared. */
    private val shared: Tournament = run {
        var t = Tournaments.create(
            "shared",
            "Chess night",
            20_410,
            listOf("Alexandra", "Sam", "Jordan", "Taylor"),
            Format.SWISS,
            random = Random(2)
        )
        Tournaments.pending(t).forEach { t = Tournaments.record(t, it, 2, 0) }
        t = Tournaments.pairNextRound(t, Random(3))
        Tournaments.pending(t).forEach { t = Tournaments.record(t, it, 1, 1, draw = true) }
        t
    }

    private fun sharedTitle(name: String, dark: Boolean = true) =
        shot(name, dark, steps = { onNodeWithTag("tab_standings").performClick() }) {
            TournamentScreen(shared, {}, {}, {})
        }

    @Test fun sharedTitle() = sharedTitle("shared_title")

    @Test fun sharedTitleLight() = sharedTitle("shared_title", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun sharedTitleLandscape() = sharedTitle("shared_title_landscape")

    @Test fun sharedTitleHome() = shot("shared_title_home") { HomeScreen(Library(listOf(shared)), {}, {}, {}, {}, {}) }

    @Test
    @Config(qualifiers = "+land")
    fun sharedTitleHomeLandscape() =
        shot("shared_title_home_landscape") { HomeScreen(Library(listOf(shared)), {}, {}, {}, {}, {}) }

    /** Eight with long names and the game set, all level: every name is still there. */
    private val eightShare: Tournament = allDraw(EIGHT_NAMES)

    private fun allDraw(names: List<String>): Tournament {
        var t = Tournaments.create(
            "eight",
            "Torneo de los viernes",
            20_410,
            names,
            Format.SWISS,
            game = "Magic",
            random = Random(2)
        )
        while (true) {
            Tournaments.pending(t).forEach { t = Tournaments.record(t, it, 1, 1, draw = true) }
            if (!Tournaments.canPairNextRound(t)) return t
            t = Tournaments.pairNextRound(t, Random(3))
        }
    }

    private fun eight(name: String) = shot(name) { TournamentScreen(eightShare, {}, {}, {}) }

    @Test
    @Config(qualifiers = "+es")
    fun eightShareATitle() = eight("shared_title_eight")

    @Test
    @Config(qualifiers = "+es-land")
    fun eightShareATitleLandscape() = eight("shared_title_eight_landscape")

    @Test
    @Config(qualifiers = "+es")
    fun eightShareATitleHome() =
        shot("shared_title_eight_home") { HomeScreen(Library(listOf(eightShare)), {}, {}, {}, {}, {}) }

    @Test
    @Config(qualifiers = "+es-land")
    fun eightShareATitleHomeLandscape() =
        shot("shared_title_eight_home_landscape") { HomeScreen(Library(listOf(eightShare)), {}, {}, {}, {}, {}) }

    /** Past eight the screens count the rest; the exported image and the CSV name everyone. */
    @Test
    fun aTitleSharedByMoreThanEightCountsTheRest() {
        val ten = allDraw((1..10).map { "P$it" })
        val resources = ApplicationProvider.getApplicationContext<Application>().resources
        assertEquals("P1, P2, P3, P4, P5, P6, P7, P8 and 2 more", resources.championNames(ten))
        assertEquals(EIGHT_NAMES.joinToString(), resources.championNames(eightShare))
    }

    /** A Swiss with its top four played: the picture has the bracket and the table that led to it. */
    private val cutPlayed: Tournament = run {
        var t = Tournaments.create(
            "cut",
            "Liga de invierno",
            20_410,
            names,
            Format.SWISS,
            topCut = 4,
            random = Random(2)
        )
        while (!t.isOver) {
            Tournaments.pending(t).forEach { t = Tournaments.record(t, it, 2, 1) }
            t = Tournaments.startTopCut(Tournaments.pairNextRound(t, Random(3)))
        }
        t
    }

    /** The second of the table left before the cut: the fifth goes through, and the line goes under them. */
    private val cutWithoutTheSecond: Tournament = run {
        var t = Tournaments.create(
            "cut",
            "Liga de invierno",
            20_410,
            names,
            Format.SWISS,
            topCut = 4,
            random = Random(2)
        )
        while (!t.isSwissOver) {
            Tournaments.pending(t).forEach { t = Tournaments.record(t, it, 2, 1) }
            t = Tournaments.pairNextRound(t, Random(3))
        }
        Tournaments.drop(t, Standings.of(t)[1].player)
    }

    @Test
    fun aPlaceTakenInTheCut() = shot("cut_left", steps = { onNodeWithTag("tab_standings").performClick() }) {
        TournamentScreen(cutWithoutTheSecond, {}, {}, {})
    }

    @Test
    @Config(qualifiers = "+land")
    fun aPlaceTakenInTheCutLandscape() =
        shot("cut_left_landscape", steps = { onNodeWithTag("tab_standings").performClick() }) {
            TournamentScreen(cutWithoutTheSecond, {}, {}, {})
        }

    /** All in one test: FileProvider keeps the first test's cache folder. */
    @Test
    @Config(qualifiers = "+es")
    fun sharedTitleExportedImage() {
        exported("shared_title_export", shared)
        exported("shared_title_eight_export", eightShare)
        exported("top_cut_export", cutPlayed)
        exported("top_cut_left_export", cutWithoutTheSecond)
    }

    private fun exported(name: String, t: Tournament) {
        val app = ApplicationProvider.getApplicationContext<Application>()
        // The share sheet needs an Activity to open from: only the picture matters here.
        val noShareSheet = object : ContextWrapper(app) {
            override fun startActivity(intent: Intent?) = Unit
        }
        runBlocking { shareImage(noShareSheet, t) }
        BitmapFactory.decodeFile(app.cacheDir.resolve("shared/tournament.png").path)
            .captureRoboImage("src/test/screenshots/$name.png", roborazziOptions = LilloRoborazziOptions)
    }

    private fun league(name: String, dark: Boolean = true) = shot(name, dark, steps = {
        onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag("format_2"))
        onNodeWithTag("format_2").performClick()
    }) {
        NewTournamentScreen(Library(), newId = { "t" }, onCreate = {}, onBack = {}, today = 20_400, from = cup)
    }

    @Test fun setupLeague() = league("setup_league")

    @Test fun setupLeagueLight() = league("setup_league", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun setupLeagueLandscape() = league("setup_league_landscape")

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun setupLeagueLargeFont() = league("setup_league_font")

    /** Two names alike: the field says so and nothing can be saved. */
    private fun editNames(name: String, dark: Boolean = true) = shot(name, dark, steps = {
        onNode(hasScrollToIndexAction()).performScrollToNode(hasTestTag("edit_player_2"))
        onNodeWithTag("edit_player_2").performTextReplacement("Jordan")
    }) { EditNamesScreen(cup, onSave = {}, onBack = {}) }

    @Test fun editNames() = editNames("edit_names")

    @Test fun editNamesLight() = editNames("edit_names", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun editNamesLandscape() = editNames("edit_names_landscape")

    @Test
    @Config(fontScale = 2f)
    fun editNamesLargeFont() = editNames("edit_names_font")

    /** Three rounds to play and one player gone after the first. */
    private val oneLeft: Tournament = Tournaments.create(
        "left",
        "Office ping-pong",
        20_410,
        names,
        Format.SWISS,
        swissRounds = 3,
        random = Random(2)
    ).let { t ->
        val played = Tournaments.pending(t).fold(t) { acc, m -> Tournaments.record(acc, m, 2, 0) }
        Tournaments.drop(played, Standings.of(played)[1].player)
    }

    private fun someoneLeft(name: String, dark: Boolean = true) =
        shot(name, dark, steps = { onNodeWithTag("tab_standings").performClick() }) {
            TournamentScreen(oneLeft, {}, {}, {})
        }

    @Test fun someoneLeft() = someoneLeft("standings_left")

    @Test fun someoneLeftLight() = someoneLeft("standings_left", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun someoneLeftLandscape() = someoneLeft("standings_left_landscape")

    @Test
    @Config(fontScale = 2f)
    fun someoneLeftLargeFont() = someoneLeft("standings_left_font")

    /** The sheet of a match that already has a result: its choice, its score and the way to clear it. */
    private fun result(name: String, t: Tournament, dark: Boolean = true) =
        compose.captureScreenWithSheet(lookName(name, dark)) {
            LilloTheme(theme(dark)) {
                val match = t.matches.first { !it.isBye && it.isDone(t.bestOf) }
                ResultSheet(t, match, { _, _, _, _ -> }, onClear = {}, onDismiss = {})
            }
        }

    private val playedCup = Tournaments.record(cup, Tournaments.pending(cup).first(), 2, 1, "Close one")

    @Test fun resultKnockout() = result("result_knockout", playedCup)

    @Test fun resultKnockoutLight() = result("result_knockout", playedCup, dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun resultKnockoutLandscape() = result("result_knockout_landscape", playedCup)

    @Test fun resultSwissDraw() = result("result_swiss_draw", swiss)

    @Test
    @Config(qualifiers = "+land")
    fun resultSwissDrawLandscape() = result("result_swiss_draw_landscape", swiss)
}

private val EIGHT_NAMES = listOf(
    "Alejandro García",
    "Cristina",
    "Fernando",
    "María del Carmen",
    "Francisco Javier",
    "Inmaculada",
    "Sebastián",
    "Montserrat"
)
