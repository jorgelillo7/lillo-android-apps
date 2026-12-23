package com.jorgelillo.core.testing

import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.cancel
import kotlinx.coroutines.job
import kotlinx.coroutines.test.TestDispatcher
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.rules.TestWatcher
import org.junit.runner.Description

/**
 * Runs `Dispatchers.Main` (and so `viewModelScope`) on a test dispatcher for each test:
 * `@get:Rule val main = MainDispatcherRule()` in a ViewModel test, and every ViewModel the test
 * creates goes through [cancelAtEnd] (`.also { main.cancelAtEnd(it.viewModelScope) }`).
 */
@OptIn(ExperimentalCoroutinesApi::class)
class MainDispatcherRule(private val dispatcher: TestDispatcher = UnconfinedTestDispatcher()) : TestWatcher() {
    private val scopes = mutableListOf<CoroutineScope>()

    /**
     * Cancels [scope] when the test ends and waits until it has stopped, before Main is reset. A
     * ViewModel still collecting its store would otherwise reach Main while the next test sets it
     * ("used concurrently with setting it"), and so would one cancelled but still on its way out.
     */
    fun <T : CoroutineScope> cancelAtEnd(scope: T): T = scope.also { scopes += it }

    override fun starting(description: Description) = Dispatchers.setMain(dispatcher)

    override fun finished(description: Description) {
        val stopped = CountDownLatch(scopes.size)
        scopes.forEach { scope ->
            scope.coroutineContext.job.invokeOnCompletion { stopped.countDown() }
            scope.cancel()
        }
        // A plain wait, not runBlocking: its limit holds whatever the coroutines are doing.
        stopped.await(STOP_TIMEOUT_MS, TimeUnit.MILLISECONDS)
        scopes.clear()
        Dispatchers.resetMain()
    }

    private companion object {
        /** Stopping takes milliseconds; a scope that never does costs a second, not the suite. */
        const val STOP_TIMEOUT_MS = 1_000L
    }
}
