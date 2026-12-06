package com.jorgelillo.slipper

import android.content.Intent
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import com.jorgelillo.core.screenshottesting.shown
import com.jorgelillo.slipper.domain.Challenge
import com.jorgelillo.slipper.domain.Challenges
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A friend's challenge through the real MainActivity: opened from a link, played, the phone turned
 * mid-run (the same run goes on), then another link arriving during the run (back to the home, with
 * the new challenge). The game asks for a frame every frame, so the test moves Compose's clock
 * itself. One test per class: the DataStore file opens once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class ChallengeFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private fun advance() = compose.mainClock.advanceTimeBy(FRAME_STEP_MILLIS)

    private fun advanceUntilShown(tag: String) = compose.advanceUntilShown(tag, TIMEOUT, FRAME_STEP_MILLIS)

    private fun score(): Int = compose.onNodeWithTag("score").fetchSemanticsNode()
        .config[SemanticsProperties.Text].joinToString("").filter { it.isDigit() }.toInt()

    private fun shared(challenge: Challenge) =
        Intent(Intent.ACTION_SEND).setClass(ApplicationProvider.getApplicationContext(), MainActivity::class.java)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, "¿Me ganas? ${Challenges.link(challenge)}")

    @Test
    fun aChallengeRunSurvivesARotationAndANewLinkDuringARunGoesHome() {
        ActivityScenario.launch<MainActivity>(shared(Challenge(seed = 42, score = 900))).use { scenario ->
            compose.mainClock.autoAdvance = false
            advanceUntilShown("challenge_banner")
            compose.onNodeWithTag("play").performClick()
            advanceUntilShown("score")
            repeat(10) { advance() }
            val beforeTurning = score()
            assertTrue(beforeTurning > 0)

            // Turned: the challenge run goes on, it does not go back to the home.
            scenario.recreate()
            advanceUntilShown("score")
            assertFalse(compose.shown("play"), "still in the run, not on the home")
            assertTrue(score() >= beforeTurning)

            // Another friend's link while playing: the home, with that challenge.
            scenario.onActivity {
                InstrumentationRegistry.getInstrumentation()
                    .callActivityOnNewIntent(it, shared(Challenge(seed = 7, score = 1_500)))
            }
            advanceUntilShown("play")
            // Let the run fade out.
            compose.mainClock.advanceTimeBy(1_000)
            assertTrue(compose.shown("challenge_banner"))
            assertFalse(compose.shown("score"))
        }
    }

    private companion object {
        const val TIMEOUT = 60_000L
        const val FRAME_STEP_MILLIS = 100L
    }
}
