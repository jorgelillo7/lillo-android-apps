package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.home.HomeScreen
import com.jorgelillo.tournaments.ui.home.ReplaceCard
import com.jorgelillo.tournaments.ui.stats.StatsScreen
import com.jorgelillo.tournaments.ui.theme.Arena
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.theme.ArenaLight
import com.jorgelillo.tournaments.ui.tournament.ShareContent
import com.jorgelillo.tournaments.ui.tournament.TournamentScreen
import kotlin.random.Random
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: the app's own onCreate (WorkManager, Firebase…) has no place in a screenshot.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class TournamentScreensScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    /** An 8-player knockout played to the end: the first player listed wins every match 2-1. */
    private val cup: Tournament = run {
        var t = Tournaments.create(
            "cup",
            "Friday Magic",
            20_400,
            listOf("Alex", "Sam", "Jordan", "Taylor", "Morgan", "Casey", "Riley", "Jamie"),
            Format.ELIMINATION,
            random = Random(1)
        )
        while (Tournaments.pending(t).isNotEmpty()) t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1)
        t
    }

    /** A Swiss league with one result in: "in progress" next to the finished cup on the home screen. */
    private val league: Tournament = Tournaments.create(
        "league",
        "Office ping-pong",
        20_410,
        listOf("Chris", "Robin", "Max", "Kim", "Lee", "Pat"),
        Format.SWISS,
        random = Random(2)
    ).let { Tournaments.record(it, Tournaments.pending(it).first(), 2, 0) }
    private val library = Library(listOf(cup, league))

    private fun shot(name: String, dark: Boolean = true, content: @Composable () -> Unit) =
        compose.captureLightDark(name, dark, { isDark, screen ->
            LilloTheme(if (isDark) ArenaDark else ArenaLight, screen)
        }, content = content)

    private fun home(name: String, dark: Boolean = true) = shot(name, dark) { HomeScreen(library, {}, {}, {}, {}, {}) }

    /** A tournament the other phone would refuse: the sheet says so and keeps the image and CSV. */
    private val unsendable = cup.copy(matches = cup.matches.map { it.copy(comment = "x".repeat(81)) })

    private fun shareTooBig(name: String) = shot(name) {
        Surface(color = Arena.Raised) { ShareContent(unsendable, exporting = false, onExportImage = {}) }
    }

    @Test
    fun shareTooBigPortrait() {
        shareTooBig("share_too_big")
        compose.onNodeWithTag("share_too_big").assertExists()
        compose.onNodeWithTag("send_link").assertDoesNotExist()
        compose.onNodeWithTag("qr").assertDoesNotExist()
        compose.onNodeWithTag("share_image").assertExists()
    }

    @Test
    @Config(qualifiers = "+land")
    fun shareTooBigLandscape() = shareTooBig("share_too_big_landscape")

    private fun shareSendable(name: String) = shot(name) {
        Surface(color = Arena.Raised) { ShareContent(cup, exporting = false, onExportImage = {}) }
    }

    @Test
    fun aSendableTournamentOffersItsLinkAndQr() {
        shareSendable("share_sendable")
        compose.onNodeWithTag("send_link").assertExists()
        compose.onNodeWithTag("qr").assertExists()
        compose.onNodeWithTag("share_too_big").assertDoesNotExist()
    }

    @Test
    @Config(qualifiers = "+land")
    fun shareSendableLandscape() = shareSendable("share_sendable_landscape")

    private fun tournament(name: String, dark: Boolean = true, t: Tournament = cup) =
        shot(name, dark) { TournamentScreen(t, {}, {}, {}) }

    private fun stats(name: String, dark: Boolean = true) = shot(name, dark) { StatsScreen(library) {} }

    /** Eight players, the first round half played: a phone opens the bracket on that round. */
    private val openCup: Tournament = Tournaments.create(
        "open",
        "Friday Magic",
        20_400,
        listOf("Ann", "Bob", "Cat", "Dan", "Eve", "Fay", "Gus", "Hal"),
        Format.ELIMINATION,
        random = Random(1)
    ).let { t -> Tournaments.pending(t).take(2).fold(t) { acc, m -> Tournaments.record(acc, m, 2, 1) } }

    @Test
    fun homePortraitLight() = home("home", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscapeLight() = home("home_landscape", dark = false)

    @Test
    fun tournamentPortraitLight() = tournament("tournament", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun tournamentLandscapeLight() = tournament("tournament_landscape", dark = false)

    @Test
    fun bracketRoundByRound() = tournament("bracket_rounds", t = openCup)

    @Test
    fun bracketRoundByRoundLight() = tournament("bracket_rounds", dark = false, t = openCup)

    @Test
    @Config(qualifiers = "+land")
    fun bracketFittedInLandscape() = tournament("bracket_fit_landscape", dark = false, t = openCup)

    @Test
    fun aPhoneUprightOpensTheBracketOnTheRoundBeingPlayed() {
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(openCup, {}, {}, {}) } }
        compose.onNodeWithTag("bracket_rounds").assertExists()
        compose.onNodeWithTag("bracket").assertDoesNotExist()
        compose.onNodeWithTag("round_1").assertIsSelected()
        (0..3).forEach { compose.onNodeWithTag("card_1_$it").assertExists() }
    }

    @Test
    fun aPhoneUprightOpensTheBracketOnTheNextRoundOnceOneIsComplete() {
        val semis = openCup.let { t ->
            Tournaments.pending(t).filter { it.round == 1 }.fold(t) { acc, m -> Tournaments.record(acc, m, 2, 1) }
        }
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(semis, {}, {}, {}) } }
        compose.onNodeWithTag("round_2").assertIsSelected()
        (0..1).forEach { compose.onNodeWithTag("card_2_$it").assertExists() }
    }

    @Test
    @Config(qualifiers = "+land")
    fun landscapeShowsTheWholeBracketFitted() {
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(openCup, {}, {}, {}) } }
        compose.onNodeWithTag("bracket").assertExists()
        compose.onNodeWithTag("bracket_rounds").assertDoesNotExist()
    }

    @Test
    fun statsPortraitLight() = stats("stats", dark = false)

    @Test fun homePortrait() = home("home")

    /** First launch: the summary invites to make the first tournament. */
    @Test fun homeEmpty() = shot("home_empty") { HomeScreen(Library(emptyList()), {}, {}, {}, {}, {}) }

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscape() = home("home_landscape")

    @Test fun tournamentPortrait() = tournament("tournament")

    @Test
    @Config(qualifiers = "+land")
    fun tournamentLandscape() = tournament("tournament_landscape")

    /** Tablet in landscape: the matches and the bracket side by side. */
    @Test
    @Config(qualifiers = RobolectricDeviceQualifiers.MediumTablet)
    fun tournamentTablet() = tournament("tournament_tablet")

    @Test
    @Config(qualifiers = RobolectricDeviceQualifiers.MediumTablet)
    fun aTabletInLandscapeShowsTheMatchesBesideTheBracket() {
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(cup, {}, {}, {}) } }
        compose.onNodeWithTag("matches").assertExists()
        compose.onNodeWithTag("bracket").assertExists()
    }

    @Test
    @Config(qualifiers = TABLET_UPRIGHT)
    fun aTabletUprightShowsOneTabAtATime() {
        compose.setContent { LilloTheme(ArenaDark) { TournamentScreen(cup, {}, {}, {}) } }
        compose.onNodeWithTag("bracket").assertExists()
        compose.onNodeWithTag("matches").assertDoesNotExist()
    }

    /** Tablet upright: not wide enough for two panes, the phone layout. */
    @Test
    @Config(qualifiers = TABLET_UPRIGHT)
    fun tournamentTabletUpright() = tournament("tournament_tablet_upright")

    @Test fun statsPortrait() = stats("stats")

    @Test
    @Config(qualifiers = "+land")
    fun statsLandscape() = stats("stats_landscape")

    /** A link with a newer copy of the cup: played in the link against played on this phone. */
    private fun replace(name: String) = shot(name) {
        val here = cup.copy(
            matches = cup.matches.map { if (it.isBye) it else it.copy(winsA = 0, winsB = 0, draw = false) },
            revision = 0
        )
        ReplaceCard(PendingReplace(cup, here), {}, {})
    }

    @Test
    fun replaceDialog() = replace("replace_dialog")

    @Test
    @Config(qualifiers = "+land")
    fun replaceDialogLandscape() = replace("replace_dialog_landscape")

    /** Beside the matches the square screen leaves 400dp: the bracket reads one round at a time, not as a thumbnail. */
    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun aSquareInnerScreenReadsTheBracketRoundByRound() {
        tournament("tournament_fold_square")
        compose.onNodeWithTag("matches").assertExists()
        compose.onNodeWithTag("bracket_rounds").assertExists()
    }

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_WIDE)
    fun tournamentOnAWideInnerScreen() = tournament("tournament_fold_wide")

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER)
    fun homeOnAFoldsOuterScreen() = home("home_fold_outer")
}

/** A 10-inch tablet held upright (800dp wide: below the two-pane width). */
private const val TABLET_UPRIGHT = "w800dp-h1280dp-xlarge-port-xhdpi"
