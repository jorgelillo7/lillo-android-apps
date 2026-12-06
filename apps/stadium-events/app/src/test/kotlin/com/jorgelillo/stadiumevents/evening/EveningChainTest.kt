package com.jorgelillo.stadiumevents.evening

import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.WorkInfo
import androidx.work.testing.WorkManagerTestInitHelper
import com.jorgelillo.stadiumevents.ClockedApplication
import java.time.LocalDate
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Tuesday 24 November 2026 at noon: the job planned at start is the 19:00 one. */
class ChainApplication : ClockedApplication(LocalDate.of(2026, 11, 24))

/**
 * The job planned at start runs through WorkManager's own queue and plans the next one. One test
 * per class: the worker opens the app's DataStore, which can only be open once per process.
 */
@RunWith(AndroidJUnit4::class)
@Config(application = ChainApplication::class)
class EveningChainTest {
    private val app: ChainApplication = ApplicationProvider.getApplicationContext()

    @Test
    fun theJobPlannedAtStartRunsAndPlansTheNextOne() {
        val first = app.pending().single()
        WorkManagerTestInitHelper.getTestDriver(app)!!.setInitialDelayMet(first.id)
        val deadline = System.currentTimeMillis() + 10_000
        while (app.jobs().none { it.id != first.id && it.state == WorkInfo.State.ENQUEUED } &&
            System.currentTimeMillis() < deadline
        ) {
            Thread.sleep(20)
        }
        val next = app.pending()
        assertTrue(next.size == 1, "one job planned after the run: $next")
        assertNotEquals(first.id, next.single().id)
    }
}
