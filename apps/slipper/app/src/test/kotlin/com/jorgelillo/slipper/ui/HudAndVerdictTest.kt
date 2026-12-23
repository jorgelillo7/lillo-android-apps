package com.jorgelillo.slipper.ui

import android.app.Application
import android.content.Intent
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasAnyDescendant
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.core.content.IntentCompat
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.GameConfig
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.game.Hud
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.home.HomeScreen
import com.jorgelillo.slipper.ui.over.GameOverScreen
import com.jorgelillo.slipper.ui.over.RunResult
import com.jorgelillo.slipper.ui.theme.KitchenLight
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Small behaviours of the HUD and the result screen that a picture would not pin down. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class HudAndVerdictTest {
    @get:Rule
    val compose = createComposeRule()

    private fun banner(time: Double): Boolean {
        compose.setContent {
            LilloTheme(KitchenLight) {
                Hud({ World(seed = 1, time = time) }, target = 900, daily = false, sprites = rememberGameSprites())
            }
        }
        return compose.onAllNodes(hasTestTag("banner")).fetchSemanticsNodes().isNotEmpty()
    }

    /**
     * The challenge banner is a start-of-run reminder, like the jump hint: once the run is going it
     * only covers the action.
     */
    @Test
    fun theChallengeBannerShowsAtTheStart() {
        assertTrue(banner(time = 1.0), "shown at the start")
    }

    @Test
    fun theChallengeBannerIsGoneOnceTheHintIs() {
        assertEquals(false, banner(time = 20.0))
    }

    /** A timed power-up reads by its name and by the length of its bar, not by colour alone. */
    @Test
    fun aTimedPowerUpShowsItsNameAndABarThatDrains() {
        val quarter = World(seed = 1, tupper = GameConfig.TUPPER_TIME / 4)
        compose.setContent {
            LilloTheme(KitchenLight) {
                Hud({ quarter }, target = null, daily = false, sprites = rememberGameSprites())
            }
        }
        val name = ApplicationProvider.getApplicationContext<Application>().getString(R.string.pop_tupper)
        compose.onNodeWithTag("power_tupper").assertTextEquals(name)
        val bar = compose.onNodeWithTag("power_bar_tupper").fetchSemanticsNode()
            .config[SemanticsProperties.ProgressBarRangeInfo]
        assertEquals(0.25f, bar.current, 0.01f)
        assertEquals(false, compose.onAllNodes(hasTestTag("power_skates")).fetchSemanticsNodes().isNotEmpty())
    }

    /** The result screen's verdict for a run of [score], or null when it shows none. */
    private fun verdict(score: Int, previousBest: Int, challenge: Int?): String? {
        val result = RunResult(
            score = score,
            previousBest = previousBest,
            croquetas = 3,
            nearMisses = 1,
            daily = false,
            unlocked = null,
            croquetasToNext = null
        )
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameOverScreen(result, com.jorgelillo.slipper.domain.SlipperSkin.CLASSIC, challenge, {}, {}, {})
            }
        }
        val nodes = compose.onAllNodes(hasTestTag("verdict")).fetchSemanticsNodes()
        return nodes.singleOrNull()?.config?.get(SemanticsProperties.Text)?.joinToString("")
    }

    private fun text(id: Int, vararg args: Any): String =
        ApplicationProvider.getApplicationContext<Application>().getString(id, *args)

    @Test
    fun aScoreEqualToTheChallengeIsATie() {
        assertEquals(text(R.string.challenge_tie), verdict(score = 1310, previousBest = 100, challenge = 1310))
    }

    @Test
    fun aScoreAboveTheChallengeBeatsIt() {
        assertEquals(text(R.string.challenge_won), verdict(score = 1311, previousBest = 5_000, challenge = 1310))
    }

    @Test
    fun aScoreBelowTheChallengeNamesItsScore() {
        assertEquals(
            text(R.string.challenge_lost, formatScore(1310)),
            verdict(score = 900, previousBest = 100, challenge = 1310)
        )
    }

    @Test
    fun withoutAChallengeABetterScoreThanTheBestIsARecord() {
        assertEquals(text(R.string.new_record), verdict(score = 1310, previousBest = 100, challenge = null))
    }

    @Test
    fun theFirstRunSetsNoRecord() {
        assertNull(verdict(score = 1310, previousBest = 0, challenge = null))
    }

    @Test
    fun aScoreBelowTheBestHasNoVerdict() {
        assertNull(verdict(score = 90, previousBest = 100, challenge = null))
    }

    /** The test tags shown for an outfit unlocked by the run, while the kid wears [wearing]. */
    private fun outfitRow(wearing: com.jorgelillo.slipper.domain.KidSkin): Pair<Boolean, Boolean> {
        val result = RunResult(
            score = 500,
            previousBest = 900,
            croquetas = 3,
            nearMisses = 0,
            daily = false,
            unlocked = null,
            croquetasToNext = null,
            outfit = com.jorgelillo.slipper.domain.KidSkin.PAJAMAS
        )
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameOverScreen(
                    result,
                    com.jorgelillo.slipper.domain.SlipperSkin.CLASSIC,
                    challenge = null,
                    {},
                    {},
                    {},
                    kidSkin = wearing
                )
            }
        }
        fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()
        return shown("wear_outfit") to shown("wearing_outfit")
    }

    @Test
    fun anUnlockedOutfitNotWornOffersWearIt() {
        assertEquals(true to false, outfitRow(wearing = com.jorgelillo.slipper.domain.KidSkin.CLASSIC))
    }

    @Test
    fun anUnlockedOutfitAlreadyWornSaysSo() {
        assertEquals(false to true, outfitRow(wearing = com.jorgelillo.slipper.domain.KidSkin.PAJAMAS))
    }

    private fun tipShown(tip: PowerKind?, world: World = World(seed = 1)): Boolean {
        compose.setContent {
            LilloTheme(KitchenLight) {
                Hud({ world }, target = null, daily = false, sprites = rememberGameSprites(), tip = tip)
            }
        }
        return compose.onAllNodes(hasTestTag("power_tip")).fetchSemanticsNodes().isNotEmpty()
    }

    /** A power-up met for the first time is explained in words, so what it does never has to be guessed. */
    @Test
    fun aPowerUpMetForTheFirstTimeIsExplained() {
        assertTrue(tipShown(PowerKind.TUPPER), "the tip shows")
        compose.onNode(hasTestTag("power_tip") and hasAnyDescendant(hasText(text(R.string.tip_tupper)))).assertExists()
    }

    @Test
    fun aPowerUpAlreadyExplainedShowsNoTip() {
        assertEquals(false, tipShown(tip = null))
    }

    @Test
    fun theTipGivesWayOnceTheRunIsOver() {
        assertEquals(false, tipShown(PowerKind.SKATES, World(seed = 1, caught = true)))
    }

    /** The result's slipper unlock: the tags shown while the kid wears [wearing]. */
    private fun slipperRow(wearing: SlipperSkin): Pair<Boolean, Boolean> {
        val result = RunResult(
            score = 500,
            previousBest = 900,
            croquetas = 3,
            nearMisses = 0,
            daily = false,
            unlocked = SlipperSkin.CHECKED,
            croquetasToNext = null
        )
        compose.setContent {
            LilloTheme(KitchenLight) { GameOverScreen(result, wearing, challenge = null, {}, {}, {}) }
        }
        fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()
        return shown("wear") to shown("wearing")
    }

    @Test
    fun anUnlockedSlipperNotWornOffersWearIt() {
        assertEquals(true to false, slipperRow(wearing = SlipperSkin.CLASSIC))
    }

    @Test
    fun anUnlockedSlipperAlreadyWornSaysSo() {
        assertEquals(false to true, slipperRow(wearing = SlipperSkin.CHECKED))
    }

    private fun skinsNextLine(unlocked: SlipperSkin?, croquetasToNext: Int?): Boolean {
        val result = RunResult(
            score = 500,
            previousBest = 900,
            croquetas = 3,
            nearMisses = 0,
            daily = false,
            unlocked = unlocked,
            croquetasToNext = croquetasToNext
        )
        compose.setContent {
            LilloTheme(KitchenLight) { GameOverScreen(result, SlipperSkin.CLASSIC, challenge = null, {}, {}, {}) }
        }
        val line = ApplicationProvider.getApplicationContext<Application>().resources
            .getQuantityString(R.plurals.skin_next, 7, 7)
        return compose.onAllNodes(hasText(line)).fetchSemanticsNodes().isNotEmpty()
    }

    /** The result tells how many croquetas the next slipper still needs, until one is unlocked or none is left. */
    @Test
    fun theResultCountsTheCroquetasToTheNextSlipper() {
        assertTrue(skinsNextLine(unlocked = null, croquetasToNext = 7), "7 to go")
    }

    @Test
    fun noCountShowsWhenASlipperWasJustUnlockedOrNoneIsLeft() {
        assertEquals(false, skinsNextLine(unlocked = SlipperSkin.CHECKED, croquetasToNext = 7))
    }

    @Test
    fun noCountShowsWhenNoSlipperIsLeftToUnlock() {
        assertEquals(false, skinsNextLine(unlocked = null, croquetasToNext = null))
    }

    private fun otherVersionNote(sameRun: Boolean): Boolean {
        compose.setContent {
            LilloTheme(KitchenLight) {
                HomeScreen(
                    Saved(),
                    today = 20_000,
                    challenge = 900,
                    challengeSameRun = sameRun,
                    onPlay = {},
                    onDaily = {},
                    onDismissChallenge = {},
                    onSkin = {},
                    onKidSkin = {},
                    onRecetario = {},
                    onToggleSound = {},
                    onAbout = {}
                )
            }
        }
        return compose.onAllNodes(hasTestTag("challenge_other_version")).fetchSemanticsNodes().isNotEmpty()
    }

    @Test
    fun aChallengeFromAnotherVersionIsNotedOnTheHome() {
        assertTrue(otherVersionNote(sameRun = false))
    }

    @Test
    fun aChallengeFromThisVersionHasNoNote() {
        assertEquals(false, otherVersionNote(sameRun = true))
    }

    private fun notPlayedMark(saved: Saved): Boolean {
        compose.setContent {
            LilloTheme(KitchenLight) { HomeScreen(saved, today = 20_000, challenge = null, {}, {}, {}, {}, {}, {}) }
        }
        return compose.onAllNodes(hasTestTag("daily_not_played")).fetchSemanticsNodes().isNotEmpty()
    }

    @Test
    fun theRunOfTheDayIsMarkedUntilPlayedToday() {
        assertTrue(notPlayedMark(Saved(dailyDay = 19_999, dailyBest = 500)), "played yesterday: marked")
    }

    @Test
    fun theRunOfTheDayPlayedTodayIsNotMarked() {
        assertEquals(false, notPlayedMark(Saved(dailyDay = 20_000, dailyBest = 500)))
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun theRunOfTheDayResultSharesAPictureWithTheLink() {
        val result = RunResult(
            score = 1310,
            previousBest = 100,
            croquetas = 3,
            nearMisses = 1,
            daily = true,
            unlocked = null,
            croquetasToNext = null,
            day = 20_000
        )
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameOverScreen(
                    result,
                    com.jorgelillo.slipper.domain.SlipperSkin.CLASSIC,
                    challenge = null,
                    {},
                    {},
                    {},
                    pictureMessage = { "beat me https://example.test" }
                )
            }
        }
        assertEquals(false, compose.onAllNodes(hasTestTag("challenge_friend")).fetchSemanticsNodes().isNotEmpty())
        compose.onNodeWithTag("share_daily").performClick()

        val app = ApplicationProvider.getApplicationContext<Application>()
        // The picture is painted off the main thread; the share sheet opens once it is written.
        var chooser: Intent? = null
        compose.waitUntil(PICTURE_TIMEOUT) {
            chooser = chooser ?: Shadows.shadowOf(app).nextStartedActivity
            chooser != null
        }
        val send = IntentCompat.getParcelableExtra(chooser!!, Intent.EXTRA_INTENT, Intent::class.java)!!
        assertEquals("image/png", send.type)
        assertEquals("beat me https://example.test", send.getStringExtra(Intent.EXTRA_TEXT))
        assertTrue(app.cacheDir.resolve("shared/slipper-run.png").length() > 0, "the picture is written")
    }

    private fun offers(
        result: RunResult,
        challenge: Int? = null,
        canChallenge: Boolean = true
    ): Pair<Boolean, Boolean> {
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameOverScreen(result, SlipperSkin.CLASSIC, challenge, {}, {}, {}, canChallenge = canChallenge)
            }
        }
        fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()
        return shown("share_daily") to shown("challenge_friend")
    }

    private val recordRun =
        RunResult(1310, 100, 3, 1, daily = false, unlocked = null, croquetasToNext = null, day = 20_000)

    @Test
    fun aRecordIsSharedAsAPicture() = assertEquals(true to false, offers(recordRun))

    @Test
    fun aRunThatIsNoRecordIsSentAsAChallenge() =
        assertEquals(false to true, offers(recordRun.copy(previousBest = 2_000)))

    @Test
    fun aRecordAgainstAFriendIsAnsweredWithTheChallenge() =
        assertEquals(false to true, offers(recordRun, challenge = 900))

    @Test
    fun aLessonsRecordIsNotShared() = assertEquals(false to false, offers(recordRun, canChallenge = false))

    @Test
    fun theErrandsAreNotOnTheHomeBeforeTheFirstRun() {
        compose.setContent {
            LilloTheme(KitchenLight) { HomeScreen(Saved(), today = 20_000, challenge = null, {}, {}, {}, {}, {}, {}) }
        }
        assertTrue(compose.onAllNodes(hasTestTag("errands")).fetchSemanticsNodes().isEmpty())
    }

    private companion object {
        const val PICTURE_TIMEOUT = 10_000L
    }
}
