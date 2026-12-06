package com.jorgelillo.stadiumevents.data

import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.stadiumevents.domain.AppState
import java.io.IOException
import java.util.UUID
import kotlin.coroutines.cancellation.CancellationException
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class FeedRepositoryTest {
    private fun repository(fetcher: FeedFetcher) = FeedRepository(
        JsonStore(ApplicationProvider.getApplicationContext(), "test-${UUID.randomUUID()}", AppState.serializer()) {
            AppState()
        },
        fetcher
    )

    @Test
    fun aFailedDownloadReportsFalse() = runTest {
        assertFalse(repository { throw IOException("no network") }.refresh())
    }

    /** A feed from a newer version is refused like a failed download: the last good copy stays. */
    @Test
    fun aFeedFromANewerVersionKeepsTheLastCopy() = runTest {
        val feeds = ArrayDeque(
            listOf(
                """{"version": 1, "events": [{"id": "a", "title": "Match", "days": ["2026-12-05"]}]}""",
                """{"version": 2, "events": [{"id": "b", "title": "Other", "days": ["2026-12-06"]}]}"""
            )
        )
        val repository = repository { feeds.removeFirst() }
        assertTrue(repository.refresh(now = 1))
        assertFalse(repository.refresh(now = 2))
        val kept = repository.state.first()
        assertEquals(listOf("a"), kept.feed.events.map { it.id })
        assertEquals(1L, kept.fetchedAt)
    }

    @Test
    fun aCancelledDownloadStopsTheCallerInsteadOfReadingAsOffline() = runTest {
        val repository = repository { throw CancellationException("screen left") }
        assertFailsWith<CancellationException> { repository.refresh() }
    }
}
