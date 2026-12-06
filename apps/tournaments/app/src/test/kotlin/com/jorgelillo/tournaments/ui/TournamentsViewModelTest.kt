package com.jorgelillo.tournaments.ui

import androidx.lifecycle.viewModelScope
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import app.cash.turbine.test
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.core.testing.MainDispatcherRule
import com.jorgelillo.core.testing.StoreTimeout
import com.jorgelillo.core.testing.awaitMatching
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Share
import com.jorgelillo.tournaments.domain.Tournaments
import java.util.UUID
import kotlin.random.Random
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** The ViewModel against a real store (DataStore on Robolectric): saves, changes and shared links. */
@RunWith(AndroidJUnit4::class)
class TournamentsViewModelTest {
    @get:Rule
    val main = MainDispatcherRule()

    // One DataStore per file and process: every test gets its own file.
    private fun viewModel() = TournamentsViewModel(
        JsonStore(ApplicationProvider.getApplicationContext(), "test-${UUID.randomUUID()}", Library.serializer()) {
            Library()
        }
    ).also { main.cancelAtEnd(it.viewModelScope) }

    private fun cup(id: String = "cup") = Tournaments.create(
        id,
        "Cup",
        epochDay = 20_000,
        names = listOf("Ann", "Bob", "Cat", "Dan"),
        Format.ELIMINATION,
        random = Random(1)
    )

    @Test
    fun newIdsAreShortAndDistinct() {
        val vm = viewModel()
        val ids = List(50) { vm.newId() }
        assertTrue(ids.all { it.length == 10 })
        assertEquals(ids.size, ids.toSet().size)
    }

    @Test
    fun aChangeAppliesToTheStoredCopy() = runTest {
        val vm = viewModel()
        vm.library.filterNotNull().test {
            vm.save(cup())
            awaitMatching { it.tournament("cup") != null }
            // Two changes in a row: the second must see the first, not the copy the screen held.
            vm.change("cup") { it.copy(name = "Spring cup") }
            vm.change("cup") { it.copy(game = "Ping-pong") }
            val cup = awaitMatching { it.tournament("cup")?.game == "Ping-pong" }.tournament("cup")!!
            assertEquals("Spring cup", cup.name)

            vm.change("gone") { it.copy(name = "Nothing") } // a deleted tournament: ignored
            vm.delete("cup")
            assertTrue(awaitMatching { it.tournaments.isEmpty() }.tournaments.isEmpty())
        }
    }

    @Test
    fun aSharedLinkIsImportedOnceThenUpdated() = runTest {
        val vm = viewModel()
        val link = Share.link(cup())
        vm.imports.test(timeout = StoreTimeout) {
            vm.importText("Our cup: $link see you there")
            assertEquals(ImportEvent(Library.ImportResult.ADDED, "cup"), awaitItem())
            vm.importText(link)
            assertEquals(ImportEvent(Library.ImportResult.ALREADY_UP_TO_DATE, "cup"), awaitItem())
            // A newer copy of one already here waits for a yes: nothing is stored or announced yet.
            vm.importText(Share.link(cup().let { it.copy(name = "Final", revision = it.revision + 1) }))
            assertEquals("Final", vm.pendingReplace.filterNotNull().first().incoming.name)
            expectNoEvents()
            vm.replace()
            assertEquals(ImportEvent(Library.ImportResult.UPDATED, "cup"), awaitItem())
            assertNull(vm.pendingReplace.value)
        }
        vm.library.filterNotNull().test {
            assertEquals("Final", awaitMatching { it.tournament("cup")?.name == "Final" }.tournament("cup")?.name)
        }
    }

    @Test
    fun aBrokenLinkSaysSo() = runTest {
        val vm = viewModel()
        vm.imports.test(timeout = StoreTimeout) {
            vm.importText("https://jorgelillo7.github.io/t/#not-a-tournament")
            val event = awaitItem()
            assertNull(event.result)
            assertNull(event.id)
        }
    }

    /**
     * Revisions count changes on each phone, so a "newer" link can lack results entered only here:
     * keeping the copy on the phone must leave it exactly as it was.
     */
    @Test
    fun aNewerCopyCanBeTurnedDown() = runTest {
        val vm = viewModel()
        val here = cup()
        vm.imports.test(timeout = StoreTimeout) {
            vm.importText(Share.link(here))
            assertEquals(ImportEvent(Library.ImportResult.ADDED, "cup"), awaitItem())
            vm.importText(Share.link(here.copy(name = "Final", revision = here.revision + 1)))
            assertEquals(here, vm.pendingReplace.filterNotNull().first().here)
            vm.keepHere()
            assertEquals(ImportEvent(null, "cup", keptHere = true), awaitItem())
        }
        assertNull(vm.pendingReplace.value)
        vm.library.filterNotNull().test { assertEquals(here, awaitItem().tournament("cup")) }
    }

    /** A double tap on "Pair round 2": the second change lands after the first and changes nothing. */
    @Test
    fun aDoubleTapOnPairNextRoundPairsOnce() = runTest {
        val vm = viewModel()
        var league = Tournaments.create(
            "league",
            "League",
            epochDay = 20_000,
            names = listOf("Ann", "Bob", "Cat", "Dan"),
            Format.SWISS,
            random = Random(1)
        )
        league = Tournaments.pending(league).fold(league) { acc, m -> Tournaments.record(acc, m, 2, 0) }
        vm.library.filterNotNull().test {
            vm.save(league)
            awaitMatching { it.tournament("league") != null }
            vm.change("league") { Tournaments.pairNextRound(it) }
            vm.change("league") { Tournaments.pairNextRound(it) }
            vm.change("league") { it.copy(name = "After") }
            val after = awaitMatching { it.tournament("league")?.name == "After" }.tournament("league")!!
            assertEquals(2, Tournaments.currentSwissRound(after))
            assertEquals(league.revision + 1, after.revision)
        }
    }

    /**
     * Each phone entered one result on the same copy: the other phone's link has the same revision
     * and other results. It is offered for replacing, not dropped, and Replace stores it.
     */
    @Test
    fun aLinkWithOtherResultsAtTheSameRevisionAsksAndReplaces() = runTest {
        val vm = viewModel()
        val (first, second) = cup().matches.filter { it.a != null && it.b != null }
        val here = Tournaments.record(cup(), first, 2, 0)
        val there = Tournaments.record(cup(), second, 0, 2)
        vm.imports.test(timeout = StoreTimeout) {
            vm.importText(Share.link(here))
            assertEquals(ImportEvent(Library.ImportResult.ADDED, "cup"), awaitItem())
            vm.importText(Share.link(there))
            assertEquals(there, vm.pendingReplace.filterNotNull().first().incoming)
            expectNoEvents()
            vm.replace()
            assertEquals(ImportEvent(Library.ImportResult.UPDATED, "cup"), awaitItem())
        }
        vm.library.filterNotNull().test {
            assertEquals(there, awaitMatching { it.tournament("cup") == there }.tournament("cup"))
        }
    }
}
