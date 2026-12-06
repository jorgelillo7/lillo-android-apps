package com.jorgelillo.stadiumevents.evening

import android.Manifest
import android.app.NotificationManager
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.testing.TestListenableWorkerBuilder
import com.jorgelillo.stadiumevents.ClockedApplication
import java.time.LocalDate
import java.time.LocalDateTime
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** Tuesday 24 November 2026: the Viking match is on the 25th, the unfixed Betis match on 5 or 6 December. */
class OneNotificationApplication : ClockedApplication(LocalDate.of(2026, 11, 24))

/** The evening's and the morning's reminders share one id. One test per class: DataStore opens once per process. */
@RunWith(AndroidJUnit4::class)
@Config(application = OneNotificationApplication::class)
class OneNotificationTest {
    private val app: OneNotificationApplication = ApplicationProvider.getApplicationContext()
    private val manager get() = app.getSystemService(NotificationManager::class.java)

    private fun runAt(now: LocalDateTime) = runBlocking {
        app.now = now
        TestListenableWorkerBuilder<EveningWorker>(app).build().doWork()
    }

    @Test
    fun theMorningsReminderReplacesAStaleTomorrow() {
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)

        runAt(LocalDateTime.of(2026, 11, 24, 19, 0))
        val evening = shadowOf(manager).allNotifications.single()
        assertEquals(
            "Tomorrow, Wednesday 25, it's busy around the stadium",
            evening.extras.getCharSequence("android.title").toString()
        )

        // Left unread; the evening before the Betis match the phone was off.
        runAt(LocalDateTime.of(2026, 12, 5, 9, 0))
        val morning = shadowOf(manager).allNotifications.single()
        assertEquals("Maybe busy around the stadium today", morning.extras.getCharSequence("android.title").toString())
        assertEquals("tomorrow", morning.channelId)
    }
}
