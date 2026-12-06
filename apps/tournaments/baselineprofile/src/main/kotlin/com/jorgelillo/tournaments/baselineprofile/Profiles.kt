package com.jorgelillo.tournaments.baselineprofile

import androidx.benchmark.macro.MacrobenchmarkScope
import androidx.test.uiautomator.By
import androidx.test.uiautomator.Direction
import androidx.test.uiautomator.Until
import com.jorgelillo.core.baselineprofile.AppBaselineProfile
import com.jorgelillo.core.baselineprofile.AppStartupBenchmark
import com.jorgelillo.core.baselineprofile.tap

class BaselineProfile : AppBaselineProfile() {
    /** A knockout of eight made from setup, then its tournament screen: the match list and the bracket. */
    override fun MacrobenchmarkScope.journeys() {
        tap("new")
        val field = device.wait(Until.findObject(By.res("player")), TIMEOUT_MS) ?: error("player never showed up")
        field.text = PLAYERS
        tap("add_player")
        tap("start")
        tap("tab_matches")
        device.findObject(By.res("matches"))?.fling(Direction.DOWN)
        device.waitForIdle()
        tap("tab_bracket")
        tap("card_1_0")
        device.pressBack()
        device.waitForIdle()
    }

    private companion object {
        const val PLAYERS = "Ann,Bob,Cat,Dan,Eve,Fay,Gus,Hal"
        const val TIMEOUT_MS = 5_000L
    }
}

class StartupBenchmark : AppStartupBenchmark()
