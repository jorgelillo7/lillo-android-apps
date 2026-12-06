package com.jorgelillo.stadiumevents.evening

import android.Manifest
import android.app.NotificationManager
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.ListenableWorker
import androidx.work.WorkManager
import androidx.work.testing.TestListenableWorkerBuilder
import com.jorgelillo.stadiumevents.ClockedApplication
import com.jorgelillo.stadiumevents.data.FeedFetcher
import com.jorgelillo.stadiumevents.domain.EventFeed
import com.jorgelillo.stadiumevents.domain.Kind
import com.jorgelillo.stadiumevents.domain.Level
import com.jorgelillo.stadiumevents.domain.StadiumEvent
import java.time.LocalDate
import java.time.LocalDateTime
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.Json
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** Tuesday 24 November 2026, with a feed whose only event is on 1 December: tomorrow is quiet. */
class QuietTomorrowApplication : ClockedApplication(LocalDate.of(2026, 11, 24)) {
    override val fetcher = FeedFetcher {
        val far = StadiumEvent(
            "later",
            "Atlético de Madrid vs Betis",
            Kind.MATCH,
            Level.BUSY,
            listOf("2026-12-01"),
            time = "21:00"
        )
        Json.encodeToString(EventFeed.serializer(), EventFeed(events = listOf(far)))
    }
}

/** The evening run when tomorrow is quiet. One test per class: the app's DataStore file opens once per process. */
@RunWith(AndroidJUnit4::class)
@Config(application = QuietTomorrowApplication::class)
class EveningWorkerCalmTest {
    private val app: QuietTomorrowApplication = ApplicationProvider.getApplicationContext()

    @Test
    fun aQuietTomorrowShowsNothingButTheChainGoesOn() {
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        WorkManager.getInstance(app).cancelUniqueWork(ClockedApplication.REMINDER_WORK).result.get()
        app.now = LocalDateTime.of(2026, 11, 24, 19, 0)
        val result = runBlocking {
            TestListenableWorkerBuilder<EveningWorker>(app).build().doWork()
        }
        assertEquals(ListenableWorker.Result.success(), result)
        assertEquals(0, shadowOf(app.getSystemService(NotificationManager::class.java)).size())
        assertEquals(1, app.pending().size)
    }
}
