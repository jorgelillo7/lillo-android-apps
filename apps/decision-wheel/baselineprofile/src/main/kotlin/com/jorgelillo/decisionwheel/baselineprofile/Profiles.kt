package com.jorgelillo.decisionwheel.baselineprofile

import androidx.benchmark.macro.MacrobenchmarkScope
import com.jorgelillo.core.baselineprofile.AppBaselineProfile
import com.jorgelillo.core.baselineprofile.AppStartupBenchmark
import com.jorgelillo.core.baselineprofile.tap

class BaselineProfile : AppBaselineProfile() {
    /** A preset wheel: its drawing, a whole spin with its ticks, and accepting the result. */
    override fun MacrobenchmarkScope.journeys() {
        tap("wheel_preset-eat-out")
        tap("spin")
        tap("accept", timeoutMs = SPIN_TIMEOUT_MS)
        tap("back")
    }

    private companion object {
        /** Longer than the longest spin (about 6 s, `Spin.plan`). */
        const val SPIN_TIMEOUT_MS = 10_000L
    }
}

class StartupBenchmark : AppStartupBenchmark()
