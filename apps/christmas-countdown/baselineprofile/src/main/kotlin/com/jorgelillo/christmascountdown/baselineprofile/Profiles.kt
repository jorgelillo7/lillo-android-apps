package com.jorgelillo.christmascountdown.baselineprofile

import androidx.benchmark.macro.MacrobenchmarkScope
import com.jorgelillo.core.baselineprofile.AppBaselineProfile
import com.jorgelillo.core.baselineprofile.AppStartupBenchmark
import com.jorgelillo.core.baselineprofile.tap

class BaselineProfile : AppBaselineProfile() {
    /** The advent calendar and the About sheet, then back to the countdown; the same on any date. */
    override fun MacrobenchmarkScope.journeys() {
        tap("tab_advent")
        tap("about")
        device.pressBack()
        device.waitForIdle()
        tap("tab_countdown")
    }
}

class StartupBenchmark : AppStartupBenchmark()
