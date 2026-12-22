package com.jorgelillo.stadiumevents.ui

import androidx.lifecycle.viewModelScope
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import app.cash.turbine.test
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.core.platform.WidgetOffer
import com.jorgelillo.core.platform.WidgetPins
import com.jorgelillo.core.testing.MainDispatcherRule
import com.jorgelillo.core.testing.StoreTimeout
import com.jorgelillo.core.testing.awaitMatching
import com.jorgelillo.stadiumevents.SampleFeed
import com.jorgelillo.stadiumevents.data.FeedFetcher
import com.jorgelillo.stadiumevents.data.FeedRepository
import com.jorgelillo.stadiumevents.domain.AppState
import com.jorgelillo.stadiumevents.domain.Day
import com.jorgelillo.stadiumevents.domain.Jaleo
import java.io.IOException
import java.time.LocalDate
import java.util.UUID
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertTrue
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** The ViewModel against a real store (DataStore on Robolectric) and a fake download. */
@RunWith(AndroidJUnit4::class)
class JaleoViewModelTest {
    @get:Rule
    val main = MainDispatcherRule()

    private val today = LocalDate.of(2026, 11, 24)
    private val now = 1_795_000_000_000L
    private var downloads = 0

    private fun store(initial: AppState = AppState()) =
        JsonStore(ApplicationProvider.getApplicationContext(), "test-${UUID.randomUUID()}", AppState.serializer()) {
            initial
        }

    /** A launcher: whether it accepts requests, and whether a request really places the widget. */
    private class Launcher(var pinnable: Boolean, val placesOnRequest: Boolean = true) : WidgetPins {
        var placed = false
        var requests = 0

        override fun offer() = WidgetOffer(placed, pinnable)

        override fun requestPin(): Boolean {
            if (!pinnable) return false
            requests++
            if (placesOnRequest) placed = true
            return true
        }
    }

    private fun viewModel(
        store: JsonStore<AppState> = store(),
        fetcher: FeedFetcher = FeedFetcher {
            downloads++
            SampleFeed.json(today)
        },
        launcher: WidgetPins = Launcher(pinnable = true)
    ) = JaleoViewModel(FeedRepository(store, fetcher), launcher, today = { today }, now = { now })
        .also { main.cancelAtEnd(it.viewModelScope) }

    @Test
    fun firstOpenDownloadsTheEventsAndAnswersTomorrow() = runTest {
        val vm = viewModel()
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            val state = awaitMatching { it.fetchedAt != null }
            val busy = assertIs<Day.Busy>(state.tomorrow)
            assertEquals("atletico-vs-viking", busy.event.id)
            assertEquals(
                listOf("atletico-vs-betis", "2027-uefa-champions-league-final", "karol-g"),
                state.upcoming.map { it.event.id }
            )
            assertEquals(now, state.fetchedAt)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun theEventDayAnswersTodayToo() = runTest {
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now))
        val vm = JaleoViewModel(
            FeedRepository(saved, FeedFetcher { SampleFeed.json(today) }),
            Launcher(pinnable = true),
            today = { today.plusDays(1) },
            now = { now }
        ).also { main.cancelAtEnd(it.viewModelScope) }
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            val state = awaitMatching { it.fetchedAt != null }
            assertEquals("atletico-vs-viking", assertIs<Day.Busy>(state.todayAnswer).event.id)
            assertIs<Day.Calm>(state.tomorrow)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun backInTheAppOnANewDayTheAnswersMoveOn() = runTest {
        var day = today
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now))
        val vm = JaleoViewModel(
            FeedRepository(saved, FeedFetcher { SampleFeed.json(today) }),
            Launcher(pinnable = true),
            today = { day },
            now = { now }
        ).also { main.cancelAtEnd(it.viewModelScope) }
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            assertIs<Day.Busy>(awaitMatching { it.fetchedAt != null }.tomorrow)
            day = today.plusDays(1)
            vm.onResume()
            val next = awaitMatching { it.today == today.plusDays(1) }
            assertEquals("atletico-vs-viking", assertIs<Day.Busy>(next.todayAnswer).event.id)
            assertIs<Day.Calm>(next.tomorrow)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun aCalmTodayIsNotAnswered() = runTest {
        val vm = viewModel(store(AppState(SampleFeed.feed(today), fetchedAt = now)))
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            assertIs<Day.Calm>(awaitMatching { it.fetchedAt != null }.todayAnswer)
            cancelAndIgnoreRemainingEvents()
        }
    }

    /** The clock was days ahead when it was downloaded: its date can't keep the app from looking again. */
    @Test
    fun aCopyDatedDaysAheadIsDownloadedAgain() = runTest {
        val vm = viewModel(store(AppState(SampleFeed.feed(today), fetchedAt = now + 5 * 24 * 60 * 60 * 1000L)))
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            assertFalse(awaitMatching { it.fetchedAt == now }.stale)
            assertEquals(1, downloads)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun aCopyOverTwoDaysOldIsStaleUntilADownloadWorks() = runTest {
        val old = now - Jaleo.TRUSTED_MILLIS - 1
        var works = false
        val vm = viewModel(
            store(AppState(SampleFeed.feed(today), fetchedAt = old)),
            FeedFetcher { if (works) SampleFeed.json(today) else throw IOException("no network") }
        )
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            assertTrue(awaitMatching { it.offline }.stale)
            works = true
            vm.refresh()
            assertFalse(awaitMatching { it.fetchedAt == now }.stale)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun aFailedDownloadKeepsTheLastCopyAndSaysSo() = runTest {
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now - 5 * 60 * 60 * 1000L))
        val vm = viewModel(saved, FeedFetcher { throw IOException("no network") })
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            val state = awaitMatching { it.offline }
            assertIs<Day.Busy>(state.tomorrow)
            assertEquals(now - 5 * 60 * 60 * 1000L, state.fetchedAt)
            cancelAndIgnoreRemainingEvents()
        }
    }

    /** The reminder job downloaded the events while the app was in the background. */
    @Test
    fun aDownloadElsewhereClearsTheOfflineNotice() = runTest {
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now - 5 * 60 * 60 * 1000L))
        val vm = viewModel(saved, FeedFetcher { throw IOException("no network") })
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            awaitMatching { it.offline }
            saved.update { it.copy(fetchedAt = now) }
            val fresh = awaitMatching { it.fetchedAt == now }
            assertFalse(fresh.offline)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun tryAgainSaysItIsLookingWhileItDownloads() = runTest {
        val release = CompletableDeferred<Unit>()
        var failing = true
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now - 5 * 60 * 60 * 1000L))
        val vm = viewModel(
            saved,
            FeedFetcher {
                if (failing) throw IOException("no network")
                release.await()
                SampleFeed.json(today)
            }
        )
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            awaitMatching { it.offline && !it.refreshing }
            failing = false
            vm.refresh()
            awaitMatching { it.refreshing }
            release.complete(Unit)
            val done = awaitMatching { !it.refreshing && it.fetchedAt == now }
            assertFalse(done.offline)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun aRecentCopyIsNotDownloadedAgain() = runTest {
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now - 60 * 60 * 1000L))
        val vm = viewModel(saved)
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            awaitMatching { it.fetchedAt != null }
            assertEquals(0, downloads)
            vm.refresh()
            awaitMatching { it.fetchedAt == now }
            assertEquals(1, downloads)
            cancelAndIgnoreRemainingEvents()
        }
    }

    /** A copy older than `STALE_MILLIS` (three hours) is downloaded again on open. */
    @Test
    fun aCopyOverThreeHoursOldIsDownloadedAgain() = runTest {
        val saved = store(AppState(SampleFeed.feed(today), fetchedAt = now - JaleoViewModel.STALE_MILLIS - 60_000L))
        val vm = viewModel(saved)
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            awaitMatching { it.fetchedAt == now }
            assertEquals(1, downloads)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun theNotificationsQuestionIsAskedOnce() = runTest {
        val saved = store()
        val vm = viewModel(saved)
        vm.state.filterNotNull().test(timeout = StoreTimeout) {
            assertEquals(false, awaitMatching { it.fetchedAt != null }.notificationsAsked)
            vm.notificationsAsked()
            awaitMatching { it.notificationsAsked }
            cancelAndIgnoreRemainingEvents()
        }
        assertTrue(saved.state.first().notificationsAsked)
    }

    @Test
    fun aLauncherThatRefusesRequestsStillGetsTheWidgetOfferedByHand() {
        val miui = Launcher(pinnable = false)
        val vm = viewModel(launcher = miui)
        assertEquals(WidgetOffer(placed = false, pinnable = false), vm.widget.value)
        vm.addWidget()
        assertEquals(0, miui.requests)
        assertEquals(WidgetOffer(placed = false, pinnable = false), vm.widget.value)
    }

    @Test
    fun aLauncherThatAcceptsIsAskedAndTheOfferGoesOnceTheWidgetIsPlaced() {
        val launcher = Launcher(pinnable = true)
        val vm = viewModel(launcher = launcher)
        vm.addWidget()
        assertEquals(1, launcher.requests)
        assertTrue(vm.widget.value.placed)
    }

    @Test
    fun aRequestTheLauncherDropsSilentlyKeepsTheOffer() {
        val vm = viewModel(launcher = Launcher(pinnable = true, placesOnRequest = false))
        vm.addWidget()
        assertEquals(WidgetOffer(placed = false, pinnable = true), vm.widget.value)
    }

    @Test
    fun aWidgetAddedByHandIsNoticedOnReturningToTheApp() {
        val miui = Launcher(pinnable = false)
        val vm = viewModel(launcher = miui)
        miui.placed = true
        vm.refreshWidget()
        assertTrue(vm.widget.value.placed)
    }
}
