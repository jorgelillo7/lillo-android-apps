package com.jorgelillo.christmascountdown.reminders

import android.Manifest
import android.app.NotificationManager
import android.content.Context
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.testing.TestListenableWorkerBuilder
import androidx.work.workDataOf
import com.jorgelillo.christmascountdown.TestChristmasCountdownApplication
import com.jorgelillo.christmascountdown.domain.ReminderSlot
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * The reminder job's own rules: late jobs show nothing, the door reminder only while the door is
 * closed, and its tap opens the advent tab. One test per class: the worker opens the app's DataStore,
 * which can only be open once per process. Its contents outlive the class, so the door here
 * (20 December 2028) is one no other test opens.
 */
@RunWith(AndroidJUnit4::class)
@Config(application = TestChristmasCountdownApplication::class)
class ReminderWorkerTest {
    private val app = ApplicationProvider.getApplicationContext<TestChristmasCountdownApplication>()
    private val manager = app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private val notifications = shadowOf(manager)

    private fun run(date: LocalDate, slot: ReminderSlot) = runBlocking {
        TestListenableWorkerBuilder<ReminderWorker>(app)
            .setInputData(
                workDataOf(
                    ReminderScheduler.KEY_DATE to date.toString(),
                    ReminderScheduler.KEY_SLOT to slot.name
                )
            )
            .build()
            .doWork()
    }

    @Test
    fun aLateJobShowsNothingAndTheDoorReminderOnlyWhileTheDoorIsClosed() {
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        app.clock = ZonedDateTime.of(2028, 12, 20, 14, 0, 0, 0, ZoneId.of("Europe/Madrid"))
        val today = LocalDate.of(2028, 12, 20)

        // Yesterday's job, run today (the phone was off): nothing.
        run(today.minusDays(1), ReminderSlot.AFTERNOON)
        assertEquals(0, notifications.allNotifications.size, "a reminder for another day")

        // Today's door still closed: the reminder shows, and its tap opens the advent tab.
        run(today, ReminderSlot.AFTERNOON)
        val shown = notifications.allNotifications.single()
        val tap = shadowOf(shown.contentIntent).savedIntent
        assertTrue(tap.getBooleanExtra(SeasonNotifications.EXTRA_OPEN_ADVENT, false), "opens the advent tab")

        // Door opened: the same job shows nothing.
        manager.cancelAll()
        runBlocking { app.settings.markDoorOpened(2028, 20) }
        run(today, ReminderSlot.AFTERNOON)
        assertEquals(0, notifications.allNotifications.size, "the door is already open")
    }
}
