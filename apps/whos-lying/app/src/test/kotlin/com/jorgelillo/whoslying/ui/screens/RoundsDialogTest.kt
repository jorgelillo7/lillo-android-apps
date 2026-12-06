package com.jorgelillo.whoslying.ui.screens

import android.app.Application
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.whoslying.domain.GameMode
import com.jorgelillo.whoslying.domain.GameSettings
import com.jorgelillo.whoslying.domain.Match
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.theme.NeonDark
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The match length dialog in setup, while a match is half played or not. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class RoundsDialogTest {
    @get:Rule
    val compose = createComposeRule()

    private val picked = mutableListOf<Int>()

    private fun openRounds(settings: GameSettings, roundsPlayed: Int) {
        compose.setContent {
            LilloTheme(NeonDark) {
                SetupScreen(
                    players = (1..4).map { "Player $it" },
                    settings = settings,
                    packs = emptyList<WordPack>(),
                    unplayed = 40 to 300,
                    onChange = { change -> picked += change(settings).rounds },
                    onPlayers = {},
                    onModesInfo = {},
                    onChoosePacks = {},
                    onStart = {},
                    onBack = {},
                    roundsPlayed = roundsPlayed
                )
            }
        }
        compose.onNodeWithTag("rounds_row").performScrollTo().performClick()
    }

    private val tenRounds = GameSettings(GameMode.ORIGINAL, rounds = 10)

    /**
     * A match half played is never ended by a settings change, so a length it has already reached
     * is shown as unavailable instead of being silently swapped for another one after the tap.
     */
    @Test
    fun theRoundsDialogDisablesTheLengthsAlreadyReached() {
        openRounds(tenRounds, roundsPlayed = 6)
        listOf(3, 5).forEach { compose.onNodeWithTag("rounds_option_$it").assertIsNotEnabled() }
        listOf(7, 10, 0).forEach { compose.onNodeWithTag("rounds_option_$it").assertIsEnabled() }
    }

    @Test
    fun aDisabledLengthPicksNothing() {
        openRounds(tenRounds, roundsPlayed = 6)
        compose.onNodeWithTag("rounds_option_5").performClick()
        assertEquals(emptyList(), picked)
        compose.onNodeWithTag("rounds_option_7").performClick()
        assertEquals(listOf(7), picked)
    }

    @Test
    fun beforeAMatchEveryLengthCanBePicked() {
        openRounds(tenRounds, roundsPlayed = 0)
        Match.ROUND_OPTIONS.forEach { compose.onNodeWithTag("rounds_option_$it").assertIsEnabled() }
    }

    @Test
    fun onceAMatchIsOverEveryLengthCanBePickedForTheNextOne() {
        openRounds(tenRounds, roundsPlayed = 10)
        Match.ROUND_OPTIONS.forEach { compose.onNodeWithTag("rounds_option_$it").assertIsEnabled() }
    }
}
