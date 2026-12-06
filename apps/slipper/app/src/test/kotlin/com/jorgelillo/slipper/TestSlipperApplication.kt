package com.jorgelillo.slipper

/** The app on the JVM with a day a test can move, so no run depends on the date it happens to run on. */
class TestSlipperApplication : SlipperApplication() {
    /** What [today] answers, as epoch day. */
    var day: Long = START_DAY

    override fun today(): Long = day

    companion object {
        const val START_DAY = 20_000L
    }
}
