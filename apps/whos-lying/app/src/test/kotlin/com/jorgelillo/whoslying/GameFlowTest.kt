package com.jorgelillo.whoslying

import android.view.View
import android.view.ViewGroup
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeUp
import androidx.lifecycle.ViewModelProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import com.jorgelillo.core.screenshottesting.shown
import com.jorgelillo.core.screenshottesting.tapTag
import com.jorgelillo.whoslying.domain.GameSettings
import com.jorgelillo.whoslying.domain.Outcome
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.ui.GameViewModel
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

/**
 * One whole game through the real app on the JVM, like tools/smoke_test.sh on an emulator but in
 * seconds: welcome, players, setup, the pass-the-phone reveal, countdown, debate, vote, exposure,
 * result. Taps go by test tag, as on the emulator.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class GameFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun tap(tag: String) = compose.tapTag(tag, TIMEOUT)

    /** The app's own ViewModel, to vote for whoever got the impostor card. */
    private fun viewModel(): GameViewModel {
        val activity = compose.activity
        val factory = GameViewModel.factory((activity.application as WhosLyingApplication).repository, "en")
        return ViewModelProvider(activity, factory)["game-en", GameViewModel::class.java]
    }

    /** Welcome, three players, setup and Start: the first card waits to be revealed. */
    private fun startAGameOfThree() {
        tap("welcome_ok")
        tap("play")
        listOf("Ana", "Bea", "Carlos").forEach { name ->
            compose.onNodeWithTag("player_name").performTextInput(name)
            compose.onNodeWithTag("player_name").performImeAction()
        }
        // "Continue" turns on once the third player is saved, off the UI thread: tapping it before
        // that lands taps a disabled button and the game never starts.
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.players?.size == 3 }
        tap("continue")
        tap("start")
    }

    /** Pass the phone: each player slides the curtain up, reads the card and hides it. */
    private fun revealEveryCard() = repeat(3) {
        compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
        compose.onNodeWithTag("tap_to_reveal").performTouchInput { swipeUp() }
        tap("hide")
    }

    /** From the debate (after the 3-2-1 countdown), votes out the only impostor: the result shows. */
    private fun voteOutTheImpostor() {
        tap("go_vote")
        val impostor = viewModel().game.value!!.cards.single { it.role == Role.IMPOSTOR }.player
        tap("vote_$impostor")
        tap("confirm_vote")
        // "Exposed in 3, 2, 1…", then straight to the result: catching the only impostor ends the game.
        compose.waitUntilExactlyOneExists(hasTestTag("result_title"), TIMEOUT)
    }

    private fun pressBack() = compose.runOnUiThread { compose.activity.onBackPressedDispatcher.onBackPressed() }

    @Test
    fun aWholeGameEndsWithTheImpostorCaught() {
        startAGameOfThree()
        revealEveryCard()
        voteOutTheImpostor()
        assertEquals(Outcome.CiviliansWin, viewModel().game.value!!.outcome)
    }

    /** Back (or the arrow) in a round asks; so does "End and reveal", next to the Vote button. */
    @Test
    fun leavingARoundOrEndingItAsksFirst() {
        startAGameOfThree()
        compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
        pressBack()
        tap("leave_round_cancel")
        revealEveryCard()
        compose.waitUntilExactlyOneExists(hasTestTag("go_vote"), TIMEOUT)

        tap("reveal_all")
        tap("reveal_all_confirm_cancel")
        assertFalse(viewModel().game.value!!.isOver)
        pressBack()
        tap("leave_round_cancel")
        compose.onNodeWithTag("go_vote").assertExists()

        tap("reveal_all")
        tap("reveal_all_confirm")
        compose.waitUntilExactlyOneExists(hasTestTag("result_title"), TIMEOUT)
        assertEquals(Outcome.EndedEarly, viewModel().game.value!!.outcome)
    }

    @Test
    fun aRoundLeftOnPurposeGoesBackToSetup() {
        startAGameOfThree()
        compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
        pressBack()
        tap("leave_round")
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
    }

    /** Time runs out with the question open: leaving still goes to setup, not back to the debate. */
    @Test
    fun aRoundLeftAsTimeRunsOutGoesBackToSetup() {
        startAGameOfThree()
        revealEveryCard()
        compose.waitUntilExactlyOneExists(hasTestTag("timer"), TIMEOUT)
        pressBack()
        compose.waitUntilExactlyOneExists(hasTestTag("leave_round"), TIMEOUT)
        compose.mainClock.autoAdvance = false
        // "Time's up!" slides in over the debate, whose question is still there for a moment.
        compose.advanceUntilShown("time_up", TIMEOUT * 10, 16)
        compose.onNodeWithTag("leave_round").performSemanticsAction(SemanticsActions.OnClick)
        compose.mainClock.autoAdvance = true
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
        compose.onNodeWithTag("go_vote").assertDoesNotExist()
    }

    /** The phone lies on the table through the discussion: it must not lock before the vote. */
    @Test
    fun theScreenStaysOnDuringARoundAndNotAfterIt() {
        startAGameOfThree()
        compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
        assertTrue(staysOn())
        revealEveryCard()
        compose.waitUntilExactlyOneExists(hasTestTag("timer"), TIMEOUT)
        compose.waitForIdle()
        assertTrue(staysOn())
        voteOutTheImpostor()
        compose.waitForIdle()
        assertFalse(staysOn())
    }

    private fun staysOn(): Boolean {
        fun View.anyKeepsOn(): Boolean =
            keepScreenOn || (this is ViewGroup && (0 until childCount).any { getChildAt(it).anyKeepsOn() })
        return compose.runOnUiThread { compose.activity.window.decorView.anyKeepsOn() }
    }

    /** The store capture script relies on it: back from a result is setup, ready for the next game. */
    @Test
    fun backFromAResultIsSetup() {
        aWholeGameEndsWithTheImpostorCaught()
        pressBack()
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
    }

    @Test
    fun aHalfPlayedMatchContinuesFromTheHome() {
        aWholeGameEndsWithTheImpostorCaught()
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 1 }
        tap("home")
        // The next round starts straight from the home: no setup in between.
        tap("continue_match")
        compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
        assertEquals(1, viewModel().saved.value?.roundsPlayed)
    }

    /** A match continued from the home ends on the podium, whose New match opens setup from zero. */
    @Test
    fun aMatchContinuedFromTheHomePlaysToThePodium() {
        aWholeGameEndsWithTheImpostorCaught()
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 1 }
        compose.runOnUiThread { viewModel().updateSettings { it.copy(rounds = 2) } }
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.settings?.rounds == 2 }
        tap("home")
        tap("continue_match")
        revealEveryCard()
        voteOutTheImpostor()
        tap("see_winner")
        tap("new_match")
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
        compose.onNodeWithTag("podium_title").assertDoesNotExist()
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 0 }
        assertEquals(emptyMap(), viewModel().saved.value?.scores)
    }

    /** Back from the result of a round continued from the home is setup, as in a match started there. */
    @Test
    fun backFromAContinuedRoundsResultIsSetup() {
        aWholeGameEndsWithTheImpostorCaught()
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 1 }
        tap("home")
        tap("continue_match")
        revealEveryCard()
        voteOutTheImpostor()
        pressBack()
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
        compose.onNodeWithTag("result_title").assertDoesNotExist()
    }

    /**
     * The discussion timer on the main clock: a tap pauses it, and at zero "Time's up!" sends the
     * group to a vote with no way back to the debate.
     */
    @Test
    fun theDiscussionTimerPausesAndThenForcesTheVote() {
        startAGameOfThree()
        revealEveryCard()
        compose.waitUntilExactlyOneExists(hasTestTag("timer"), TIMEOUT)
        compose.mainClock.autoAdvance = false
        tap("timer")
        val paused = timerText()
        compose.mainClock.advanceTimeBy(DISCUSSION_MILLIS + 20_000)
        assertEquals(paused, timerText(), "paused")
        compose.onNodeWithTag("time_up").assertDoesNotExist()

        tap("timer")
        // The whole discussion time still lies ahead: no "Time's up!" a few seconds early.
        compose.mainClock.advanceTimeBy(DISCUSSION_MILLIS - 5_000)
        assertFalse(compose.shown("time_up"))
        compose.advanceUntilShown("time_up", TIMEOUT, 500)
        compose.mainClock.autoAdvance = true
        compose.waitUntilExactlyOneExists(hasTestTag("confirm_vote"), TIMEOUT)
        assertEquals(true, viewModel().voteForced.value)
        compose.onNodeWithTag("back_to_debate").assertDoesNotExist()
        pressBack()
        compose.waitForIdle()
        compose.onNodeWithTag("confirm_vote").assertExists()
        compose.onNodeWithTag("go_vote").assertDoesNotExist()
    }

    @Test
    fun aMinuteMoreKeepsTheDiscussionGoing() {
        startAGameOfThree()
        revealEveryCard()
        compose.waitUntilExactlyOneExists(hasTestTag("timer"), TIMEOUT)
        compose.mainClock.autoAdvance = false
        tap("timer") // paused, so the reading below stands still
        compose.mainClock.advanceTimeBy(500)
        val before = timerText()
        tap("timer_more")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(100)
            timerText() != before
        }
        assertEquals(before.first().digitToInt() + 1, timerText().first().digitToInt())
        assertEquals(before.drop(1), timerText().drop(1))
    }

    /** The impostor's last guess, wrong for the app and right for the group. */
    @Test
    fun theGroupOverrulesAWrongGuess() {
        tap("welcome_ok")
        compose.runOnUiThread { viewModel().updateSettings { it.copy(impostorLastGuess = true) } }
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.settings?.impostorLastGuess == true }
        tap("play")
        listOf("Ana", "Bea", "Carlos").forEach { name ->
            compose.onNodeWithTag("player_name").performTextInput(name)
            compose.onNodeWithTag("player_name").performImeAction()
        }
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.players?.size == 3 }
        tap("continue")
        tap("start")
        revealEveryCard()
        tap("go_vote")
        val impostor = viewModel().game.value!!.cards.single { it.role == Role.IMPOSTOR }.player
        tap("vote_$impostor")
        tap("confirm_vote")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_text"), TIMEOUT)
        // Back leaves neither before the guess nor on the verdict: the game would go on waiting for it.
        pressBack()
        compose.waitForIdle()
        compose.onNodeWithTag("guess_text").performTextInput("that thing")
        tap("guess")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_was_right"), TIMEOUT)
        pressBack()
        compose.waitForIdle()
        compose.onNodeWithTag("go_vote").assertDoesNotExist()
        assertEquals(impostor, viewModel().game.value!!.pendingGuess)
        tap("guess_was_right")
        tap("guess_was_right_confirm")
        compose.waitUntilExactlyOneExists(hasTestTag("result_title"), TIMEOUT)
        assertEquals(Outcome.ImpostorGuessed, viewModel().game.value!!.outcome)
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.stats?.get(impostor)?.impostorWins == 1 }
    }

    /** Recreates the activity in the other layout, as turning the phone does. */
    private fun turn(side: String) {
        RuntimeEnvironment.setQualifiers(side)
        compose.activityRule.scenario.recreate()
    }

    private fun changeSettings(change: (GameSettings) -> GameSettings) {
        compose.runOnUiThread { viewModel().updateSettings(change) }
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.settings?.let { change(it) == it } == true }
    }

    /** Seconds in "m:ss", with or without the drawing bar's pause mark. */
    private fun read(clock: String) = clock.substringBefore(' ').split(":").let { (m, s) -> m.toInt() * 60 + s.toInt() }

    /**
     * Time spent, a minute added and paused: turned sideways and back the clock reads the same, still
     * paused, and then runs on from there.
     */
    private fun theClockSurvivesTurningThePhone() {
        compose.waitUntilExactlyOneExists(hasTestTag("timer"), TIMEOUT)
        compose.mainClock.autoAdvance = false
        compose.mainClock.advanceTimeBy(20_000)
        tap("timer_more")
        tap("timer")
        compose.mainClock.advanceTimeBy(1_000)
        val paused = timerText()
        assertTrue(read(paused) in 200..230, "three minutes, some spent, one more: $paused")
        for (side in listOf("+land", "+port")) {
            turn(side)
            compose.advanceUntilShown("timer", TIMEOUT, 500)
            compose.mainClock.advanceTimeBy(5_000)
            assertEquals(paused, timerText(), side)
        }
        tap("timer")
        compose.waitUntil(TIMEOUT) {
            compose.mainClock.advanceTimeBy(500)
            read(timerText()) < read(paused) - 2
        }
        val running = read(timerText())
        turn("+land")
        compose.advanceUntilShown("timer", TIMEOUT, 500)
        assertTrue(read(timerText()) in running - 5..running, "running on, not full again")
    }

    @Test
    fun theDebatesClockSurvivesTurningThePhone() {
        startAGameOfThree()
        revealEveryCard()
        theClockSurvivesTurningThePhone()
    }

    @Test
    fun theDrawingsClockAndColourWheelSurviveTurningThePhone() {
        compose.waitUntilExactlyOneExists(hasTestTag("welcome_ok"), TIMEOUT)
        changeSettings { it.copy(drawing = true) }
        startAGameOfThree()
        revealEveryCard()
        theClockSurvivesTurningThePhone()
        tap("ink_wheel")
        compose.advanceUntilShown("color_wheel", TIMEOUT, 100)
        turn("+port")
        compose.advanceUntilShown("color_wheel", TIMEOUT, 100)
    }

    /** What the guesser typed, and then the question put to the group. */
    @Test
    fun aGuessSurvivesTurningThePhone() {
        compose.waitUntilExactlyOneExists(hasTestTag("welcome_ok"), TIMEOUT)
        changeSettings { it.copy(impostorLastGuess = true) }
        startAGameOfThree()
        revealEveryCard()
        tap("go_vote")
        val impostor = viewModel().game.value!!.cards.single { it.role == Role.IMPOSTOR }.player
        tap("vote_$impostor")
        tap("confirm_vote")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_text"), TIMEOUT)
        compose.onNodeWithTag("guess_text").performTextInput("that thing")
        turn("+land")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_text") and hasText("that thing"), TIMEOUT)
        tap("guess")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_was_right"), TIMEOUT)
        turn("+port")
        compose.waitUntilExactlyOneExists(hasTestTag("guess_was_right"), TIMEOUT)
        assertEquals(impostor, viewModel().game.value!!.pendingGuess)
    }

    /** The time left on the timer, "m:ss". */
    private fun timerText(): String =
        compose.onNodeWithTag("timer").fetchSemanticsNode().config[SemanticsProperties.Text].first().text

    @Test
    fun aNewMatchFromTheHomeStartsFromZero() {
        aWholeGameEndsWithTheImpostorCaught()
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 1 }
        tap("home")
        tap("home_new_match")
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.roundsPlayed == 0 }
        assertEquals(emptyMap(), viewModel().saved.value?.scores)
    }

    @Test
    fun theGroupIsOneRowAwayFromSetup() {
        tap("welcome_ok")
        tap("play")
        listOf("Ana", "Bea", "Carlos").forEach { name ->
            compose.onNodeWithTag("player_name").performTextInput(name)
            compose.onNodeWithTag("player_name").performImeAction()
        }
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.players?.size == 3 }
        tap("continue")
        tap("players_row")
        tap("rename_Ana")
        compose.onNodeWithTag("player_name").performTextReplacement("Ana María")
        tap("add_player")
        compose.waitUntil(TIMEOUT) { viewModel().saved.value?.players?.first() == "Ana María" }
        // Opened from setup, the list closes back to it.
        tap("continue")
        compose.waitUntilExactlyOneExists(hasTestTag("start"), TIMEOUT)
        assertEquals(listOf("Ana María", "Bea", "Carlos"), viewModel().saved.value?.players)
    }

    /** A first-time host tries a round with three made-up players; the group's saved state never changes. */
    @Test
    fun aSampleRoundPlaysThroughAndSavesNothing() {
        tap("welcome_ok")
        tap("sample_round")
        compose.waitUntilExactlyOneExists(hasTestTag("sample_badge"), TIMEOUT)
        repeat(3) {
            compose.waitUntilExactlyOneExists(hasTestTag("tap_to_reveal"), TIMEOUT)
            compose.onNodeWithTag("tap_to_reveal").performTouchInput { swipeUp() }
            tap("hide")
        }
        tap("vote_Alex")
        tap("confirm_vote")
        compose.waitUntilExactlyOneExists(hasTestTag("result_title"), TIMEOUT)
        compose.onNodeWithTag("sample_badge").assertExists()
        compose.onNodeWithTag("report").assertDoesNotExist()
        tap("play_again")
        compose.waitUntilExactlyOneExists(hasTestTag("play"), TIMEOUT)
        val saved = viewModel().saved.value!!
        assertEquals(emptyList(), saved.players)
        assertEquals(emptyList(), saved.recentWords)
        assertEquals(emptyMap(), saved.scores)
        assertEquals(0, saved.roundsPlayed)
        assertNull(viewModel().game.value)
    }

    private companion object {
        // Generous: on a busy CI runner the first DataStore read and screen can take over 10 s.
        const val TIMEOUT = 30_000L

        /** Three players get the recommended minute each. */
        const val DISCUSSION_MILLIS = 180_000L
    }
}
