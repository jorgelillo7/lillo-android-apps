package com.jorgelillo.slipper.ui

import android.app.Application
import android.content.Intent
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasTestTag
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
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.game.Hud
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.home.HomeScreen
import com.jorgelillo.slipper.ui.over.GameOverScreen
import com.jorgelillo.slipper.ui.over.RunResult
import com.jorgelillo.slipper.ui.theme.KitchenLight
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Small behaviours of the HUD and the result screen that a picture would not pin down. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], application = Application::class)
class HudAndVerdictTest {
    @get:Rule
    val compose = createComposeRule()

    private fun banner(time: Double): Boolean {
        compose.setContent {
            LilloTheme(KitchenLight) {
                Hud(World(seed = 1, time = time), target = 900, daily = false, sprites = rememberGameSprites())
            }
        }
        return compose.onAllNodes(hasTestTag("banner")).fetchSemanticsNodes().isNotEmpty()
    }

    /**
     * The challenge banner is a start-of-run reminder, like the jump hint: once the run is going it
     * only covers the action.
     */
    @Test
    fun theChallengeBannerShowsAtTheStartAndHidesAfterTheHint() {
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
                Hud(quarter, target = null, daily = false, sprites = rememberGameSprites())
            }
        }
        val name = ApplicationProvider.getApplicationContext<Application>().getString(R.string.pop_tupper)
        compose.onNodeWithTag("power_tupper").assertTextEquals(name)
        val bar = compose.onNodeWithTag("power_bar_tupper").fetchSemanticsNode()
            .config[SemanticsProperties.ProgressBarRangeInfo]
        assertEquals(0.25f, bar.current, 0.01f)
        assertEquals(false, compose.onAllNodes(hasTestTag("power_skates")).fetchSemanticsNodes().isNotEmpty())
    }

    @Test
    fun aScoreEqualToTheChallengeIsATie() {
        val result = RunResult(
            score = 1310,
            previousBest = 100,
            croquetas = 3,
            nearMisses = 1,
            daily = false,
            unlocked = null,
            croquetasToNext = null
        )
        compose.setContent {
            LilloTheme(KitchenLight) {
                GameOverScreen(result, com.jorgelillo.slipper.domain.SlipperSkin.CLASSIC, challenge = 1310, {}, {}, {})
            }
        }
        val tie = ApplicationProvider.getApplicationContext<Application>().getString(R.string.challenge_tie)
        compose.onNodeWithTag("verdict").assertTextEquals(tie)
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
                    dailyMessage = { "beat me https://example.test" }
                )
            }
        }
        assertEquals(false, compose.onAllNodes(hasTestTag("challenge_friend")).fetchSemanticsNodes().isNotEmpty())
        compose.onNodeWithTag("share_daily").performClick()

        val app = ApplicationProvider.getApplicationContext<Application>()
        val chooser = Shadows.shadowOf(app).nextStartedActivity
        val send = IntentCompat.getParcelableExtra(chooser, Intent.EXTRA_INTENT, Intent::class.java)!!
        assertEquals("image/png", send.type)
        assertEquals("beat me https://example.test", send.getStringExtra(Intent.EXTRA_TEXT))
        assertTrue(app.cacheDir.resolve("shared/run-of-the-day.png").length() > 0, "the picture is written")
    }
}
