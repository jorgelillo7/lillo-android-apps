package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.unit.dp
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.designsystem.LilloThemeMode
import com.jorgelillo.core.designsystem.LocalLilloThemeMode
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.whoslying.domain.Card
import com.jorgelillo.whoslying.domain.Entry
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.GameMode
import com.jorgelillo.whoslying.domain.GameSettings
import com.jorgelillo.whoslying.domain.GuessMatch
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.domain.SampleRound
import com.jorgelillo.whoslying.domain.SeasonalPacks
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.domain.WordPacks
import com.jorgelillo.whoslying.ui.DrawStroke
import com.jorgelillo.whoslying.ui.InkColors
import com.jorgelillo.whoslying.ui.theme.Neon
import com.jorgelillo.whoslying.ui.theme.NeonDark
import com.jorgelillo.whoslying.ui.theme.NeonLight
import com.jorgelillo.whoslying.ui.theme.NightStage
import java.time.LocalDate
import kotlin.random.Random
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * The game's key screens, upright and on a short landscape screen (phones turned sideways,
 * handhelds like the AYN Thor): what used to fall below the fold shows up here in seconds.
 */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: the app's own onCreate (WorkManager, Firebase…) has no place in a screenshot.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class RoundScreensScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private val players = listOf("Ana", "Bea", "Carlos", "Dani", "Eva")
    private val pack = WordPack("places", "Places", "🗺️", listOf(Entry("Beach", listOf("Pool"))))

    private fun deal(settings: GameSettings) = Game.deal(players, settings, pack, pack.entries.first(), Random(3))

    private fun shot(
        name: String,
        dark: Boolean = true,
        beforeCapture: () -> Unit = {
        },
        content: @Composable () -> Unit
    ) = compose.captureLightDark(
        name,
        dark,
        { isDark, screen -> LilloTheme(if (isDark) NeonDark else NeonLight, screen) },
        { beforeCapture() },
        content
    )

    /** Home with a group mid-match (summary header), and a first launch (no group yet). */
    private fun home(name: String, group: HomeGroup?, dark: Boolean = true, seasonal: WordPack? = null) =
        shot(name, dark) { HomeScreen(group, {}, {}, {}, {}, {}, {}, {}, seasonal = seasonal) }

    private val christmas = SeasonalPacks.inSeason("en", LocalDate.of(2026, 12, 20)).single()

    private val group = HomeGroup(
        players,
        GameSettings(GameMode.MYSTERIOUS, rounds = 10, drawing = true),
        scores = mapOf("Bea" to 12, "Ana" to 7),
        roundsPlayed = 3
    )

    @Test
    fun homeWithGroup() {
        home("home_group", group)
        compose.onNodeWithTag("continue_match").assertExists()
        compose.onNodeWithTag("home_new_match").assertExists()
        compose.onNodeWithTag("play").assertDoesNotExist()
    }

    @Test
    fun aChaosGroupHasNoMatchToContinue() {
        compose.setContent {
            LilloTheme(NeonDark) {
                HomeScreen(group.copy(settings = group.settings.copy(mode = GameMode.CHAOS)), {
                }, {}, {}, {}, {}, {}, {})
            }
        }
        compose.onNodeWithTag("play").assertExists()
        compose.onNodeWithTag("continue_match").assertDoesNotExist()
        compose.onNodeWithTag("hero_leader").assertDoesNotExist()
    }

    /** What the reveal curtain hides, for each kind of card: told roles, a hint, no word, a journalist, Mysterious. */
    private fun secretCards(name: String) = shot(name) {
        val hinted = Card("Ana", Role.IMPOSTOR, word = null, hint = "Pool", knowsRole = true)
        val cards = listOf(
            Card("Bea", Role.CIVILIAN, "Beach", hint = null, knowsRole = true),
            hinted,
            hinted.copy(player = "Carlos", hint = null),
            Card("Dani", Role.JOURNALIST, word = null, hint = null, knowsRole = true),
            Card("Eva", Role.IMPOSTOR, "Pool", hint = null, knowsRole = false)
        )
        NightStage {
            Box(Modifier.background(Neon.RevealBackdrop).padding(12.dp)) {
                LazyVerticalGrid(
                    GridCells.Adaptive(300.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    items(cards) { SecretCard(it, compact = true) }
                }
            }
        }
    }

    /** One full-size card, as a tall phone shows it under the curtain. */
    private fun secretCard(name: String, card: Card) = shot(name) {
        NightStage {
            Box(
                Modifier.fillMaxSize().background(Neon.RevealBackdrop).padding(16.dp),
                contentAlignment = Alignment.Center
            ) {
                SecretCard(card, compact = false)
            }
        }
    }

    @Test fun secretCardCivilian() = secretCard("secret_card_civilian", Card("Bea", Role.CIVILIAN, "Beach", null, true))

    @Test fun secretCardImpostor() = secretCard("secret_card_impostor", Card("Ana", Role.IMPOSTOR, null, "Pool", true))

    @Test fun secretCardJournalist() = secretCard(
        "secret_card_journalist",
        Card("Dani", Role.JOURNALIST, null, null, true)
    )

    @Test fun secretCardMysterious() = secretCard(
        "secret_card_mysterious",
        Card("Eva", Role.IMPOSTOR, "Pool", null, false)
    )

    @Test fun secretCardsPortrait() = secretCards("secret_cards")

    /** Mysterious: an impostor's card reads exactly like a civilian's but for the word, and names no role. */
    @Test
    fun aMysteriousImpostorsCardReadsLikeACiviliansCard() {
        val card = mutableStateOf(Card("Eva", Role.CIVILIAN, "Beach", hint = null, knowsRole = false))
        compose.setContent { LilloTheme(NeonDark) { NightStage { SecretCard(card.value, compact = false) } } }
        val civilian = cardTexts()
        assertTrue("Beach" in civilian, civilian.toString())
        card.value = Card("Eva", Role.IMPOSTOR, "Pool", hint = null, knowsRole = false)
        compose.waitForIdle()
        assertEquals(civilian.map { if (it == "Beach") "Pool" else it }, cardTexts())
        compose.onNodeWithTag("secret_role").assertDoesNotExist()
        compose.onNodeWithTag("secret_hint").assertDoesNotExist()
    }

    private fun cardTexts() =
        compose.onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsProperties.Text), useUnmergedTree = true)
            .fetchSemanticsNodes()
            .flatMap { node -> node.config[SemanticsProperties.Text].map { it.text } }

    @Test
    @Config(qualifiers = "+land")
    fun secretCardsLandscape() = secretCards("secret_cards_landscape")

    @Test
    @Config(qualifiers = "+land")
    fun homeWithGroupLandscape() = home("home_group_landscape", group)

    @Test fun homeFirstLaunch() = home("home", null)

    /** A host with no group yet can try a sample round from the home. */
    private fun homeWithSample(name: String) {
        shot(name, dark = false) { HomeScreen(null, {}, {}, {}, {}, {}, {}, {}, onSampleRound = {}) }
        compose.onNodeWithTag("sample_round").assertIsDisplayed()
    }

    @Test fun homeOffersASampleRound() = homeWithSample("home_sample")

    @Test
    @Config(qualifiers = "+land")
    fun homeOffersASampleRoundLandscape() = homeWithSample("home_sample_landscape")

    /** The real first launch in December: Play, the sample round and the Christmas pack together. */
    private fun firstLaunchInDecember(name: String) = shot(name, dark = false) {
        HomeScreen(null, {}, {}, {}, {}, {}, {}, {}, seasonal = christmas, onSampleRound = {})
    }

    @Test fun homeFirstLaunchInDecember() = firstLaunchInDecember("home_first_december")

    @Test
    @Config(qualifiers = "+land")
    fun homeFirstLaunchInDecemberLandscape() {
        firstLaunchInDecember("home_first_december_landscape")
        compose.onNodeWithTag("seasonal_pack").assertDoesNotExist()
        compose.onNodeWithTag("packs_new", useUnmergedTree = true).assertExists()
    }

    @Test
    @Config(qualifiers = "+land")
    fun homeFirstLaunchLandscape() = home("home_landscape", null, dark = false)

    private val sample = SampleRound.deal(listOf("Alex", "Sam", "Maya"), WordPacks.builtIn("en"))

    /** Every step of the sample round carries the badge (the curtain hides a card, which fails the contrast check). */
    private fun sampleRound(name: String, step: SampleStep) {
        val game = if (step == SampleStep.RESULT) {
            sample.eliminate(sample.cards.single { it.role == Role.IMPOSTOR }.player)
        } else {
            sample
        }
        shot(name) { SampleRoundScreen(game, onDone = {}, start = step) }
        compose.onNodeWithTag("sample_badge").assertIsDisplayed()
    }

    @Test fun sampleRoundVote() = sampleRound("sample_vote", SampleStep.VOTE)

    @Test
    @Config(qualifiers = "+land")
    fun sampleRoundVoteLandscape() = sampleRound("sample_vote_landscape", SampleStep.VOTE)

    @Test fun sampleRoundResult() = sampleRound("sample_result", SampleStep.RESULT)

    @Test
    @Config(qualifiers = "+land")
    fun sampleRoundResultLandscape() = sampleRound("sample_result_landscape", SampleStep.RESULT)

    /** December: the Christmas pack is on the home with its "new" tag, first launch and with a group. */
    @Test
    fun homeInDecember() {
        home("home_december", null, dark = false, seasonal = christmas)
        compose.onNodeWithTag("seasonal_pack").assertIsDisplayed()
        compose.onNodeWithText("Christmas pack").assertExists()
        compose.onNodeWithText("32 words · until January 6").assertExists()
    }

    @Test
    fun homeWithGroupInDecember() = home("home_group_december", group, seasonal = christmas)

    /** No room for the note sideways: the Packs shortcut carries the tag. */
    @Test
    @Config(qualifiers = "+land")
    fun homeWithGroupInDecemberLandscape() {
        home("home_group_december_landscape", group, seasonal = christmas)
        compose.onNodeWithTag("seasonal_pack").assertDoesNotExist()
        compose.onNodeWithTag("packs_new", useUnmergedTree = true).assertExists()
    }

    @Test
    @Config(fontScale = 2f)
    fun homeWithGroupInDecemberLargestFont() =
        home("home_group_december_large_font", group, dark = false, seasonal = christmas)

    @Test
    fun packPickerInDecember() {
        shot("pack_picker_december") {
            PackPickerScreen(listOf(christmas) + WordPacks.builtIn("en"), selected = emptySet(), onNewPack = {
            }, onDone = {})
        }
        compose.onNodeWithTag("pack_new_christmas", useUnmergedTree = true).assertExists()
    }

    /** A choice of only the Christmas pack, opened after its season: every pack offered is ticked. */
    @Test
    fun aChoiceOfPacksNoLongerOfferedOpensWithEveryPack() {
        var done: Set<String>? = null
        compose.setContent {
            LilloTheme(NeonDark) {
                PackPickerScreen(WordPacks.builtIn("en"), selected = setOf("christmas"), onNewPack = {}, onDone = {
                    done = it
                })
            }
        }
        compose.onNodeWithText("All packs").assertExists()
        compose.onNodeWithTag("packs_done").performClick()
        assertEquals(emptySet(), done)
    }

    /** A pack the other phone would refuse: the share sheet says so instead of offering a link. */
    private val oversized =
        WordPack("custom-big", "Everything", "🍕", (1..501).map { Entry("Word $it") }, custom = true)

    private fun packTooBig(name: String) = shot(name) { Surface(color = Neon.Card) { PackShareContent(oversized) } }

    @Test
    fun packShareTooBig() {
        packTooBig("pack_share_too_big")
        compose.onNodeWithTag("pack_too_big").assertExists()
        compose.onNodeWithTag("pack_send").assertDoesNotExist()
        compose.onNodeWithTag("pack_qr").assertDoesNotExist()
    }

    @Test
    @Config(qualifiers = "+land")
    fun packShareTooBigLandscape() = packTooBig("pack_share_too_big_landscape")

    private fun packSendable(name: String) = shot(name) {
        Surface(color = Neon.Card) { PackShareContent(pack.copy(entries = List(3) { Entry("Beach $it") })) }
    }

    @Test
    fun aSendablePackOffersItsLinkAndQr() {
        packSendable("pack_share_sendable")
        compose.onNodeWithTag("pack_send").assertExists()
        compose.onNodeWithTag("pack_qr").assertExists()
        compose.onNodeWithTag("pack_too_big").assertDoesNotExist()
    }

    @Test
    @Config(qualifiers = "+land")
    fun packShareSendableLandscape() = packSendable("pack_share_sendable_landscape")

    @Test
    fun homeWithGroupLight() = home("home_group", group, dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun homeWithGroupLandscapeLight() = home("home_group_landscape", group, dark = false)

    @Test
    fun homeFirstLaunchLight() = home("home", null, dark = false)

    // The home is where every evening starts: it must still read with the largest text.
    @Test
    @Config(fontScale = 2f)
    fun homeWithGroupLargestFont() = home("home_group_large_font", group, dark = false)

    private fun voting(name: String, dark: Boolean = true) = shot(name, dark) {
        val game = deal(GameSettings(GameMode.MYSTERIOUS))
        VotingScreen(game, game.alive.map { it.player }.toSet(), forced = false, onConfirm = {}, onBack = {})
    }

    private fun lastChance(name: String) {
        val game = deal(GameSettings(GameMode.MYSTERIOUS, journalists = 1)).let {
            it.eliminate(it.cards.single { card -> card.role == Role.JOURNALIST }.player)
        }
        // Past the "exposed in 3, 2, 1…" countdown.
        shot(name, beforeCapture = { compose.mainClock.advanceTimeBy(3_000) }) {
            ExposeScreen(game, game.lastElimination!!, onGuess = {
                GuessMatch.WRONG
            }, onSettleGuess = {}, onContinue = {}, onGameOver = {})
        }
    }

    // Typing with the largest text: the field and its button are still reached by scrolling.
    @Test
    @Config(fontScale = 2f)
    fun lastChanceLargestFont() {
        lastChance("last_chance_large_font")
        compose.onNodeWithTag("guess").performScrollTo().assertIsDisplayed()
    }

    /** Original with the last guess on: the impostor voted out gets the same last chance as a journalist. */
    private fun impostorLastChance(name: String) {
        val game = deal(GameSettings(GameMode.ORIGINAL, impostorLastGuess = true)).let {
            it.eliminate(it.cards.single { card -> card.role == Role.IMPOSTOR }.player)
        }
        shot(name, beforeCapture = { compose.mainClock.advanceTimeBy(3_000) }) {
            ExposeScreen(game, game.lastElimination!!, onGuess = {
                GuessMatch.WRONG
            }, onSettleGuess = {}, onContinue = {}, onGameOver = {})
        }
        compose.onNodeWithTag("guess_text").assertExists()
    }

    private fun result(name: String) = shot(name) {
        // A long decoy next to a long name: the name must stay whole (a tester saw "Fr / an / co").
        val longPack = WordPack("games", "Games", "🎮", listOf(Entry("Illidan", listOf("Demon hunter of Outland"))))
        val names = listOf("Francisco Javier", "Bea", "Carlos", "Dani", "Eva")
        val game = Game.deal(names, GameSettings(), longPack, longPack.entries.first(), Random(3)).let {
            it.eliminate(it.cards.single { card -> card.role == Role.IMPOSTOR }.player)
        }
        ResultScreen(game, game.lastElimination, emptyList(), {
        }, roundsLeft = 2, {}, onReport = {}, onContinue = {}, onHome = {})
    }

    private fun ranking(name: String) = shot(name) {
        RankingScreen(
            players,
            mapOf(
                "Ana" to 15,
                "Bea" to 10,
                "Carlos" to 5
            ),
            mapOf("Ana" to 5),
            roundsLeft = 1,
            roundsPlayed = 2,
            {
            },
            {},
            {}
        )
    }

    private fun podium(name: String) = shot(name) {
        PodiumScreen(players, mapOf("Ana" to 25, "Bea" to 15, "Carlos" to 10, "Dani" to 5), {}, {}, {}, {})
    }

    @Test
    @Config(fontScale = 2f)
    fun podiumLargestFont() = podium("podium_large_font")

    /** A guess that is not the word: the group goes on or takes it, or answers the question when it is close. */
    private fun guessed(name: String, text: String, match: GuessMatch, settings: GameSettings, shown: String) {
        val game = deal(settings).let {
            it.eliminate(it.cards.first { card -> card.role != Role.CIVILIAN }.player)
        }
        shot(name, beforeCapture = {
            compose.mainClock.advanceTimeBy(3_000)
            compose.onNodeWithTag("guess_text").performScrollTo().performTextInput(text)
            compose.mainClock.advanceTimeBy(200)
            compose.onNodeWithTag("guess").performScrollTo().performClick()
            compose.mainClock.advanceTimeBy(1_000)
        }) {
            ExposeScreen(game, game.lastElimination!!, { match }, onSettleGuess = {}, onContinue = {}, onGameOver = {})
        }
        compose.onNodeWithTag(shown).assertIsDisplayed()
    }

    private val lastGuess = GameSettings(GameMode.ORIGINAL, impostorLastGuess = true)

    private fun wrongGuess(name: String) =
        guessed(name, "The seaside", GuessMatch.WRONG, lastGuess, shown = "guess_was_right")

    private fun nearlyRight(name: String) =
        guessed(name, "Bench", GuessMatch.NEARLY, lastGuess, shown = "guess_nearly_no")

    @Test
    fun nearlyRightPortrait() {
        nearlyRight("nearly_right")
        compose.onNodeWithText("“Bench”: do we count it as “Beach”?").assertExists()
    }

    @Test
    @Config(qualifiers = "+land")
    fun nearlyRightLandscape() = nearlyRight("nearly_right_landscape")

    @Test
    @Config(fontScale = 2f)
    fun nearlyRightLargestFont() = nearlyRight("nearly_right_large_font")

    /** Another impostor still in: a close guess looks like any wrong one, on the screen everybody sees. */
    @Test
    fun aCloseGuessGivesNothingAwayWhileTheRoundGoesOn() {
        guessed(
            "nearly_right_hidden",
            "Bench",
            GuessMatch.NEARLY,
            lastGuess.copy(impostors = 2),
            shown = "guess_was_right"
        )
        compose.onNodeWithText("“Bench” is not the word.").assertExists()
        compose.onNodeWithTag("keep_playing").assertExists()
        compose.onNodeWithTag("guess_nearly_yes").assertDoesNotExist()
        compose.onNodeWithText("Beach", substring = true).assertDoesNotExist()
        compose.onNodeWithText("one letter", substring = true).assertDoesNotExist()
    }

    @Test
    fun wrongGuessPortrait() = wrongGuess("wrong_guess")

    @Test
    @Config(qualifiers = "+land")
    fun wrongGuessLandscape() = wrongGuess("wrong_guess_landscape")

    @Test
    @Config(fontScale = 2f)
    fun wrongGuessLargestFont() = wrongGuess("wrong_guess_large_font")

    /** The debate with its timer and "+1 min". */
    private fun debate(name: String) = shot(name) {
        val game = deal(GameSettings())
        DebateScreen(game, game.alive.map { it.player }.toSet(), 300, {}, {}, {}, {})
    }

    @Test
    fun debatePortrait() = debate("debate")

    @Test
    @Config(qualifiers = "+land")
    fun debateLandscape() {
        debate("debate_landscape")
        compose.onNodeWithTag("timer_more").assertIsDisplayed()
    }

    @Test
    @Config(fontScale = 2f)
    fun debateLargestFont() = debate("debate_large_font")

    /** Paused, in Spanish: the longest hint the clock has, whole at 12 sp. */
    private fun debatePaused(name: String) = shot(name, beforeCapture = {
        compose.onNodeWithTag("timer").performScrollTo().performClick()
        compose.mainClock.advanceTimeBy(500)
        compose.onNodeWithTag("timer_more").performScrollTo()
        compose.mainClock.advanceTimeBy(500)
    }) {
        val game = deal(GameSettings())
        DebateScreen(game, game.alive.map { it.player }.toSet(), 300, {}, {}, {}, {})
    }

    @Test
    @Config(qualifiers = "+es-land")
    fun debatePausedLandscapeSpanish() = debatePaused("debate_paused_landscape_es")

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun debatePausedLargestFontSpanish() = debatePaused("debate_paused_large_font_es")

    @Test
    @Config(qualifiers = "es-" + FoldableQualifiers.OUTER_SIDEWAYS)
    fun debatePausedOnAFoldsOuterScreenSpanish() = debatePaused("debate_paused_fold_outer_land_es")

    private fun drawingTimed(name: String) = shot(name) {
        val game = deal(GameSettings(drawing = true))
        DrawingScreen(
            game,
            game.alive.map {
                it.player
            }.toSet(),
            remember { mutableStateListOf() },
            300,
            {},
            {},
            {},
            {}
        )
    }

    @Test
    fun drawingTimedPortrait() = drawingTimed("drawing_timer")

    @Test
    @Config(qualifiers = "+land")
    fun drawingTimedLandscape() = drawingTimed("drawing_timer_landscape")

    private fun packEditor(name: String, dark: Boolean = true) = shot(name, dark) {
        PackEditScreen(
            WordPack("c", "Class 3B", "🏫", listOf(Entry("Desk", listOf("Table")), Entry("Chalk"), Entry("Bell"))),
            isNew = false,
            onSave = {},
            onDelete = {},
            onBack = {}
        )
    }

    @Test
    fun packEditorPortraitLight() = packEditor("pack_editor", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun packEditorLandscape() = packEditor("pack_editor_landscape")

    @Test
    @Config(fontScale = 2f)
    fun packEditorLargestFont() = packEditor("pack_editor_large_font")

    @Test
    fun thePodiumMessageNamesTheWinnerAndEveryonesPoints() {
        val resources = ApplicationProvider.getApplicationContext<Application>().resources
        assertEquals(
            "🏆 Ana wins at Who's lying?\nAna 25 · Bea 15 · Carlos 0\n$PLAY_STORE_URL",
            podiumText(resources, listOf("Bea", "Ana", "Carlos"), mapOf("Ana" to 25, "Bea" to 15))
        )
        assertEquals(
            "🏆 It's a tie at Who's lying?: Ana · Bea\nBea 5 · Ana 5\n$PLAY_STORE_URL",
            podiumText(resources, listOf("Bea", "Ana"), mapOf("Ana" to 5, "Bea" to 5))
        )
    }

    /** A full list: no name field, just the "remove someone" notice. */
    private fun playersFull(name: String, dark: Boolean = true) = shot(name, dark) {
        PlayersScreen(
            (1..24).map { "Player $it" },
            onAdd = {},
            onRemove = {},
            onRename = { _, _ -> },
            fromSetup = true,
            onContinue = {},
            onBack = {}
        )
    }

    /** Setup in each mode, for a group of eight, with the counts at the cap in Mysterious. */
    private fun setup(name: String, settings: GameSettings, dark: Boolean = true) = shot(name, dark) {
        SetupScreen(
            (1..8).map { "Player $it" },
            settings,
            listOf(pack),
            40 to 300,
            onChange = {},
            onPlayers = {},
            onModesInfo = {},
            onChoosePacks = {},
            onStart = {},
            onBack = {}
        )
    }

    private val original = GameSettings(GameMode.ORIGINAL, impostors = 2, rounds = 7, discussionSeconds = 480)

    @Test fun setupOriginal() = setup("setup_original", original)

    @Test fun setupOriginalLight() = setup("setup_original", original, dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun setupOriginalLandscape() = setup("setup_original_landscape", original)

    @Test
    @Config(qualifiers = "+land")
    fun setupOriginalLandscapeLight() = setup("setup_original_landscape", original, dark = false)

    @Test
    fun setupMysteriousAtTheCap() {
        setup("setup_mysterious", GameSettings(GameMode.MYSTERIOUS, impostors = 2, journalists = 2, rounds = 7))
        compose.onNodeWithTag("cap_warning").assertExists()
        compose.onNodeWithTag("impostors_plus").assertIsNotEnabled()
    }

    /** The cap warning at the smallest and largest groups, in both modes that have one; one screen, its setup swapped. */
    private val capCase = mutableStateOf(3 to GameSettings())

    private fun capWarning(players: Int, settings: GameSettings): String {
        val first = !capStarted
        capCase.value = players to settings
        if (first) {
            capStarted = true
            compose.setContent {
                val (count, current) = capCase.value
                LilloTheme(NeonDark) {
                    SetupScreen((1..count).map { "P$it" }, current, listOf(pack), 40 to 300, {}, {}, {}, {}, {}, {})
                }
            }
        }
        compose.waitForIdle()
        compose.onNodeWithTag("impostors_plus").assertIsNotEnabled()
        return compose.onNodeWithTag("cap_warning").fetchSemanticsNode().config[SemanticsProperties.Text].joinToString()
    }

    private var capStarted = false

    @Test
    fun theCapWarningAtThreePlayersIsSingular() {
        assertEquals("Max 1 impostor for 3 players", capWarning(3, GameSettings(GameMode.ORIGINAL)))
        assertEquals(
            "Max 1 impostor or journalist for 3 players",
            capWarning(3, GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 1))
        )
    }

    @Test
    fun theCapWarningAtTwentyFourPlayersAllowsTwelve() {
        assertEquals("Max 12 impostors for 24 players", capWarning(24, GameSettings(GameMode.ORIGINAL, impostors = 12)))
        assertEquals(
            "Max 12 impostors and journalists for 24 players",
            capWarning(24, GameSettings(GameMode.MYSTERIOUS, impostors = 4, journalists = 8))
        )
    }

    @Test
    fun belowTheCapThereIsNoWarning() {
        compose.setContent {
            LilloTheme(NeonDark) {
                SetupScreen(
                    (1..15).map { "P$it" },
                    GameSettings(GameMode.MYSTERIOUS, impostors = 3, journalists = 3),
                    listOf(pack),
                    40 to 300,
                    {}, {}, {}, {}, {}, {}
                )
            }
        }
        compose.onNodeWithTag("cap_warning").assertDoesNotExist()
        compose.onNodeWithTag("journalists_plus").assertIsEnabled()
    }

    @Test
    fun setupChaosHasNoImpostorCount() {
        setup("setup_chaos", GameSettings(GameMode.CHAOS, rounds = 0, discussionSeconds = 0))
        compose.onNodeWithTag("impostors").assertDoesNotExist()
        compose.onNodeWithTag("players_row").assertExists()
    }

    private fun drawing(name: String, dark: Boolean = true) = shot(name, dark) {
        val game = Game.deal(players, GameSettings(drawing = true), pack, pack.entries.first(), Random(3))
        val strokes = remember {
            mutableStateListOf(
                DrawStroke(InkColors[4]).apply {
                    points +=
                        listOf(Offset(0.2f, 0.7f), Offset(0.5f, 0.3f), Offset(0.8f, 0.7f))
                }
            )
        }
        DrawingScreen(game, game.alive.map { it.player }.toSet(), strokes, 0, {}, {}, {}, {})
    }

    private fun colorWheel(name: String, dark: Boolean = true) = shot(name, dark) {
        // The dialog's content (a dialog is a second window, out of reach of a root capture).
        Box(Modifier.background(Neon.Card).padding(24.dp)) { ColorWheel(Color(0xFF2F6BFF), onChange = {}) }
    }

    /** The packs list before the group has made one: the invitation to make or import one. */
    @Test fun packsList() = shot("packs_list") {
        PacksScreen(WordPacks.builtIn("en"), emptyList(), onEdit = {}, onCopy = {}, onImport = {}, onBack = {})
    }

    @Test fun packsListLight() = shot("packs_list", dark = false) {
        PacksScreen(WordPacks.builtIn("en"), emptyList(), onEdit = {}, onCopy = {}, onImport = {}, onBack = {})
    }

    /** Choosing packs: every pack ticked, with "clear all" and the long-press hint. */
    private fun packPicker(name: String, dark: Boolean = true) = shot(name, dark) {
        PackPickerScreen(WordPacks.builtIn("en"), selected = emptySet(), onNewPack = {}, onDone = {})
    }

    /** Settings & info sit at the top right of the home, as every app's About, also on a short screen. */
    @Test
    @Config(qualifiers = "w891dp-h411dp-land")
    fun theHomeOpensTheSettingsFromTheTopRight() {
        var opened = 0
        compose.setContent {
            LilloTheme(NeonDark) { HomeScreen(group, {}, {}, {}, {}, {}, {}, onAbout = { opened++ }) }
        }
        compose.onNodeWithTag("about").assertIsDisplayed().performClick()
        compose.runOnIdle { assertEquals(1, opened) }
    }

    /** The settings sheet is this app's About: the look is picked there. */
    @Test
    fun theSettingsOfferTheLook() {
        val mode = mutableStateOf(LilloThemeMode.System)
        compose.setContent {
            CompositionLocalProvider(LocalLilloThemeMode provides mode) {
                LilloTheme(NeonLight) {
                    SettingsSheet(onHowTo = {}, onModes = {}, onStats = {}, onWelcome = {}, onDismiss = {})
                }
            }
        }
        compose.onNodeWithTag("theme_dark").performClick()
        compose.runOnIdle { assertEquals(LilloThemeMode.Dark, mode.value) }
    }

    @Test
    fun theModesSheetOpensFullyOnTheThreeModes() {
        compose.setContent { LilloTheme(NeonDark) { ModesSheet(onDismiss = {}) } }
        compose.onNodeWithTag("modes_sheet").assertIsDisplayed()
        // Opened expanded: the first mode's guide is on screen without dragging the sheet up.
        compose.onNodeWithText("Original").assertIsDisplayed()
        listOf("Mysterious", "Chaos").forEach { compose.onNodeWithText(it).assertExists() }
    }

    @Test fun packPickerPortrait() = packPicker("pack_picker")

    @Test
    fun packPickerPortraitLight() = packPicker("pack_picker", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun packPickerLandscapeLight() = packPicker("pack_picker_landscape", dark = false)

    @Test
    fun playersFullPortraitLight() = playersFull("players_full", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun playersFullLandscapeLight() = playersFull("players_full_landscape", dark = false)

    @Test
    fun drawingPortraitLight() = drawing("drawing", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun drawingLandscapeLight() = drawing("drawing_landscape", dark = false)

    @Test
    fun colorWheelPortraitLight() = colorWheel("color_wheel", dark = false)

    /** The round's stages keep their night colours in the light look. */
    @Test
    fun votingPortraitLight() = voting("voting", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun packPickerLandscape() = packPicker("pack_picker_landscape")

    @Test fun playersFullPortrait() = playersFull("players_full")

    @Test
    @Config(qualifiers = "+land")
    fun playersFullLandscape() = playersFull("players_full_landscape")

    @Test fun drawingPortrait() = drawing("drawing")

    @Test
    @Config(qualifiers = "+land")
    fun drawingLandscape() = drawing("drawing_landscape")

    @Test fun colorWheelPortrait() = colorWheel("color_wheel")

    @Test
    @Config(qualifiers = "+land")
    fun colorWheelLandscape() = colorWheel("color_wheel_landscape")

    @Test fun votingPortrait() = voting("voting")

    @Test
    @Config(qualifiers = "+land")
    fun votingLandscape() = voting("voting_landscape")

    @Test fun journalistLastChancePortrait() = lastChance("journalist_last_chance")

    @Test
    @Config(qualifiers = "+land")
    fun journalistLastChanceLandscape() = lastChance("journalist_last_chance_landscape")

    @Test fun impostorLastChancePortrait() = impostorLastChance("impostor_last_chance")

    @Test
    @Config(qualifiers = "+land")
    fun impostorLastChanceLandscape() = impostorLastChance("impostor_last_chance_landscape")

    @Test fun resultPortrait() = result("result")

    @Test
    @Config(qualifiers = "+land")
    fun resultLandscape() = result("result_landscape")

    /** A 10" tablet sideways: the word, the hint and the impostor side by side, all above the buttons. */
    @Test
    @Config(qualifiers = "w1280dp-h800dp-land")
    fun resultTabletLandscape() {
        result("result_tablet_landscape")
        compose.onNodeWithTag("result_facts_row").assertExists()
        // The facts row comes first; "Impostor" also labels a role further down.
        compose.onAllNodesWithText("Impostor")[0].assertIsDisplayed()
    }

    @Test fun rankingPortrait() = ranking("ranking")

    @Test
    @Config(qualifiers = "+land")
    fun rankingLandscape() = ranking("ranking_landscape")

    @Test fun podiumPortrait() = podium("podium")

    @Test
    @Config(qualifiers = "+land")
    fun podiumLandscape() = podium("podium_landscape")

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER)
    fun homeWithGroupOnAFoldsOuterScreen() = home("home_group_fold_outer", group)

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_WIDE)
    fun homeWithGroupOnAWideInnerScreen() = home("home_group_fold_wide", group)

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun debateOnAFoldsOuterScreenSideways() = debate("debate_fold_outer_land")

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun podiumOnAFoldsOuterScreenSideways() = podium("podium_fold_outer_land")

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun votingOnASquareInnerScreen() = voting("voting_fold_square")
}
