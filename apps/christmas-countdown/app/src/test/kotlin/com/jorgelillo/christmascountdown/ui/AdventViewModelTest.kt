package com.jorgelillo.christmascountdown.ui

import androidx.lifecycle.viewModelScope
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import app.cash.turbine.test
import com.jorgelillo.christmascountdown.ChristmasCountdownApplication
import com.jorgelillo.christmascountdown.TestChristmasCountdownApplication
import com.jorgelillo.christmascountdown.ui.advent.AdventViewModel
import com.jorgelillo.core.testing.MainDispatcherRule
import com.jorgelillo.core.testing.StoreTimeout
import com.jorgelillo.core.testing.awaitMatching
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The advent calendar's ViewModel against the app's real DataStore. One test per class: the app's
 * DataStore file can only be open once per process.
 */
@RunWith(AndroidJUnit4::class)
@Config(application = TestChristmasCountdownApplication::class)
class AdventViewModelTest {
    @get:Rule
    val main = MainDispatcherRule()

    private val settings = ApplicationProvider.getApplicationContext<ChristmasCountdownApplication>().settings

    @Test
    fun opensOnlyUnlockedDoorsKeepsThemForTheYearAndFollowsTheDay() = runTest {
        var today = LocalDate.of(2026, 12, 5)
        var widgetUpdates = 0
        val vm = AdventViewModel(settings, onOpened = {
            widgetUpdates++
        }) { today }.also { main.cancelAtEnd(it.viewModelScope) }
        vm.uiState.test(timeout = StoreTimeout) {
            awaitMatching { it.unlockedDoors == 5 }

            assertFalse(vm.canOpen(6), "tomorrow's door")
            vm.open(6)
            vm.open(5)
            val opened = awaitMatching { 5 in it.openedDoors }
            assertFalse(6 in opened.openedDoors, "a locked door is never stored as opened")

            // A plan done, undone and done; a door still locked has none.
            vm.setDone(6, done = true)
            vm.setDone(5, done = true)
            assertEquals(setOf(5), awaitMatching { it.donePlans.isNotEmpty() }.donePlans)
            vm.setDone(5, done = false)
            awaitMatching { it.donePlans.isEmpty() }
            vm.setDone(5, done = true)
            awaitMatching { 5 in it.donePlans }
            assertEquals(1, widgetUpdates, "the widget hears of the opened door")

            // Back in the app the next morning: one more door, the opened one still open.
            today = LocalDate.of(2026, 12, 6)
            vm.checkToday()
            val nextDay = awaitMatching { it.unlockedDoors == 6 }
            assertTrue(vm.canOpen(6))
            assertEquals(setOf(5), nextDay.openedDoors)

            // A new year starts with every door closed.
            today = LocalDate.of(2027, 1, 2)
            vm.checkToday()
            val newYear = awaitMatching { it.unlockedDoors == 0 }
            assertEquals(emptySet(), newYear.openedDoors)
            assertEquals(emptySet(), newYear.donePlans)
            assertFalse(newYear.isSeason)
            cancelAndIgnoreRemainingEvents()
        }
    }
}
