package com.jorgelillo.stadiumevents.evening

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.WorkInfo
import androidx.work.WorkManager
import com.jorgelillo.core.reminders.TestWorkManager
import java.time.LocalDateTime
import java.util.concurrent.TimeUnit
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

/**
 * The reminder chain: one job at the next 09:00 or 19:00 local time, replaced (never stacked) when the
 * job plans the next, and kept when the app starts.
 */
@RunWith(AndroidJUnit4::class)
class EveningSchedulerTest {
    private val context: Context = ApplicationProvider.getApplicationContext()

    private val evening = LocalDateTime.of(2026, 11, 24, 18, 0)

    private lateinit var work: TestWorkManager

    @Before
    fun startWorkManager() {
        work = TestWorkManager(context, evening)
    }

    private fun jobs() = work.jobs("evening_reminder")

    private fun pending() = work.pending("evening_reminder")

    @Test
    fun theJobRunsAtTheNextNineOrSeven() {
        val day = LocalDateTime.of(2026, 11, 24, 0, 0)
        EveningScheduler.ensureNext(context, day.withHour(8))
        assertEquals(TimeUnit.HOURS.toMillis(1), pending().single().initialDelayMillis, "08:00 → 09:00")
    }

    @Test
    fun theJobWaitsUntilSevenInTheEveningAndNoLonger() {
        EveningScheduler.scheduleNext(context, LocalDateTime.of(2026, 11, 24, 12, 30))
        assertEquals(TimeUnit.MINUTES.toMillis(6 * 60 + 30), pending().single().initialDelayMillis)
    }

    @Test
    fun anEveningAlreadyPastPlansTomorrowMorningInstead() {
        EveningScheduler.scheduleNext(context, LocalDateTime.of(2026, 11, 24, 21, 0))
        assertEquals(TimeUnit.HOURS.toMillis(12), pending().single().initialDelayMillis)
    }

    @Test
    fun planningAgainReplacesTheJobInsteadOfStackingAnother() {
        EveningScheduler.scheduleNext(context, LocalDateTime.of(2026, 11, 24, 8, 30))
        EveningScheduler.scheduleNext(context, LocalDateTime.of(2026, 11, 24, 12, 0))
        EveningScheduler.scheduleNext(context, LocalDateTime.of(2026, 11, 24, 12, 0))
        val job = pending().single()
        assertEquals(TimeUnit.HOURS.toMillis(7), job.initialDelayMillis)
        assertTrue(jobs().filter { it.id != job.id }.all { it.state == WorkInfo.State.CANCELLED })
    }

    @Test
    fun theAppsStartKeepsTheEveningJobThatIsDue() {
        EveningScheduler.ensureNext(context, evening)
        val due = pending().single()
        // 19:01 with the process dead: WorkManager starts the app to run it, and onCreate runs first.
        work.passMinutes(61)
        EveningScheduler.ensureNext(context, evening.plusMinutes(61))
        assertEquals(due.id, pending().single().id)
        assertEquals(1, jobs().size)
    }
}
