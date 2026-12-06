package com.jorgelillo.whoslying.baselineprofile

import androidx.benchmark.macro.MacrobenchmarkScope
import androidx.test.uiautomator.By
import androidx.test.uiautomator.Direction
import androidx.test.uiautomator.Until
import com.jorgelillo.core.baselineprofile.AppBaselineProfile
import com.jorgelillo.core.baselineprofile.AppStartupBenchmark
import com.jorgelillo.core.baselineprofile.tap
import java.util.regex.Pattern

class BaselineProfile : AppBaselineProfile() {
    /** Setup and one round: three players, the pass-the-phone reveal, the debate, a vote and the result. */
    override fun MacrobenchmarkScope.journeys() {
        // The welcome note shows until "don't show again", so only on some runs.
        device.wait(Until.findObject(By.res("welcome_ok")), WAIT_MS)?.click()
        // A run after the first finds the group, or a match half played, saved by the one before.
        if (device.hasObject(By.res("home_new_match"))) tap("home_new_match") else tap("play")
        if (device.hasObject(By.res("player_name"))) {
            PLAYERS.forEach { name ->
                device.findObject(By.res("player_name")).text = name
                tap("add_player")
            }
            tap("continue")
        }
        tap("start")
        repeat(PLAYERS.size) {
            val curtain = device.wait(Until.findObject(By.res("tap_to_reveal")), WAIT_MS) ?: error("no card")
            curtain.swipe(Direction.UP, 1f, SWIPE_SPEED)
            tap("hide")
        }
        tap("go_vote", timeoutMs = COUNTDOWN_MS)
        val vote = device.wait(Until.findObject(By.res(Pattern.compile("vote_.*"))), WAIT_MS)
            ?: error("no player to vote for")
        vote.click()
        tap("confirm_vote")
        // Exposed, then the result, or the next round of discussion when the vote missed.
        if (!device.wait(Until.hasObject(By.res("result_title")), COUNTDOWN_MS)) {
            device.wait(Until.hasObject(By.res("keep_playing")), WAIT_MS)
        }
    }

    private companion object {
        val PLAYERS = listOf("Ana", "Bea", "Carlos")
        const val WAIT_MS = 5_000L
        const val COUNTDOWN_MS = 10_000L
        const val SWIPE_SPEED = 600
    }
}

class StartupBenchmark : AppStartupBenchmark()
