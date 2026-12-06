package com.jorgelillo.stadiumevents

import com.jorgelillo.core.reminders.TestWorkManager
import com.jorgelillo.stadiumevents.data.FeedFetcher
import java.time.LocalDate
import java.time.LocalDateTime

/**
 * The app on the JVM: Robolectric doesn't run App Startup, so WorkManager (evening reminder,
 * widget) gets its test instance before the app's own onCreate schedules anything; and the download
 * is a sample feed around today instead of the network.
 */
class TestStadiumEventsApplication : StadiumEventsApplication() {
    override val fetcher = FeedFetcher { SampleFeed.json(LocalDate.now()) }

    override fun onCreate() {
        TestWorkManager(this, LocalDateTime.now())
        super.onCreate()
    }
}
