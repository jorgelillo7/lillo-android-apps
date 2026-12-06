package com.jorgelillo.stadiumevents

import com.jorgelillo.core.reminders.TestWorkManager
import com.jorgelillo.stadiumevents.data.FeedFetcher
import java.time.Clock
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId

/**
 * The app on a clock the test moves ([now]), with the sample feed around [feedDay]: the Viking match
 * is the day after it at 21:00. Robolectric needs a no-argument class: each test subclasses it.
 */
abstract class ClockedApplication(private val feedDay: LocalDate) : StadiumEventsApplication() {
    var now: LocalDateTime = feedDay.atTime(12, 0)

    /** WorkManager for the test, started before the app's own onCreate plans the reminder job. */
    lateinit var workManager: TestWorkManager
        private set

    override val clock: Clock get() = Clock.fixed(
        now.atZone(ZoneId.systemDefault()).toInstant(),
        ZoneId.systemDefault()
    )

    override val fetcher = FeedFetcher { SampleFeed.json(feedDay) }

    /** The reminder chain's jobs still waiting to run. */
    fun pending() = workManager.pending(REMINDER_WORK)

    /** Every job of the reminder chain. */
    fun jobs() = workManager.jobs(REMINDER_WORK)

    override fun onCreate() {
        workManager = TestWorkManager(this, now)
        super.onCreate()
    }

    companion object {
        const val REMINDER_WORK = "evening_reminder"
    }
}
