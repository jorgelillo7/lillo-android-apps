package com.jorgelillo.christmascountdown

import androidx.work.testing.WorkManagerTestInitHelper
import java.time.ZoneId
import java.time.ZonedDateTime

/**
 * The app on the JVM: Robolectric doesn't run App Startup, so WorkManager (reminders, widgets) gets
 * its test instance before the app's own onCreate schedules anything. The countdown reads a fixed
 * December morning, so the time and sleeps selector exists whatever day the tests run (it is
 * hidden on Christmas Day).
 */
class TestChristmasCountdownApplication : ChristmasCountdownApplication() {
    override fun onCreate() {
        WorkManagerTestInitHelper.initializeTestWorkManager(this)
        super.onCreate()
    }

    /** What [now] answers; a test may move it. */
    var clock: ZonedDateTime = ZonedDateTime.of(2026, 12, 1, 10, 0, 0, 0, ZoneId.of("Europe/Madrid"))

    override fun now(): ZonedDateTime = clock
}
